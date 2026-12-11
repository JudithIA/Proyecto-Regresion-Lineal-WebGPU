
import './style.css'
import '@tensorflow/tfjs-backend-webgl'
import * as tf from '@tensorflow/tfjs'

document.querySelector('#app').innerHTML = `
  <main class="container">
    <h1>Comparación de Regresión Lineal</h1>
    <p class="subtitle">
      Implementación propia con WebGPU frente a TensorFlow.js
    </p>

    <section class="panel">
      <h2>Configuración experimental</h2>
      <p><strong>Observaciones:</strong> 128</p>
      <p><strong>Iteraciones:</strong> 500</p>
      <p><strong>Tasa de aprendizaje:</strong> 0.1</p>
      <p><strong>Relación original:</strong> y = 3x + 5</p>

      <button id="compareButton">
        Ejecutar comparación
      </button>

      <p id="status">Esperando ejecución...</p>

      <div id="results"></div>
    </section>
  </main>
`

const status = document.querySelector('#status')
const results = document.querySelector('#results')
const compareButton = document.querySelector('#compareButton')

const N = 128
const ITERATIONS = 500
const LEARNING_RATE = 0.1

// Generar exactamente los mismos datos para ambos modelos
function generateData() {
  const x = new Float32Array(N)
  const y = new Float32Array(N)

  for (let i = 0; i < N; i++) {
    x[i] = i / (N - 1)
    y[i] = 3 * x[i] + 5
  }

  return { x, y }
}

// Calcular MSE usando los parámetros finales
function calculateMSE(x, y, w, b) {
  let sum = 0

  for (let i = 0; i < x.length; i++) {
    const prediction = w * x[i] + b
    const error = prediction - y[i]
    sum += error * error
  }

  return sum / x.length
}

// ========================================
// MODELO 1: WEBGPU + WGSL
// ========================================

async function trainWebGPU(x, y) {
  if (!navigator.gpu) {
    throw new Error('WebGPU no está disponible.')
  }

  const adapter = await navigator.gpu.requestAdapter()

  if (!adapter) {
    throw new Error('No se encontró una GPU compatible.')
  }

  const device = await adapter.requestDevice()

  try {
    function createBuffer(data, extraUsage = 0) {
      const buffer = device.createBuffer({
        size: data.byteLength,
        usage:
          GPUBufferUsage.STORAGE |
          GPUBufferUsage.COPY_DST |
          extraUsage
      })

      device.queue.writeBuffer(buffer, 0, data)
      return buffer
    }

    const xBuffer = createBuffer(x)
    const yBuffer = createBuffer(y)

    const paramsBuffer = createBuffer(
      new Float32Array([0, 0, 0, 0]),
      GPUBufferUsage.COPY_SRC
    )

    const gradWBuffer = device.createBuffer({
      size: N * 4,
      usage: GPUBufferUsage.STORAGE
    })

    const gradBBuffer = device.createBuffer({
      size: N * 4,
      usage: GPUBufferUsage.STORAGE
    })

    const configBuffer = device.createBuffer({
      size: 8,
      usage:
        GPUBufferUsage.UNIFORM |
        GPUBufferUsage.COPY_DST
    })

    const configData = new ArrayBuffer(8)
    const configView = new DataView(configData)

    configView.setUint32(0, N, true)
    configView.setFloat32(4, LEARNING_RATE, true)

    device.queue.writeBuffer(configBuffer, 0, configData)

    // Shader 1: gradientes individuales en paralelo
    const gradientShader = `
      struct Config {
        n: u32,
        learningRate: f32,
      }

      @group(0) @binding(0)
      var<storage, read> xValues: array<f32>;

      @group(0) @binding(1)
      var<storage, read> yValues: array<f32>;

      @group(0) @binding(2)
      var<storage, read> params: array<f32>;

      @group(0) @binding(3)
      var<storage, read_write> gradW: array<f32>;

      @group(0) @binding(4)
      var<storage, read_write> gradB: array<f32>;

      @group(0) @binding(5)
      var<uniform> config: Config;

      @compute @workgroup_size(64)
      fn main(@builtin(global_invocation_id) id: vec3<u32>) {
        let i = id.x;

        if (i >= config.n) {
          return;
        }

        let prediction = params[0] * xValues[i] + params[1];
        let error = prediction - yValues[i];

        gradW[i] = 2.0 * xValues[i] * error / f32(config.n);
        gradB[i] = 2.0 * error / f32(config.n);
      }
    `

    // Shader 2: acumular y actualizar parámetros
    
const updateShader = `
  struct Config {
    n: u32,
    learningRate: f32,
  }

  @group(0) @binding(0)
  var<storage, read_write> params: array<f32>;

  @group(0) @binding(1)
  var<storage, read> gradW: array<f32>;

  @group(0) @binding(2)
  var<storage, read> gradB: array<f32>;

  @group(0) @binding(3)
  var<uniform> config: Config;

  // Memoria compartida entre los 128 hilos
  var<workgroup> sharedW: array<f32, 128>;
  var<workgroup> sharedB: array<f32, 128>;

  @compute @workgroup_size(128)
  fn main(@builtin(local_invocation_id) local_id: vec3<u32>) {
    let lane = local_id.x;

    // Cada hilo carga un gradiente
    if (lane < config.n) {
      sharedW[lane] = gradW[lane];
      sharedB[lane] = gradB[lane];
    } else {
      sharedW[lane] = 0.0;
      sharedB[lane] = 0.0;
    }

    workgroupBarrier();

    // Reducción paralela por etapas
    for (
      var stride = 64u;
      stride > 0u;
      stride = stride / 2u
    ) {
      if (lane < stride) {
        sharedW[lane] = sharedW[lane] + sharedW[lane + stride];
        sharedB[lane] = sharedB[lane] + sharedB[lane + stride];
      }

      workgroupBarrier();
    }

    // Actualización de los parámetros
    if (lane == 0u) {
      params[0] = params[0] -
        config.learningRate * sharedW[0];

      params[1] = params[1] -
        config.learningRate * sharedB[0];
    }
  }
`


    const gradientModule = device.createShaderModule({
      code: gradientShader
    })

    const updateModule = device.createShaderModule({
      code: updateShader
    })

    const gradientPipeline = device.createComputePipeline({
      layout: 'auto',
      compute: {
        module: gradientModule,
        entryPoint: 'main'
      }
    })

    const updatePipeline = device.createComputePipeline({
      layout: 'auto',
      compute: {
        module: updateModule,
        entryPoint: 'main'
      }
    })

    const gradientGroup = device.createBindGroup({
      layout: gradientPipeline.getBindGroupLayout(0),
      entries: [
        { binding: 0, resource: { buffer: xBuffer } },
        { binding: 1, resource: { buffer: yBuffer } },
        { binding: 2, resource: { buffer: paramsBuffer } },
        { binding: 3, resource: { buffer: gradWBuffer } },
        { binding: 4, resource: { buffer: gradBBuffer } },
        { binding: 5, resource: { buffer: configBuffer } }
      ]
    })

    const updateGroup = device.createBindGroup({
      layout: updatePipeline.getBindGroupLayout(0),
      entries: [
        { binding: 0, resource: { buffer: paramsBuffer } },
        { binding: 1, resource: { buffer: gradWBuffer } },
        { binding: 2, resource: { buffer: gradBBuffer } },
        { binding: 3, resource: { buffer: configBuffer } }
      ]
    })

    const readBuffer = device.createBuffer({
      size: 16,
      usage:
        GPUBufferUsage.COPY_DST |
        GPUBufferUsage.MAP_READ
    })

    const startTime = performance.now()

    const encoder = device.createCommandEncoder()

    for (let step = 0; step < ITERATIONS; step++) {
      const gradientPass = encoder.beginComputePass()

      gradientPass.setPipeline(gradientPipeline)
      gradientPass.setBindGroup(0, gradientGroup)
      gradientPass.dispatchWorkgroups(Math.ceil(N / 64))
      gradientPass.end()

      const updatePass = encoder.beginComputePass()

      updatePass.setPipeline(updatePipeline)
      updatePass.setBindGroup(0, updateGroup)
      updatePass.dispatchWorkgroups(1)
      updatePass.end()
    }

    encoder.copyBufferToBuffer(
      paramsBuffer, 0,
      readBuffer, 0,
      16
    )

    device.queue.submit([encoder.finish()])

    await readBuffer.mapAsync(GPUMapMode.READ)

    const finalParams = new Float32Array(
      readBuffer.getMappedRange()
    ).slice()

    const elapsedTime = performance.now() - startTime

    readBuffer.unmap()

    const w = finalParams[0]
    const b = finalParams[1]

    return {
      slope: w,
      intercept: b,
      mse: calculateMSE(x, y, w, b),
      time: elapsedTime,
      backend: 'WebGPU + WGSL'
    }

  } finally {
    device.destroy()
  }
}

// ========================================
// MODELO 2: TENSORFLOW.JS + WEBGL
// ========================================

async function trainTensorFlow(x, y) {
  await tf.setBackend('webgl')
  await tf.ready()

  const xTensor = tf.tensor1d(x)
  const yTensor = tf.tensor1d(y)

  const w = tf.variable(tf.scalar(0))
  const b = tf.variable(tf.scalar(0))

  const optimizer = tf.train.sgd(LEARNING_RATE)

  try {
    const startTime = performance.now()

    for (let step = 0; step < ITERATIONS; step++) {
      optimizer.minimize(() => {
        const predictions = xTensor.mul(w).add(b)
        const errors = predictions.sub(yTensor)

        return tf.mean(tf.square(errors))
      })
    }

    // Recuperar los parámetros aprendidos
    const wValue = (await w.data())[0]
    const bValue = (await b.data())[0]

    const elapsedTime = performance.now() - startTime

    const mseTensor = tf.tidy(() => {
      const predictions = xTensor.mul(w).add(b)
      return tf.mean(tf.square(predictions.sub(yTensor)))
    })

    const mse = (await mseTensor.data())[0]

    mseTensor.dispose()

    return {
      slope: wValue,
      intercept: bValue,
      mse,
      time: elapsedTime,
      backend: tf.getBackend()
    }

  } finally {
    xTensor.dispose()
    yTensor.dispose()
    w.dispose()
    b.dispose()
    optimizer.dispose()
  }
}

// ========================================
// EJECUTAR Y COMPARAR
// ========================================


async function runComparison() {
  compareButton.disabled = true
  results.innerHTML = ''

  try {
    const { x, y } = generateData()

    // Calcular promedio
    function average(values) {
      return values.reduce((a, b) => a + b, 0) / values.length
    }

    // Calcular desviación estándar poblacional
    function standardDeviation(values) {
      const mean = average(values)

      const variance = values.reduce(
        (sum, value) => sum + (value - mean) ** 2,
        0
      ) / values.length

      return Math.sqrt(variance)
    }

    // Una ejecución de calentamiento por tecnología
    status.textContent = 'Calentando WebGPU...'
    await trainWebGPU(x, y)

    status.textContent = 'Calentando TensorFlow.js...'
    await trainTensorFlow(x, y)

    const webgpuTimes = []
    const tensorflowTimes = []

    const webgpuResults = []
    const tensorflowResults = []

    // Diez repeticiones alternando el orden
    for (let i = 0; i < 10; i++) {
      status.textContent =
        `Ejecutando repetición ${i + 1} de 10...`

      let gpuResult
      let tfResult

      if (i % 2 === 0) {
        gpuResult = await trainWebGPU(x, y)
        tfResult = await trainTensorFlow(x, y)
      } else {
        tfResult = await trainTensorFlow(x, y)
        gpuResult = await trainWebGPU(x, y)
      }

      webgpuTimes.push(gpuResult.time)
      tensorflowTimes.push(tfResult.time)

      webgpuResults.push(gpuResult)
      tensorflowResults.push(tfResult)
    }

    // Calcular estadísticas
    const gpuMean = average(webgpuTimes)
    const tfMean = average(tensorflowTimes)

    const gpuSD = standardDeviation(webgpuTimes)
    const tfSD = standardDeviation(tensorflowTimes)

    // Utilizar los últimos parámetros obtenidos
    const gpuFinal = webgpuResults[webgpuResults.length - 1]
    const tfFinal = tensorflowResults[tensorflowResults.length - 1]

    const difference =
      ((tfMean - gpuMean) / tfMean) * 100

    const faster = gpuMean < tfMean
      ? 'WebGPU + WGSL'
      : 'TensorFlow.js'

    status.textContent =
      'Evaluación experimental finalizada correctamente.'

    results.innerHTML = `
      <h2>Resultados de la evaluación</h2>

      <h3>Comparación de parámetros</h3>

      <table class="benchmark-table">
        <tr>
          <th>Métrica</th>
          <th>WebGPU</th>
          <th>TensorFlow.js</th>
        </tr>
        <tr>
          <td>Pendiente</td>
          <td>${gpuFinal.slope.toFixed(5)}</td>
          <td>${tfFinal.slope.toFixed(5)}</td>
        </tr>
        <tr>
          <td>Intercepto</td>
          <td>${gpuFinal.intercept.toFixed(5)}</td>
          <td>${tfFinal.intercept.toFixed(5)}</td>
        </tr>
        <tr>
          <td>MSE</td>
          <td>${gpuFinal.mse.toExponential(5)}</td>
          <td>${tfFinal.mse.toExponential(5)}</td>
        </tr>
      </table>

      <h3>Evaluación del tiempo de ejecución</h3>

      <table class="benchmark-table">
        <tr>
          <th>Estadística</th>
          <th>WebGPU + WGSL</th>
          <th>TensorFlow.js</th>
        </tr>
        <tr>
          <td>Promedio</td>
          <td>${gpuMean.toFixed(3)} ms</td>
          <td>${tfMean.toFixed(3)} ms</td>
        </tr>
        <tr>
          <td>Desviación estándar</td>
          <td>${gpuSD.toFixed(3)} ms</td>
          <td>${tfSD.toFixed(3)} ms</td>
        </tr>
        <tr>
          <td>Mínimo</td>
          <td>${Math.min(...webgpuTimes).toFixed(3)} ms</td>
          <td>${Math.min(...tensorflowTimes).toFixed(3)} ms</td>
        </tr>
        <tr>
          <td>Máximo</td>
          <td>${Math.max(...webgpuTimes).toFixed(3)} ms</td>
          <td>${Math.max(...tensorflowTimes).toFixed(3)} ms</td>
        </tr>
      </table>

      <h3>Análisis de rendimiento</h3>

      <p>Implementación con menor tiempo promedio:
        <strong>${faster}</strong>
      </p>

      <p>Diferencia relativa:
        <strong>${difference.toFixed(2)}%</strong>
      </p>

      <p class="success">
        Las 10 repeticiones de ambas implementaciones finalizaron.
      </p>

      <p class="note">
        Se realizó una ejecución de calentamiento por tecnología,
        seguida de diez mediciones alternando el orden de ejecución.
        Los tiempos representan la duración de entrenamiento medida
        por cada implementación, no el tiempo total de inicialización.
      </p>
    `

    console.log('Tiempos WebGPU:', webgpuTimes)
    console.log('Tiempos TensorFlow.js:', tensorflowTimes)

    console.log('Promedio WebGPU:', gpuMean)
    console.log('Desviación WebGPU:', gpuSD)

    console.log('Promedio TensorFlow.js:', tfMean)
    console.log('Desviación TensorFlow.js:', tfSD)

  } catch (error) {
    status.textContent = 'Error durante la evaluación.'

    results.innerHTML = `
      <p class="error">${error.message}</p>
    `

    console.error(error)

  } finally {
    compareButton.disabled = false
  }
}

// CONECTAR BOTON Y VER RESULTADO
// ========================================
compareButton.addEventListener('click', runComparison)
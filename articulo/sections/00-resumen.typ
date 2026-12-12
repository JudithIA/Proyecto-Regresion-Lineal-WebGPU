#import "../components.typ": note-box

= Resumen

Este trabajo presenta una implementación de regresión lineal entrenada mediante cómputo paralelo en GPU con WebGPU y el lenguaje WGSL, y la compara con una implementación desarrollada en TensorFlow.js usando el backend WebGL. El experimento se realizó con un conjunto sintético de 128 observaciones generado a partir de la relación lineal $y = 3x + 5$. Ambas implementaciones utilizaron 500 iteraciones y una tasa de aprendizaje de 0.1. Para WebGPU se construyeron dos etapas de cómputo: una para calcular gradientes por observación y otra para reducirlos y actualizar los parámetros. La evaluación incluyó una ejecución de calentamiento por tecnología y diez repeticiones con el orden alternado. Los resultados registrados muestran parámetros prácticamente iguales en ambas implementaciones: pendiente de 2.99970 e intercepto de 5.00016. Los errores cuadráticos medios fueron $7.81278 times 10^(-9)$ para WebGPU y $7.82582 times 10^(-9)$ para TensorFlow.js. El tiempo promedio reportado fue de 9.120 ms para WebGPU y 624.170 ms para TensorFlow.js, con una diferencia relativa de 98.54 %. En esta configuración, WebGPU obtuvo un menor tiempo de entrenamiento y mantuvo una precisión numérica comparable. Sin embargo, el resultado corresponde a un conjunto pequeño y sintético, por lo que no permite generalizar el desempeño a otros tamaños de datos o dispositivos.

#note-box(
  [Palabras clave],
  [Regresión lineal; WebGPU; WGSL; cómputo paralelo; TensorFlow.js.],
)

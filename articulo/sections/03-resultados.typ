#import "../styles.typ": navy, paper, line-gray
#import "../components.typ": result-card

= Resultados

== Resultados principales

#grid(
  columns: (1fr, 1fr, 1fr),
  column-gutter: 4mm,
  result-card(
    [Tiempo promedio WebGPU],
    [9.120 ms],
    [Promedio de diez repeticiones.],
  ),
  result-card(
    [Tiempo promedio TensorFlow.js],
    [624.170 ms],
    [Promedio de diez repeticiones.],
  ),
  result-card(
    [Diferencia relativa],
    [98.54 %],
    [Menor tiempo promedio reportado para WebGPU.],
  ),
)

== Comparación de parámetros

#figure(
  table(
    columns: (1.25fr, 1fr, 1.2fr),
    align: (left, center, center),
    fill: (x, y) => if y == 0 { navy } else if calc.odd(y) { paper } else { none },
    table.header(
      text(fill: white, weight: "bold")[Métrica],
      text(fill: white, weight: "bold")[WebGPU + WGSL],
      text(fill: white, weight: "bold")[TensorFlow.js],
    ),
    [Pendiente], [2.99970], [2.99970],
    [Intercepto], [5.00016], [5.00016],
    [MSE], [$7.81278 times 10^(-9)$], [$7.82582 times 10^(-9)$],
  ),
  caption: [Parámetros y error cuadrático medio obtenidos en la última repetición.],
)

== Evaluación del tiempo de ejecución

#figure(
  table(
    columns: (1.45fr, 1fr, 1fr),
    align: (left, center, center),
    fill: (x, y) => if y == 0 { navy } else if calc.odd(y) { paper } else { none },
    table.header(
      text(fill: white, weight: "bold")[Estadística],
      text(fill: white, weight: "bold")[WebGPU + WGSL],
      text(fill: white, weight: "bold")[TensorFlow.js],
    ),
    [Promedio], [9.120 ms], [624.170 ms],
    [Desviación estándar], [1.609 ms], [2.978 ms],
    [Mínimo], [5.600 ms], [621.400 ms],
    [Máximo], [11.100 ms], [631.200 ms],
  ),
  caption: [Estadísticas de tiempo registradas durante diez repeticiones por implementación.],
)

== Evidencia de la ejecución

#figure(
  image("../assets/evidencia_resultados_10_repeticiones.png", width: 100%, fit: "contain"),
  caption: [Captura de la interfaz con los resultados de la evaluación experimental de diez repeticiones.],
)

La interfaz reportó que las diez repeticiones de ambas implementaciones finalizaron. WebGPU + WGSL presentó un menor tiempo promedio de entrenamiento en comparación con TensorFlow.js, bajo las condiciones experimentales utilizadas.

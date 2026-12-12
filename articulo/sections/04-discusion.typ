#import "../components.typ": note-box

#pagebreak()
= Discusión

== Interpretación de los hallazgos

Los dos métodos recuperaron la pendiente y el intercepto con los mismos valores mostrados a cinco decimales: 2.99970 y 5.00016. Estos resultados son cercanos a los parámetros de la relación original, 3 y 5. Los valores de MSE también fueron muy pequeños y cercanos entre sí. Por lo tanto, dentro de esta prueba, la implementación WebGPU mantuvo un resultado numérico comparable con el obtenido mediante TensorFlow.js.

En tiempo promedio, WebGPU registró 9.120 ms y TensorFlow.js 624.170 ms. Esto representa una reducción relativa del 98.54 % en el tiempo promedio de entrenamiento de WebGPU respecto a TensorFlow.js. El resultado indica una ventaja de tiempo para WebGPU en la configuración evaluada, pero no garantiza que esta tecnología sea más rápida para cualquier modelo, navegador, tamaño de datos o equipo.

== Relación con los enfoques utilizados

La diferencia observada puede relacionarse con el diseño del código: WebGPU distribuye el cálculo de gradientes entre invocaciones y realiza una reducción paralela en memoria compartida mediante WGSL.TensorFlow.js proporciona una interfaz de mayor nivel para construir las operaciones y ejecutarlas mediante su backend WebGL. Ambas tecnologías permiten utilizar recursos de GPU desde el entorno web, aunque exponen mecanismos de programación distintos [@WebGPU2026; @WGSL2026; @TensorFlowJS].

== Implicaciones

El experimento muestra que es posible implementar manualmente las etapas principales del entrenamiento de una regresión lineal en WebGPU y obtener parámetros próximos a los esperados. También permite observar que el diseño de los kernels, la reducción de gradientes y la forma de enviar el trabajo a la GPU pueden influir en el tiempo medido. La implementación propia requiere más control sobre buffers, shaders y sincronización que el uso de una biblioteca de alto nivel.

== Limitaciones

La principal limitación es el tamaño reducido y sintético del conjunto de datos: 128 observaciones de una relación lineal exacta. Esta condición facilita verificar los parámetros, pero no representa conjuntos reales con ruido, valores atípicos o múltiples variables. Además, el resultado corresponde a una sola configuración de equipo, navegador y parámetros de entrenamiento.

También debe considerarse que la medición compara dos rutas de ejecución diferentes: WebGPU codifica las 500 iteraciones en un command encoder y envía el trabajo a la cola, mientras TensorFlow.js invoca el optimizador en cada iteración. Aunque se aplicaron calentamiento, diez repeticiones y alternancia del orden, esta diferencia de implementación limita la interpretación del tiempo como una comparación aislada del hardware. Una evaluación posterior debería documentar el modelo exacto de GPU y repetir el experimento con conjuntos de mayor tamaño, diferentes navegadores y límites de medición equivalentes.

#note-box(
  [Alcance de la conclusión],
  [Los resultados respaldan el funcionamiento y el rendimiento observado de esta implementación bajo los parámetros probados. No permiten afirmar que la misma diferencia se mantendrá en otras cargas de trabajo o dispositivos.],
)

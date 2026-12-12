
#pagebreak()

= Métodos

== Diseño del estudio

Se realizó un experimento computacional comparativo. Se desarrollaron dos implementaciones de un mismo modelo de regresión lineal: una propia con WebGPU y WGSL, y otra con TensorFlow.js configurado con el backend WebGL. La comparación consideró los parámetros finales, el error cuadrático medio (MSE) y el tiempo de entrenamiento medido en milisegundos.

== Datos, materiales y entorno

Se generaron 128 observaciones sintéticas. Para cada índice $i$ entre 0 y 127, la entrada se calculó como $x_i = i / 127$ y la salida como $y_i = 3x_i + 5$. De esta forma, la relación objetivo conocida fue $y = 3x + 5$. No se utilizaron datos personales ni una muestra obtenida de usuarios.

El modelo estimado fue $hat(y) = w x + b$, donde $w$ representa la pendiente y $b$ el intercepto. Ambas implementaciones iniciaron con $w = 0$ y $b = 0$, utilizaron 500 iteraciones y una tasa de aprendizaje de 0.1.

== Procedimiento

La implementación WebGPU solicitó un adaptador y un dispositivo, creó buffers para los datos, parámetros y gradientes, y construyó dos módulos WGSL. El primer shader calculó en paralelo las contribuciones al gradiente de la pendiente y del intercepto, con grupos de trabajo de 64 invocaciones. El segundo shader utilizó un grupo de 128 invocaciones y memoria compartida para realizar una reducción paralela por etapas; al finalizar, una invocación actualizó los dos parámetros del modelo. Las operaciones de las 500 iteraciones se codificaron y enviaron a la cola de cómputo.

La implementación de referencia creó tensores con los mismos datos, definió las variables de pendiente e intercepto y utilizó el optimizador de descenso de gradiente estocástico de TensorFlow.js con la misma tasa de aprendizaje. La función de pérdida fue el error cuadrático medio. El código que integra ambas alternativas y ejecuta la comparación se encuentra en el repositorio del proyecto [@ProyectoWebGPU2026].

Antes de medir se ejecutó una ronda de calentamiento por tecnología. Después se realizaron diez repeticiones, alternando el orden de ejecución entre WebGPU y TensorFlow.js. El tiempo se midió con `performance.now()`, que proporciona marcas de tiempo de alta resolución en milisegundos [@PerformanceNow]. Los tiempos registrados corresponden al intervalo de entrenamiento medido por cada función y no al tiempo total de inicialización de la aplicación.

== Técnicas de análisis

El error cuadrático medio se calculó como:

$ "MSE" = frac(1, n) sum_(i=1)^n (hat(y)_i - y_i)^2 $

Se registraron la pendiente, el intercepto y el MSE de la última repetición de cada implementación. Para los tiempos se calcularon promedio, desviación estándar poblacional, mínimo y máximo. La diferencia relativa se calculó respecto al promedio de TensorFlow.js:

$ D = frac(T_("TF") - T_("WebGPU"), T_("TF")) times 100 $

== Consideraciones éticas

El experimento utilizó datos sintéticos generados por el propio programa, por lo que no involucró información personal, participantes ni decisiones automatizadas sobre personas. La principal consideración de reproducibilidad es documentar los parámetros y límites de la prueba para evitar presentar los resultados como una conclusión universal sobre el rendimiento de WebGPU.

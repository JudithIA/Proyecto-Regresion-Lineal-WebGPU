#import "../components.typ": note-box

= Introducción

== Contexto y problema

La regresión lineal es un método de aprendizaje automático supervisado que permite representar la relación entre una variable de entrada y una variable de salida mediante una función lineal. Aunque su formulación es sencilla, el entrenamiento requiere realizar operaciones repetidas sobre los datos para calcular el error, obtener gradientes y actualizar los parámetros del modelo. Estas operaciones ofrecen una oportunidad para estudiar la ejecución paralela cuando los cálculos se distribuyen entre múltiples unidades de procesamiento.

WebGPU proporciona una interfaz web para utilizar capacidades de la unidad de procesamiento gráfico tanto en tareas gráficas como en operaciones de cómputo general [@WebGPU2026]. En este entorno, los programas de sombreado se escriben con WGSL, lenguaje definido para WebGPU [@WGSL2026]. Por otra parte, TensorFlow.js permite desarrollar y ejecutar modelos de aprendizaje automático desde JavaScript, incluso dentro del navegador [@TensorFlowJS].

El problema abordado consiste en implementar el entrenamiento de una regresión lineal con WebGPU y comparar sus resultados numéricos y tiempos de ejecución con una versión equivalente en TensorFlow.js. La comparación se limita a la configuración experimental utilizada en este proyecto.

== Antecedentes

WebGPU organiza el acceso al dispositivo mediante recursos como buffers, módulos de sombreado y etapas de cómputo. Esta organización permite distribuir operaciones entre invocaciones paralelas y coordinar el intercambio de datos dentro de un grupo de trabajo [@WebGPU2026; @WGSL2026]. TensorFlow.js, en cambio, ofrece una interfaz de alto nivel para construir operaciones y entrenar modelos desde JavaScript [@TensorFlowJS]. En este proyecto se utiliza su backend WebGL como referencia de comparación; por ello, el contraste corresponde a dos implementaciones concretas y no a una comparación entre todas las capacidades posibles de ambas tecnologías.

== Objetivo y alcance

El objetivo general es desarrollar una implementación vectorizada de regresión lineal con WebGPU y WGSL, y evaluar su comportamiento frente a una implementación con TensorFlow.js mediante la comparación de los parámetros aprendidos, el error cuadrático medio y el tiempo de entrenamiento.

Como objetivos específicos se busca: (1) generar un conjunto de datos controlado; (2) implementar el cálculo paralelo de gradientes y su reducción; (3) ejecutar ambas alternativas bajo los mismos parámetros generales de entrenamiento; y (4) registrar estadísticas de tiempo mediante diez repeticiones. El alcance se limita a una regresión lineal con una variable de entrada y 128 observaciones sintéticas.


#note-box(
  [Pregunta de investigación],
  [¿La implementación de regresión lineal con WebGPU y WGSL permite obtener parámetros y un error cuadrático medio comparables a los de TensorFlow.js, y reducir el tiempo de entrenamiento en la configuración experimental utilizada?],
)


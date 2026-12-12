#pagebreak()
= Anexos

== Anexo A. Configuración experimental

- Observaciones: 128.
- Iteraciones: 500.
- Tasa de aprendizaje: 0.1.
- Relación objetivo: $y = 3x + 5$.
- Parámetros iniciales: pendiente 0 e intercepto 0.
- Implementación propia: JavaScript, WebGPU y WGSL.
- Implementación de referencia: TensorFlow.js con backend WebGL.
- Calentamiento: una ejecución por tecnología.
- Medición: diez repeticiones por tecnología, alternando el orden.

== Anexo B. Código fuente y reproducibilidad

El código fuente, los archivos de ejecución y las evidencias complementarias se encuentran en el repositorio público del proyecto:

#link("https://github.com/JudithIA/Proyecto-Regresion-Lineal-WebGPU")[https://github.com/JudithIA/Proyecto-Regresion-Lineal-WebGPU]

El archivo principal de la implementación comparativa es `src/main.js`. En él se encuentran la generación de datos, el entrenamiento WebGPU, el entrenamiento con TensorFlow.js y el procedimiento de evaluación. Para reproducir el experimento se requiere un navegador compatible con WebGPU y las dependencias del proyecto.

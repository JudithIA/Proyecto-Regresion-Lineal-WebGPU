= Conclusiones

Se desarrolló una implementación de regresión lineal con WebGPU y WGSL que calcula los gradientes en paralelo, realiza su reducción mediante memoria compartida y actualiza los parámetros del modelo. La comparación con TensorFlow.js, usando el backend WebGL, mostró que ambas alternativas obtuvieron los mismos valores de pendiente e intercepto a cinco decimales y errores cuadráticos medios muy similares.

En la configuración experimental realizada, WebGPU registró un tiempo promedio de 9.120 ms, frente a 624.170 ms de TensorFlow.js. La reducción relativa del tiempo promedio de entrenamiento fue de 98.54 %. Por lo tanto, el objetivo de implementar el modelo y contrastar su resultado numérico y tiempo de ejecución se cumplió para el conjunto sintético utilizado.

La conclusión debe mantenerse dentro de ese alcance. El tamaño de los datos fue pequeño, la relación no incluyó ruido y la comparación se realizó en un solo entorno. Los resultados no demuestran que WebGPU siempre supere a TensorFlow.js, sino que la implementación desarrollada tuvo menor tiempo en esta prueba específica.

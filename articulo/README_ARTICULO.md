# Artículo: Regresión Lineal Vectorizada con WebGPU

Este proyecto contiene el artículo académico desarrollado para el proyecto final de la asignatura Aprendizaje Automático. Para su elaboración se utilizó la plantilla Typst proporcionada por el profesor, adaptando la portada, el contenido y las referencias al tema de regresión lineal vectorizada con WebGPU.

## Archivos principales
- `main.typ`: punto de entrada del documento.
- `data.typ`: datos de portada.
- `sections/`: contenido del artículo.
- `referencias.bib`: bibliografía en formato BibTeX.
- `assets/evidencia_resultados_10_repeticiones.png`: evidencia real de la evaluación.
- `cover.typ`, `styles.typ`, `components.typ`, `fonts/` y los logotipos institucionales: componentes conservados de la plantilla original.

## Compilar
Desde la carpeta `typstprj`, ejecutar:

```bash
typst compile main.typ articulo_regresion_lineal_webgpu.pdf --font-path fonts
```

En Typst Web, cargar la carpeta completa y abrir `main.typ`. No mover ni renombrar las carpetas `assets`, `fonts` y `sections`.

## Datos de portada
Autora: Judith Negrete Martinez  
Matrícula: M261131066  
Correo: M261131066@gamadero.tecnm.mx  
Asignatura: Aprendizaje Automático  
Docente: MTRO. Jorge Ivan Rivalcoba Rivas

El código fuente del experimento se encuentra en https://github.com/JudithIA/Proyecto-Regresion-Lineal-WebGPU.

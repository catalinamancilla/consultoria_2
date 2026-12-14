# Guía de Uso, Mantenimiento y Actualización del Proyecto

*Proyecto:* Proyección de Demanda Habitacional 2027–2031, Tipologías Residenciales y Estrategia Territorial.

*Curso:* Consultoría Estadística II (IES-423 · Hito II)  
*Contraparte:* Constructora e Inmobiliaria Independencia.  
*Repositorio:* https://github.com/catalinamancilla/consultoria_2

---

# 1. Propósito de esta guía

Este documento explica cómo utilizar, mantener y actualizar el proyecto de consultoría estadística.

Su objetivo es facilitar la continuidad del trabajo, permitiendo que otros integrantes del equipo o futuros usuarios puedan ejecutar el análisis, actualizar las fuentes de información, regenerar los resultados y mantener la aplicación interactiva.

El análisis estadístico se encuentra concentrado en un único documento R Markdown:

informe_final.Rmd

La aplicación Shiny funciona de manera independiente y dispone de sus propios archivos auxiliares.

# 2. Estructura general del proyecto

El repositorio contiene los siguientes elementos:

| Archivo o carpeta | Función |
|---|---|
| Base_datos/ | Almacena las bases de datos utilizadas en el análisis. |
| Bibliografía/ | Contiene los antecedentes bibliográficos. |
| Shiny/ | Contiene la aplicación interactiva. |
| Shiny/R/ | Contiene funciones auxiliares propias de Shiny. |
| Shiny/data/ | Almacena los archivos procesados .rds. |
| informe_final.Rmd | Contiene el código completo del análisis estadístico. |
| informe_final.pdf | Informe final generado desde R Markdown. |
| instalar_paquetes.R | Script para instalar las dependencias del proyecto. |
| session_info.txt | Información del entorno computacional. |
| consultoria_2.Rproj | Archivo de configuración del proyecto RStudio. |
| README.md | Presentación e instrucciones generales del repositorio. |

*Importante:* No se deben eliminar ni mover archivos o carpetas sin revisar previamente sus dependencias.

# 3. Uso del proyecto

## 3.1. Abrir el proyecto

1. Descargar el repositorio desde GitHub mediante Code → Download ZIP.
2. Descomprimir el archivo.
3. Abrir consultoria_2.Rproj con RStudio.
4. Comprobar el directorio de trabajo:

r
getwd()


El directorio debe corresponder a la carpeta principal del proyecto.

## 3.2. Instalar dependencias

En la consola de RStudio ejecutar:

r
source("instalar_paquetes.R")


Para generar el informe PDF también se necesita una distribución LaTeX compatible con XeLaTeX.

Si no se encuentra instalada TinyTeX:

r
tinytex::install_tinytex()


# 4. Ejecución y actualización del informe estadístico

## 4.1. Ejecutar el informe

1. Abrir informe_final.Rmd.
2. Presionar el botón Knit.
3. Esperar que termine el procesamiento.
4. Revisar el PDF generado.

También se puede ejecutar mediante:

r
rmarkdown::render(
  "informe_final.Rmd",
  output_file = "informe_final.pdf"
)


## 4.2. Actualizar el contenido del informe

Cuando se necesite modificar el análisis:

1. Abrir informe_final.Rmd.
2. Identificar la sección que requiere actualización.
3. Modificar el código, texto, tablas o gráficos correspondientes.
4. Ejecutar nuevamente el documento completo.
5. Revisar los resultados y comprobar que no existan errores.
6. Actualizar informe_final.pdf.

El archivo R Markdown es la fuente principal del informe. El PDF debe corresponder siempre a la última versión validada del documento.

## 4.3. Recomendaciones

- Mantener todo el análisis estadístico dentro de informe_final.Rmd.
- No trasladar el análisis a módulos externos sin una decisión expresa del equipo.
- Conservar las semillas aleatorias utilizadas en las simulaciones.
- Comprobar los resultados después de modificar parámetros.
- No reemplazar el PDF sin verificar previamente su contenido.

# 5. Actualización de las bases de datos

Las fuentes originales utilizadas por el estudio se encuentran en Base_datos/.

Cuando se disponga de información nueva:

1. Identificar la fuente oficial.
2. Descargar la nueva versión de la base.
3. Comprobar su fecha, cobertura territorial y formato.
4. Revisar los nombres y tipos de variables.
5. Comparar la estructura con la base anterior.
6. Reemplazar o incorporar el archivo correspondiente en Base_datos/.
7. Actualizar Base_datos/DICCIONARIO_DATOS.md.
8. Revisar el código del informe para comprobar que pueda procesar la nueva información.
9. Ejecutar nuevamente el informe.
10. Revisar los resultados antes de publicar la actualización.

*Precaución:* No se deben reemplazar bases de datos solamente porque tengan el mismo nombre. Es necesario verificar que sus variables, categorías, períodos y unidades sean compatibles con el análisis.

# 6. Actualización de la aplicación Shiny

La aplicación interactiva se encuentra dentro de la carpeta Shiny/.

## 6.1. Regenerar los datos procesados

Cuando se actualicen las bases originales que utiliza el tablero, se debe evaluar si corresponde regenerar los archivos procesados.

Desde la consola de RStudio, con el proyecto abierto en su carpeta principal, ejecutar:

r
source("Shiny/generar_datos.R", encoding = "UTF-8")


Este procedimiento genera los archivos .rds utilizados por la aplicación.

Después de ejecutarlo:

1. Comprobar que el proceso termine sin errores.
2. Verificar que se hayan generado los archivos esperados.
3. Revisar que los archivos estén dentro de Shiny/data/.
4. Comprobar que la aplicación pueda leerlos correctamente.

## 6.2. Ejecutar Shiny localmente

Para abrir la aplicación desde RStudio:

r
shiny::runApp("Shiny")


Se abrirá el tablero en el navegador.

## 6.3. Actualizar el código de Shiny

Cuando sea necesario modificar gráficos, indicadores, tablas o funcionalidades:

1. Revisar Shiny/app.R.
2. Identificar las funciones auxiliares utilizadas en Shiny/R/.
3. Realizar los cambios necesarios.
4. Ejecutar la aplicación localmente.
5. Comprobar todas las secciones y funcionalidades.
6. Publicar una nueva versión solamente después de validar los cambios.

Los archivos auxiliares de Shiny no forman parte del código del informe estadístico.

# 7. Actualización del repositorio en GitHub

El repositorio público permite consultar y descargar la versión disponible del proyecto.

Cuando se realicen modificaciones, es necesario publicar los archivos actualizados en GitHub.

## 7.1. Actualizaciones sencillas desde GitHub

Para modificar documentación o archivos individuales:

1. Entrar al repositorio.
2. Abrir el archivo que se desea modificar.
3. Seleccionar el botón de edición.
4. Realizar los cambios.
5. Presionar Commit changes.
6. Escribir un mensaje que describa la modificación.

Para incorporar archivos nuevos se puede utilizar Add file → Upload files.

## 7.2. Actualizaciones de varios archivos

Cuando se actualicen simultáneamente el informe, las bases de datos y los archivos de Shiny, se recomienda utilizar GitHub Desktop.

Este programa permite:

- Descargar los cambios existentes.
- Revisar los archivos modificados.
- Registrar los cambios mediante commits.
- Publicar los cambios en GitHub.
- Mantener un historial de versiones.

Para modificaciones importantes se recomienda trabajar en una rama independiente y utilizar un Pull Request antes de integrar los cambios en main.

## 7.3. Archivos que deben actualizarse conjuntamente

| Modificación realizada | Archivos que deben revisarse |
|---|---|
| Cambio en el análisis estadístico | informe_final.Rmd y informe_final.pdf. |
| Actualización de fuentes | Bases correspondientes y DICCIONARIO_DATOS.md. |
| Cambio en los resultados del tablero | Archivos de Shiny/data/ y aplicación. |
| Cambio en las instrucciones | README.md y esta guía, si corresponde. |
| Cambio en el entorno de ejecución | instalar_paquetes.R y session_info.txt, cuando corresponda. |

# 8. Lista de comprobación antes de publicar una actualización

Antes de incorporar una nueva versión al repositorio, verificar:

- [ ] El informe R Markdown se ejecuta sin errores.
- [ ] El PDF corresponde a la última versión del informe.
- [ ] Las tablas y gráficos presentan resultados correctos.
- [ ] Las bases de datos están actualizadas.
- [ ] El diccionario de datos refleja los archivos utilizados.
- [ ] Los archivos procesados de Shiny se generaron correctamente, cuando corresponde.
- [ ] La aplicación Shiny funciona.
- [ ] El README y esta guía están actualizados.
- [ ] Los cambios fueron revisados antes de publicarse.

# 9. Solución de problemas frecuentes

| Problema | Posible solución |
|---|---|
| R no encuentra una base de datos. | Abrir consultoria_2.Rproj y comprobar las rutas relativas. |
| Falta un paquete. | Ejecutar source("instalar_paquetes.R"). |
| No se genera el PDF. | Comprobar la instalación de TinyTeX y la disponibilidad de XeLaTeX. |
| Aparece un error al leer una base. | Revisar la ruta, el nombre del archivo, el formato y la codificación. |
| Shiny no encuentra archivos .rds. | Comprobar Shiny/data/ y evaluar la regeneración mediante Shiny/generar_datos.R. |
| El tablero presenta datos antiguos. | Revisar las fuentes utilizadas y regenerar los archivos procesados cuando corresponda. |
| Los resultados cambian después de actualizar una base. | Revisar la cobertura, las variables, los períodos y los parámetros del análisis. |

# 10. Buenas prácticas para la continuidad del proyecto

Para mantener la calidad y reproducibilidad del trabajo se recomienda:

1. Mantener una copia de respaldo antes de realizar cambios importantes.
2. Registrar las fechas y procedencia de las nuevas bases.
3. Documentar cualquier modificación metodológica.
4. Mantener actualizados los archivos de documentación.
5. Ejecutar el informe completo después de modificar el código.
6. Validar la aplicación Shiny después de actualizar sus datos.
7. Conservar los archivos originales utilizados para cada versión del análisis.
8. Evitar publicar resultados que no hayan sido revisados.

---

*Documento de apoyo para la continuidad y mantenimiento de la consultoría.*

Universidad Católica del Maule  
Consultoría Estadística II — Hito II  
Constructora e Inmobiliaria Independencia

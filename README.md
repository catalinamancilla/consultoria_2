# Proyección de Demanda Habitacional 2027–2031, Tipologías Residenciales y Estrategia Territorial

**Consultoría Estadística II (IES-423 · Hito II)** — Universidad Católica del Maule  
**Contraparte técnica:** Constructora e Inmobiliaria Independencia  
**Equipo consultor:** Javiera Campos y Catalina Mancilla  
**Docente:** Dr. José Miguel Zúñiga Núñez

---

## 1. Descripción del proyecto

El proyecto desarrolla un análisis estadístico y demográfico para proyectar la demanda habitacional entre 2027 y 2031, considerando comunas de las regiones de O'Higgins, Maule y Ñuble.

El estudio busca entregar información que permita orientar la planificación de proyectos habitacionales, la distribución de tipologías residenciales y las decisiones de expansión territorial de Constructora e Inmobiliaria Independencia.

Se utilizan fuentes oficiales públicas, entre ellas INE, MINVU, CASEN y DEIS.

### Objetivo general

Implementar modelos estadísticos y demográficos que permitan proyectar la demanda habitacional comunal, analizar la composición de los hogares y proponer estrategias territoriales para el período 2027–2031.

## 2. Estructura del repositorio

```text
consultoria_2/
│
├── Base_datos/
│   ├── DICCIONARIO_DATOS.md
│   ├── bases de datos CSV
│   ├── bases de datos CSV.GZ
│   └── bases de datos Excel
│
├── Bibliografía/
│   ├── artículos científicos en PDF
│   └── INDICE_ARTICULOS.md
│
├── Shiny/
│   ├── app.R
│   ├── generar_datos.R
│   ├── R/
│   │   └── utils.R
│   ├── www/
│   │   └── custom.css
│   └── data/
│       └── archivos .rds
│
├── consultoria_2.Rproj
├── informe_final.Rmd
├── informe_final.pdf
├── instalar_paquetes.R
├── session_info.txt
├── borrador_presentacion_hito2.pdf
├── README.md
└── .gitignore
```

**Importante:** El análisis estadístico del informe está integrado en un único archivo: `informe_final.Rmd`. No se divide en módulos externos.

La carpeta `Shiny/R/` contiene exclusivamente las funciones auxiliares propias de la aplicación interactiva y es independiente del informe.

## 3. Requisitos de ejecución

Para reproducir el proyecto se requiere:

- R versión 4.2 o superior.
- RStudio.
- R Markdown y Knitr.
- TinyTeX o una distribución LaTeX compatible con XeLaTeX.
- Los paquetes estadísticos utilizados en el informe y en Shiny.

### Instalación de paquetes

Desde la carpeta principal del proyecto, ejecutar en RStudio:

```r
source("instalar_paquetes.R")
```

Si es necesario, instalar manualmente los paquetes:

```r
install.packages(c(
  "rmarkdown",
  "knitr",
  "MASS",
  "tidyverse",
  "readxl",
  "scales",
  "kableExtra",
  "gridExtra",
  "ggrepel",
  "shiny",
  "bslib",
  "plotly",
  "DT",
  "dplyr",
  "tidyr"
))
```

Para instalar TinyTeX, si no se encuentra disponible:

```r
tinytex::install_tinytex()
```

## 4. Instrucciones para ejecutar el informe

### Paso 1. Descargar el repositorio

```bash
git clone https://github.com/catalinamancilla/consultoria_2.git
cd consultoria_2
```

### Paso 2. Abrir el proyecto

Abrir el archivo `consultoria_2.Rproj` desde RStudio.

Esto permite trabajar desde la carpeta principal y utilizar correctamente las rutas relativas.

### Paso 3. Instalar las dependencias

Si es la primera ejecución:

```r
source("instalar_paquetes.R")
```

### Paso 4. Ejecutar el informe

Abrir `informe_final.Rmd` y presionar el botón **Knit** en RStudio.

También se puede ejecutar desde la consola:

```r
rmarkdown::render(
  "informe_final.Rmd",
  output_file = "informe_final.pdf"
)
```

### Resultado

Se genera `informe_final.pdf`.

Todo el código correspondiente al análisis estadístico se encuentra integrado en `informe_final.Rmd`, incluyendo la preparación de datos, los modelos, las simulaciones, las tablas y los gráficos.

## 5. Aplicación interactiva Shiny

El proyecto incluye un tablero interactivo desarrollado en R Shiny.

El tablero permite explorar información territorial, indicadores demográficos, proyecciones de hogares, resultados de modelos y tipologías habitacionales.

**Tablero publicado:**

https://catalina-mancilla.shinyapps.io/dashboard_independencia_v2/

### Ejecución local

Desde la raíz del proyecto, ejecutar:

```r
shiny::runApp("Shiny")
```

También se puede abrir `Shiny/app.R` en RStudio y presionar **Run App**.

### Actualización de datos

Cuando se modifiquen las bases originales, se pueden regenerar los archivos procesados:

```r
source("Shiny/generar_datos.R", encoding = "UTF-8")
```

Este proceso genera los archivos `.rds` utilizados por el tablero dentro de `Shiny/data/`.

La aplicación mantiene sus propios archivos auxiliares en `Shiny/R/`, independientes del documento del informe.

## 6. Fuentes de información

El estudio utiliza información pública proveniente de:

- **INE:** Censos de población y vivienda y proyecciones demográficas.
- **MINVU:** Registros de programas habitacionales DS49 y DS19.
- **CASEN:** Información sobre condiciones socioeconómicas y habitabilidad.
- **DEIS:** Estadísticas de defunciones.
- **Otras fuentes oficiales:** Información de superficies y características de viviendas.

Los archivos originales se encuentran en `Base_datos/`.

El detalle de las fuentes, variables y archivos se documenta en `Base_datos/DICCIONARIO_DATOS.md`.

## 7. Metodología estadística

El informe desarrolla, entre otros, los siguientes procedimientos:

- Análisis exploratorio de datos.
- Preparación, limpieza y validación de bases.
- Análisis de población y hogares.
- Descomposición aditiva (*Shift-Share*).
- Proyección de formación neta de hogares mediante el modelo adaptado de Mankiw-Weil.
- Modelos Lineales Generalizados (Poisson y Binomial Negativo).
- Simulación Monte Carlo con 5.000 repeticiones.
- Validación cruzada LOOCV.
- Análisis de composición de hogares.
- Aplicación de la Regla de las 100 viviendas.
- Análisis de sensibilidad y diagnóstico de modelos.

Los procedimientos, resultados, tablas y gráficos se encuentran desarrollados en el documento `informe_final.Rmd`.

## 8. Reproducibilidad

Para facilitar la reproducción de los resultados:

- Se utiliza una estructura de carpetas con rutas relativas.
- Se conservan las bases de datos originales.
- Se documentan las dependencias de R.
- Se utiliza una semilla aleatoria definida en los procedimientos correspondientes.
- Se incorpora información del entorno computacional mediante `sessionInfo()`.

El archivo `session_info.txt` contiene información del entorno utilizado durante el desarrollo del proyecto.

## 9. Consideraciones finales

Este repositorio reúne los antecedentes, bases de datos, procedimientos estadísticos, resultados y herramientas interactivas desarrolladas para la consultoría.

El informe técnico se mantiene en un único documento R Markdown, permitiendo consultar y reproducir el análisis desde un solo archivo.

La aplicación Shiny funciona de manera independiente y permite explorar los resultados mediante un tablero interactivo.

---

**Universidad Católica del Maule**  
**Consultoría Estadística II — Hito II**  
**Constructora e Inmobiliaria Independencia**
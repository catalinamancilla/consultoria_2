# Proyección de Demanda Habitacional 2027–2031, Tipologías Residenciales y Estrategia Territorial

**Consultoría Estadística II (IES-423 · Hito II)** — Universidad Católica del Maule  
**Contraparte técnica:** Constructora e Inmobiliaria Independencia  
**Equipo consultor:** Javiera Campos & Catalina Mancilla (Grupo Demanda Habitacional)  
**Docente:** Dr. José Miguel Zúñiga Núñez  
**Repositorio GitHub:** [`catalinamancilla/consultoria_2`](https://github.com/catalinamancilla/consultoria_2)  
**Tablero en línea (Shinyapps.io):** [Dashboard Ejecutivo Constructora Independencia](https://catalina-mancilla.shinyapps.io/dashboard_independencia_v2/)

---

## Tabla de contenidos

1. [Objetivo del proyecto y problema que aborda](#1-objetivo-del-proyecto-y-problema-que-aborda)
2. [Estructura del repositorio](#2-estructura-del-repositorio)
3. [Requisitos de ejecución](#3-requisitos-de-ejecución)
4. [Instrucciones para ejecutar el informe](#4-instrucciones-para-ejecutar-el-informe)
5. [Instrucciones para ejecutar y actualizar Shiny](#5-instrucciones-para-ejecutar-y-actualizar-shiny)
6. [Descripción de los scripts](#6-descripción-de-los-scripts)
7. [Correspondencia entre código y resultados](#7-correspondencia-entre-código-y-resultados)

---

## 1. Objetivo del proyecto y problema que aborda

### Problema de negocio
**Constructora e Inmobiliaria Independencia** desarrolla proyectos habitacionales principalmente en la **Región del Maule** y evalúa expandir su operación hacia las regiones de **O'Higgins** y **Ñuble** durante el horizonte **2027–2031**. Históricamente, la oferta inmobiliaria se ha concentrado en viviendas de tres dormitorios orientadas a familias tradicionales con hijos. Sin embargo, los datos intercensales (2017–2024) y las proyecciones oficiales del INE muestran transformaciones demográficas relevantes:

- **Desacople demográfico y reducción del tamaño del hogar:** Entre 2017 y 2024, el número de hogares creció más rápido que la población en 18 de las 19 comunas prioritarias. La descomposición aditiva indica que la disminución del tamaño promedio del hogar explica el 70,4 % del crecimiento estimado en Talca y el 67,1 % en Chillán.
- **Envejecimiento poblacional:** Las proyecciones del INE anticipan un incremento del 33,4 % en la población de 65 años y más entre 2024 y 2031 en las 19 comunas prioritarias.
- **Brechas de habitabilidad y asequibilidad:** Persisten necesidades asociadas a hacinamiento, allegamiento externo y capacidad de pago regional (CASEN 2024).

La pregunta central de la consultoría es **cuántas viviendas, en qué comunas y con qué distribución por tamaño de hogar** conviene planificar para 2027–2031, diferenciando rigurosamente entre necesidad habitacional ($Y_1$), formación neta de hogares ($Y_2$) y viviendas vinculadas a programas MINVU ($Y_3$), dado que no se dispone de series comerciales internas de ventas ($Y_6$).

### Objetivo general
Implementar modelos estadísticos y demográficos basados en fuentes oficiales públicas chilenas (INE, MINVU, CASEN y DEIS) para proyectar la demanda habitacional comunal durante **2027–2031** en **O'Higgins, Maule y Ñuble**, orientando la planificación de tipologías residenciales y la estrategia territorial de Constructora e Inmobiliaria Independencia.

### Objetivos específicos
1. Analizar los cambios intercensales de población y hogares (2017–2024) en 84 comunas (con foco en 19 comunas prioritarias) mediante tasas de crecimiento, desacople demográfico y descomposición aditiva (*shift-share*).
2. Estimar la formación neta de hogares 2026–2031 ($Y_2$) mediante el **modelo adaptado de Mankiw–Weil** y modelar los registros administrativos MINVU ($Y_3$) mediante **Modelos Lineales Generalizados (MLG) de conteo** (Poisson y Binomial Negativo).
3. Evaluar los modelos de conteo mediante AIC, BIC, dispersión de Pearson, distancia de Cook y validación cruzada dejando una comuna fuera (**LOOCV**) frente a un modelo inercial, junto con análisis de escenarios y **simulación Monte Carlo exploratoria** (5.000 réplicas por trayectoria, `set.seed(123)`).
4. Estimar una distribución referencial de viviendas para hogares de **1 persona, 2 personas y 3 o más personas** al año 2031 mediante la **Regla de las 100 viviendas**.
5. Priorizar comunas y fases estratégicas de consolidación y expansión según crecimiento proyectado, sensibilidad y presencia actual de la empresa.

---

## 2. Estructura del repositorio

```text
consultoria_2/
├── consultoria_2.Rproj               # Proyecto RStudio (fija rutas relativas desde la raíz)
├── .gitignore                        # Exclusión de temporales de sesión y compilación
├── README.md                         # Documentación general del proyecto
├── instalar_paquetes.R               # Instalador automático de dependencias R / TinyTeX
├── session_info.txt                  # Registro del entorno computacional (R 4.4.3)
├── informe_final_corregido.Rmd       # Documento maestro en R Markdown
├── informe_final_corregido.pdf       # Informe técnico final compilado en PDF
├── borrador_presentacion_hito2.pdf   # Presentación ejecutiva Beamer (Hito II)
├── R/                                # Módulos reproducibles de datos, modelos y producto
│   ├── 01_carga_y_preparacion.R      # Lectura desde Base_datos/, validación y panel (84 / 19)
│   ├── 02_modelos_y_simulacion.R     # Mankiw-Weil (Y2), Monte Carlo (seed 123), GLM Y3 y LOOCV
│   └── 03_composicion_y_regla100.R   # Composición 2031 y Regla de las 100 viviendas
├── Base_datos/                       # Fuentes oficiales públicas y diccionario (sin datos sensibles)
│   ├── DICCIONARIO_DATOS.md          # Diccionario de variables, fuentes y nota ética
│   ├── DS49_DS19_viviendas.csv
│   ├── V1_Viviendas-y-hogares-censados.xlsx
│   ├── V3_N-de-dormitorios-hacinamiento-y-viv-con-mas-de-un-hogar.xlsx
│   ├── Vivienda_Casen_2024.xlsx
│   ├── base_superficie_viviendas.csv
│   ├── censo2017_hogares_comunal.csv
│   ├── censo2017_hogares_regiones.csv.gz     # Microdatos comprimidos (.csv.gz)
│   ├── censo2017_viviendas_comunal.csv
│   ├── censo2017_viviendas_regiones.csv.gz   # Microdatos comprimidos (.csv.gz)
│   ├── defunciones_regionales.csv
│   ├── estimaciones-y-proyecciones-2002-2035-comunas.csv
│   └── proyeccion_composicion_hogares_2031.csv
├── Bibliografía/                     # Artículos científicos en PDF (respaldo de revisión)
│   ├── 01_... a 25_...pdf            # 23 artículos científicos (Anexo A)
│   └── INDICE_ARTICULOS.md           # Índice comentado de referencias bibliográficas
└── Shiny/                            # Código completo del tablero interactivo R Shiny
    ├── generar_datos.R               # Script ETL que genera los 29 .rds desde Base_datos/
    ├── app.R                         # Aplicación Shiny (UI + Server)
    ├── R/
    │   └── utils.R                   # Paleta corporativa, KPIs y funciones de formato
    ├── www/
    │   └── custom.css                # Hoja de estilos corporativa
    └── data/                         # 29 objetos .rds preprocesados para el tablero
```

### Descripción de archivos y carpetas principales

| Archivo / Carpeta | Función |
| :--- | :--- |
| [consultoria_2.Rproj](consultoria_2.Rproj) | Archivo de proyecto RStudio que garantiza que todas las rutas relativas (`Base_datos/`, `R/`, `Shiny/`) funcionen desde la raíz. |
| [instalar_paquetes.R](instalar_paquetes.R) | Verifica e instala automáticamente los paquetes de R requeridos para compilar el informe y ejecutar Shiny. |
| [session_info.txt](session_info.txt) | Registro exacto de la versión de R (`4.4.3`), plataforma y versiones de paquetes utilizados (`sessionInfo()`). |
| [informe_final_corregido.Rmd](informe_final_corregido.Rmd) | Documento maestro en R Markdown que llama a los módulos en `R/`, renderiza todas las tablas y figuras, incluye `sessionInfo()` en el Anexo D y genera [informe_final_corregido.pdf](informe_final_corregido.pdf). |
| [R/](R/) | Scripts modulares que separan la carga y limpieza (`01`), el modelamiento estadístico y simulación (`02`) y la composición habitacional (`03`). |
| [Base_datos/](Base_datos/) | Contiene las 12 bases públicas del estudio (incluidos archivos comprimidos `.csv.gz`) y [Base_datos/DICCIONARIO_DATOS.md](Base_datos/DICCIONARIO_DATOS.md). |
| [Bibliografía/](Bibliografía/) | Contiene 23 artículos científicos en PDF e `INDICE_ARTICULOS.md` que respaldan el marco teórico y el Anexo A. |
| [Shiny/](Shiny/) | Aplicación interactiva completa (`app.R`, `generar_datos.R`, `R/utils.R`, `www/custom.css` y los 29 archivos `.rds` en `data/`). |
| [borrador_presentacion_hito2.pdf](borrador_presentacion_hito2.pdf) | Presentación ejecutiva del Hito II en formato PDF. |

---

## 3. Requisitos de ejecución

### Software base
- **R** versión **$\ge 4.2$** (probado y validado en **R 4.4.3**; ver [session_info.txt](session_info.txt)).
- **RStudio** (recomendado; incluye **Pandoc** para R Markdown y botón **Run App** para Shiny).
- **Motor LaTeX (`xelatex`):** requerido para compilar [informe_final_corregido.Rmd](informe_final_corregido.Rmd) a PDF (se recomienda **TinyTeX**).

### Instalación de paquetes
Ejecutar desde la raíz del proyecto:

```r
source("instalar_paquetes.R")
```

O instalar manualmente según componente:

```r
# Paquetes para el informe y los scripts modulares en R/
install.packages(c(
  "rmarkdown", "knitr", "MASS", "tidyverse", "readxl",
  "scales", "kableExtra", "gridExtra", "ggrepel", "tinytex"
))

# Instalar TinyTeX si no se dispone de distribución LaTeX / xelatex
tinytex::install_tinytex()

# Paquetes para el tablero R Shiny
install.packages(c("shiny", "bslib", "plotly", "DT", "dplyr", "tidyr", "scales"))
```

---

## 4. Instrucciones para ejecutar el informe

1. **Clonar o descargar el repositorio:**
   ```bash
   git clone https://github.com/catalinamancilla/consultoria_2.git
   cd consultoria_2
   ```
2. **Abrir el proyecto en RStudio:** hacer doble clic en [consultoria_2.Rproj](consultoria_2.Rproj) para fijar la raíz del repositorio como directorio de trabajo.
3. **Instalar dependencias** (si es primera ejecución):
   ```r
   source("instalar_paquetes.R")
   ```
4. **Compilar el informe:**
   - **Desde RStudio:** abrir [informe_final_corregido.Rmd](informe_final_corregido.Rmd) y presionar **Knit**.
   - **Desde consola de R:**
     ```r
     rmarkdown::render("informe_final_corregido.Rmd", output_file = "informe_final_corregido.pdf")
     ```
5. **Resultado:** genera [informe_final_corregido.pdf](informe_final_corregido.pdf) con rutas relativas, semilla `123` y `sessionInfo()` en el Anexo D.

---

## 5. Instrucciones para ejecutar y actualizar Shiny

El tablero está publicado en línea en [catalina-mancilla.shinyapps.io/dashboard_independencia_v2](https://catalina-mancilla.shinyapps.io/dashboard_independencia_v2/). Para ejecutarlo localmente o actualizar su despliegue:

### Ejecución local
1. Abrir [consultoria_2.Rproj](consultoria_2.Rproj) en RStudio (asegurando el directorio de trabajo en la raíz).
2. *(Opcional)* Si se modificaron bases en [Base_datos/](Base_datos/), regenerar los 29 archivos `.rds` en `Shiny/data/`:
   ```r
   source("Shiny/generar_datos.R", encoding = "UTF-8")
   ```
3. Iniciar la aplicación Shiny:
   - **Desde RStudio:** abrir [Shiny/app.R](Shiny/app.R) y presionar **Run App**.
   - **Desde consola de R:**
     ```r
     shiny::runApp("Shiny")
     ```

### Actualización de datos y redespliegue en `shinyapps.io`
```r
# 1. Regenerar los 29 archivos .rds en Shiny/data/
source("Shiny/generar_datos.R", encoding = "UTF-8")

# 2. Probar localmente antes de publicar
shiny::runApp("Shiny")

# 3. Desplegar actualización en shinyapps.io (requiere cuenta configurada con rsconnect)
rsconnect::deployApp(
  appDir  = "Shiny",
  appName = "dashboard_independencia_v2"
)
```

---

## 6. Descripción de los scripts

| Script | Responsabilidad específica |
| :--- | :--- |
| [R/01_carga_y_preparacion.R](R/01_carga_y_preparacion.R) | Verifica la presencia de archivos en `Base_datos/`, carga las 7 fuentes (incluyendo la lectura directa de `censo2017_hogares_regiones.csv.gz`), recodifica códigos INE (`San Clemente` `7108 -> 7109`, `Teno` `7306 -> 7308`), construye `panel_comunal` (84 comunas) y `panel_eda` (19 comunas prioritarias), y valida integridad con `stopifnot()`. |
| [R/02_modelos_y_simulacion.R](R/02_modelos_y_simulacion.R) | Calcula tasas de jefatura y proyecciones de hogares 2026–2031 ($Y_2$) bajo tres escenarios (*Estable*, *Tendencial* y *Ampliado*); ejecuta la simulación Monte Carlo (`set.seed(123)`, 5.000 réplicas por comuna); ajusta los MLG Poisson y Binomial Negativo sobre $Y_3$ (`n = 26`), calcula distancia de Cook y ejecuta validación cruzada LOOCV frente al modelo inercial. |
| [R/03_composicion_y_regla100.R](R/03_composicion_y_regla100.R) | Integra `Base_datos/proyeccion_composicion_hogares_2031.csv`, proyecta hogares por tamaño (`1P`, `2P`, `3+P`) al 2031 y aplica el algoritmo `redondea_a_100()` validando suma exacta igual a 100 por comuna. |
| [informe_final_corregido.Rmd](informe_final_corregido.Rmd) | Orquesta los módulos `R/01` a `R/03` en `carga_y_calculos_globales`, ejecuta pruebas de Wald (`pruebas_wald_nb`), diagnóstico de residuos y sensibilidad de Cook (`glm_diagnostico`, `sensibilidad_cook`), y genera las 7 figuras y 27 tablas en PDF más el Anexo D (`sessionInfo()`). |
| [Shiny/generar_datos.R](Shiny/generar_datos.R) | Script ETL autónomo que lee desde `Base_datos/`, replica exactamente las métricas del informe y exporta los 29 objetos `.rds` a `Shiny/data/`. |
| [Shiny/app.R](Shiny/app.R) | Interfaz `bslib` + servidor Reactivo en 4 módulos (*Panorama y EDA*, *Proyecciones Y2 y Monte Carlo*, *Regla 100, Tipologías y GLM Y3*, y *Fichas, Estrategia y Señales*), con gráficos `plotly`, tablas `DT` y descargas CSV. |
| [Shiny/R/utils.R](Shiny/R/utils.R) | Define la paleta institucional (`PALETA`), tarjetas KPI (`crear_kpi_card`), tema de gráficos (`aplicar_tema_plotly`) y formato numérico (`formatear_entero`, `formatear_decimal`, `tabla_dt`). |

---

## 7. Correspondencia entre código y resultados

### A. Figuras del informe (`informe_final_corregido.Rmd` $\rightarrow$ `informe_final_corregido.pdf`)

| Figura | Módulo origen (datos/modelo) | Chunk visual en `informe_final_corregido.Rmd` | Descripción | Equivalente en `Shiny/app.R` (`.rds`) |
| :---: | :--- | :--- | :--- | :--- |
| **Figura 1** | `R/01_carga_y_preparacion.R` | `eda_top15_comp` | Top 15 comunas por volumen de hogares y tamaño medio (2024) y desacople hogares vs. población (2017–2024). | `plot_top_hogares`, `plot_desacople` (`panel_eda.rds`) |
| **Figura 2** | `R/01_carga_y_preparacion.R` | `eda_crec_fam` | Top 15 comunas por crecimiento porcentual de hogares y composición familiar Censo 2017 (`TIPO_HOGAR` 1–7). | `plot_comp_familiar_17` (`panel_eda.rds`, `comp_familiar_17.rds`) |
| **Figura 3** | `R/01_carga_y_preparacion.R` | `eda_fisico` | Participación histórica casas vs. departamentos (2017) y $\text{m}^2/\text{persona}$ por tipología (umbral $<15\text{ m}^2$). | `plot_parque_17`, `plot_densidad_espacial` (`habitabilidad_19.rds`, `superficie_eda.rds`) |
| **Figura 4** | `R/01_carga_y_preparacion.R` | `cohortes_minvu` | Estructura etaria y variación 2024–2031 (INE) y viviendas registradas por programa MINVU y región. | `plot_cohortes`, `plot_minvu_prog` (`cohortes_19.rds`, `programas_minvu_19.rds`) |
| **Figura 5** | `R/02_modelos_y_simulacion.R` | `sensibilidad_y_mc` | Banda entre escenarios alternativos (2027–2031) e incertidumbre Monte Carlo (`P2,5`, mediana, `P97,5`). | `plot_trayectoria_y2`, `plot_barras_escenarios` (`proyecciones_anuales.rds`, `incertidumbre_y2.rds`) |
| **Figura 6** | `R/02_modelos_y_simulacion.R` | `glm_diagnostico` | Residuos de devianza vs. valores ajustados y distancia de Cook por comuna del MLG Binomial Negativo. | `plot_glm_residuos`, `plot_glm_cook` (`diag_glm_df.rds`) |
| **Figura 7** | `R/03_composicion_y_regla100.R` | `fig_composicion_2031` | Composición de hogares por tamaño: observada Censo 2017 vs. proyectada al 2031 (escenario tendencial). | `plot_comp_9_foco` (`proyeccion_hogares_tamano_2031.rds`) |

### B. Tablas del informe (`informe_final_corregido.Rmd` $\rightarrow$ `informe_final_corregido.pdf`)

| Tabla | Módulo origen (datos/modelo) | Chunk en `informe_final_corregido.Rmd` | Contenido | Equivalente en `Shiny/app.R` (`.rds`) |
| :---: | :--- | :--- | :--- | :--- |
| **Tablas 1–3** | Narrativa / alcance | `clasificacion_territorial`, `trazabilidad_a1`, `trazabilidad_a2` | Alcance territorial, matriz requerimientos–métodos y trazabilidad de observaciones previas. | — *(marco del informe)* |
| **Tablas 4–8** | `R/01_carga_y_preparacion.R` | `fuentes_oficiales`, `diccionario`, `auditoria_fuentes`, `dimensiones_demanda`, `alcance_variables` | Fuentes oficiales, diccionario de variables, auditoría de cobertura y diferenciación $Y_1$ / $Y_3$ / $Y_6$. | Pestaña Metodología y [DICCIONARIO_DATOS.md](Base_datos/DICCIONARIO_DATOS.md) |
| **Tabla 9** | Comparativa metodológica | `comparacion_metodos` | Evaluación comparativa de 10 metodologías estadísticas y de ML. | `dt_metodos` (`tabla_metodos.rds`) |
| **Tablas 10–14** | `R/01_carga_y_preparacion.R` | `resumen_regional`, `shift_share`, `hac_alleg_sup`, `superficie_tramos`, `casen_financiero` | Resumen regional (19 y 84 comunas), descomposición aditiva, habitabilidad, tramos $\text{m}^2$ y capacidad de pago CASEN. | `dt_resumen_regional`, `dt_shift_share`, `dt_habitabilidad`, `dt_sup_tramo`, `dt_casen_fin` |
| **Tablas 15–16** | `R/02_modelos_y_simulacion.R` | `proyeccion_y2_completa`, `ejemplo_mankiw_talca` | Proyección de hogares 2026–2031, escenarios, Monte Carlo y ejemplo desarrollado para Talca. | `dt_y2_maestra` (`proyeccion_mankiw_weil.rds`, `incertidumbre_y2.rds`) |
| **Tablas 17–20** | `R/02_modelos_y_simulacion.R` | `glm_resultados`, `pruebas_wald_nb`, `validacion_glm`, `tabla_perfil_talca` | Parámetros MLG Binomial Negativo (`n = 26`), pruebas de Wald, comparación LOOCV y perfil para Talca. | `dt_coefs_nb`, `dt_coefs_nb_red`, `dt_comp_y3`, `dt_sens_cook` |
| **Tablas 21–22** | `R/03_composicion_y_regla100.R` | `regla_100`, `matriz_arquitectonica` | Regla de las 100 viviendas (1P, 2P, 3+P) y características físicas referenciales. | `dt_regla_100`, `dt_matriz_arq` |
| **Tablas 23–25** | `R/02` + `R/03` | `fichas_comunales`, `estrategia_fases`, `senales_gerenciales` | Fichas ejecutivas comunales, priorización por fases y cuadro gerencial de resultados y límites. | `dt_fichas_9`, `dt_estrategia_fases`, `dt_senales`, `dt_riesgos_norm` |
| **Tabla 26** | Respaldo bibliográfico | `anexo_matriz_25` | *(Anexo A)* Matriz bibliográfica auditada (25 estudios). | Respaldo PDF en [`Bibliografía/`](Bibliografía/) |
| **Tabla 27** | `R/02_modelos_y_simulacion.R` | `anexo_anual_y2` | *(Anexo B)* Trayectoria anual tendencial de hogares e incremento acumulado 2027–2031. | `dt_y2_maestra` (`proyecciones_anuales.rds`) |

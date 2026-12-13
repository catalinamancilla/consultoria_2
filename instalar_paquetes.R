# ==============================================================================
# Instalacion de dependencias del proyecto
# Consultoria Estadistica II (IES-423) - Constructora e Inmobiliaria Independencia
# Ejecutar una vez antes de compilar el informe o iniciar Shiny:
#   source("instalar_paquetes.R")
# ==============================================================================

paquetes_informe <- c(
  "rmarkdown",
  "knitr",
  "MASS",
  "tidyverse",
  "readxl",
  "scales",
  "kableExtra",
  "gridExtra",
  "ggrepel",
  "tinytex"
)

paquetes_shiny <- c(
  "shiny",
  "bslib",
  "plotly",
  "DT",
  "dplyr",
  "tidyr",
  "scales"
)

todos <- unique(c(paquetes_informe, paquetes_shiny))
faltantes <- setdiff(todos, rownames(installed.packages()))

if (length(faltantes) > 0) {
  message("Instalando paquetes faltantes: ", paste(faltantes, collapse = ", "))
  install.packages(faltantes, repos = "https://cloud.r-project.org")
} else {
  message("Todos los paquetes de R ya se encuentran instalados.")
}

if (requireNamespace("tinytex", quietly = TRUE) && !tinytex::is_tinytex()) {
  message("Si no cuentas con XeLaTeX en el sistema, ejecuta: tinytex::install_tinytex()")
}

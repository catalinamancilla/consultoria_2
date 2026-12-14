# ==============================================================================
# Utilidades, paleta corporativa y ayudantes visuales
# Constructora e Inmobiliaria Independencia - Dashboard v2
# ==============================================================================

PALETA <- list(
  verde_institucional = "#167D5E",
  verde_lima          = "#AFC50D",
  verde_brillante     = "#0AAC04",
  verde_secundario    = "#559D88",
  verde_claro         = "#EAF4EF",
  gris_grafito        = "#26332F",
  blanco              = "#FFFFFF",
  borde_suave         = "#CFE2D9",
  gris_suave          = "#5A6B65"
)

formatear_entero <- function(x) {
  ifelse(
    is.na(x),
    "—",
    format(
      round(x),
      big.mark = ".",
      decimal.mark = ",",
      scientific = FALSE,
      trim = TRUE
    )
  )
}

formatear_decimal <- function(x, dec = 2) {
  ifelse(
    is.na(x),
    "—",
    format(
      round(x, dec),
      nsmall = dec,
      big.mark = ".",
      decimal.mark = ",",
      scientific = FALSE,
      trim = TRUE
    )
  )
}

formatear_porcentaje <- function(x, dec = 1) {
  ifelse(
    is.na(x),
    "—",
    paste0(formatear_decimal(x, dec = dec), " %")
  )
}

redondear_100 <- function(x) {
  base <- floor(x)
  faltantes <- 100 - sum(base)
  if (faltantes > 0) {
    idx <- order(x - base, decreasing = TRUE)[seq_len(faltantes)]
    base[idx] <- base[idx] + 1
  }
  base
}

crear_kpi_card <- function(titulo, valor, subtitulo = NULL, icono = NULL, variante = "institucional") {
  clase_borde <- switch(
    variante,
    "lima"      = "kpi-card kpi-lima",
    "brillante" = "kpi-card kpi-brillante",
    "secundario"= "kpi-card kpi-secundario",
    "kpi-card kpi-institucional"
  )
  div(
    class = clase_borde,
    div(
      class = "kpi-header",
      span(class = "kpi-title", titulo),
      if (!is.null(icono)) tags$i(class = paste("bi", icono, "kpi-icon"))
    ),
    div(class = "kpi-value", valor),
    if (!is.null(subtitulo)) div(class = "kpi-subtitle", subtitulo)
  )
}

aplicar_tema_plotly <- function(p, titulo = NULL, xlab = NULL, ylab = NULL, leyenda = "h") {
  p %>%
    plotly::layout(
      title = if (!is.null(titulo)) list(
        text = paste0("<b>", titulo, "</b>"),
        font = list(size = 14, color = PALETA$gris_grafito, family = "Inter, Segoe UI, sans-serif"),
        x = 0.01
      ) else NULL,
      paper_bgcolor = PALETA$blanco,
      plot_bgcolor  = PALETA$blanco,
      font = list(color = PALETA$gris_grafito, family = "Inter, Segoe UI, sans-serif", size = 12),
      xaxis = list(
        title = xlab,
        gridcolor = "#E4EEE9",
        zerolinecolor = "#CFE2D9",
        tickfont = list(color = PALETA$gris_grafito)
      ),
      yaxis = list(
        title = ylab,
        gridcolor = "#E4EEE9",
        zerolinecolor = "#CFE2D9",
        tickfont = list(color = PALETA$gris_grafito)
      ),
      legend = list(
        orientation = leyenda,
        y = if (leyenda == "h") -0.18 else 1,
        x = if (leyenda == "h") 0.5 else 1.02,
        xanchor = if (leyenda == "h") "center" else "left",
        font = list(color = PALETA$gris_grafito, size = 11)
      ),
      margin = list(t = if (is.null(titulo)) 24 else 48, r = 20, b = 56, l = 60)
    ) %>%
    plotly::config(displaylogo = FALSE, locale = "es")
}

tabla_dt <- function(df, page_len = 10, dom_str = "frtip") {
  DT::datatable(
    df,
    rownames = FALSE,
    class = "cell-border stripe hover compact",
    options = list(
      pageLength = page_len,
      dom = dom_str,
      scrollX = TRUE,
      language = list(
        search = "Buscar:",
        lengthMenu = "Mostrar _MENU_ registros",
        info = "Mostrando _START_ a _END_ de _TOTAL_ registros",
        paginate = list(previous = "Anterior", `next` = "Siguiente"),
        zeroRecords = "Sin registros coincidentes"
      )
    )
  )
}

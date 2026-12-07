# ==============================================================================
# Dashboard Ejecutivo de Demanda Habitacional 2027-2031 (v2)
# Constructora e Inmobiliaria Independencia - Alineado con informe_final____.Rmd
# ==============================================================================

libs_cand <- c(
  "C:/Users/Catalina Mancilla/AppData/Local/R/win-library/4.4",
  "C:/Users/HP/AppData/Local/R/win-library/4.3"
)
for (p in libs_cand) {
  if (dir.exists(p)) .libPaths(c(p, .libPaths()))
}

library(shiny)
library(bslib)
library(plotly)
library(DT)
library(dplyr)
library(tidyr)
library(scales)

source("R/utils.R")

# Carga de datos procesados desde data/ ----------------------------------------
panel_comunal          <- readRDS("data/panel_comunal.rds")
panel_eda              <- readRDS("data/panel_eda.rds")
resumen_regional       <- readRDS("data/resumen_regional.rds")
shift_share_19         <- readRDS("data/shift_share_19.rds")
comp_familiar_17       <- readRDS("data/comp_familiar_17.rds")
habitabilidad_19       <- readRDS("data/habitabilidad_19.rds")
superficie_eda         <- readRDS("data/superficie_eda.rds")
sup_tramo              <- readRDS("data/sup_tramo.rds")
cohortes_19            <- readRDS("data/cohortes_19.rds")
defunciones_deis       <- readRDS("data/defunciones_deis.rds")
proyeccion_mw          <- readRDS("data/proyeccion_mankiw_weil.rds")
proyecciones_anuales   <- readRDS("data/proyecciones_anuales.rds")
incertidumbre_y2       <- readRDS("data/incertidumbre_y2.rds")
datos_glm              <- readRDS("data/datos_glm.rds")
tabla_comp_y3          <- readRDS("data/tabla_comp_y3.rds")
tabla_coefs_nb         <- readRDS("data/tabla_coefs_nb.rds")
tabla_coefs_nb_red     <- readRDS("data/tabla_coefs_nb_red.rds")
diag_glm_df            <- readRDS("data/diag_glm_df.rds")
sensibilidad_cook      <- readRDS("data/sensibilidad_cook.rds")
programas_minvu_19     <- readRDS("data/programas_minvu_19.rds")
comp_tamano_2031       <- readRDS("data/proyeccion_hogares_tamano_2031.rds")
regla_100_res          <- readRDS("data/regla_100_resultado.rds")
tabla_casen_fin        <- readRDS("data/tabla_casen_fin.rds")
matriz_100_arq         <- readRDS("data/matriz_100_arq.rds")
fichas_directivas      <- readRDS("data/fichas_directivas.rds")
tabla_expansion        <- readRDS("data/tabla_expansion.rds")
tabla_riesgos_norm     <- readRDS("data/tabla_riesgos_normativos.rds")
tabla_senales          <- readRDS("data/tabla_senales.rds")
tabla_metodos          <- readRDS("data/tabla_metodos.rds")

regiones_estudio <- sort(unique(proyeccion_mw$region_corta))
comunas_19       <- sort(unique(proyeccion_mw$comuna))
comunas_foco     <- fichas_directivas$comuna

# Tema bslib con paleta Constructora Independencia -----------------------------
tema_independencia <- bs_theme(
  version   = 5,
  primary   = PALETA$verde_institucional,
  secondary = PALETA$verde_secundario,
  success   = PALETA$verde_brillante,
  warning   = PALETA$verde_lima,
  bg        = PALETA$verde_claro,
  fg        = PALETA$gris_grafito,
  base_font = "Inter, Segoe UI, sans-serif",
  heading_font = "Inter, Segoe UI, sans-serif"
)

# ==============================================================================
# INTERFAZ DE USUARIO (UI)
# ==============================================================================
ui <- page_navbar(
  theme = tema_independencia,
  position = "static-top",
  id = "nav_principal",
  title = div(
    style = "display: flex; align-items: center; gap: 10px;",
    tags$span(
      style = "font-weight: 800; color: #FFFFFF; font-size: 1.08rem; letter-spacing: -0.3px;",
      "CONSTRUCTORA INDEPENDENCIA"
    ),
    tags$span(
      style = "background-color: #AFC50D; color: #26332F; font-size: 0.72rem; font-weight: 800; padding: 2px 8px; border-radius: 999px;",
      "2027–2031"
    )
  ),
  header = tags$head(
    tags$link(rel = "stylesheet", type = "text/css", href = "custom.css"),
    tags$link(rel = "stylesheet", href = "https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css")
  ),

  sidebar = sidebar(
    width = 270,
    title = div(class = "sidebar-title", tags$i(class = "bi bi-sliders2"), " Filtros del Estudio"),
    selectInput(
      "filtro_region",
      "Región:",
      choices = c("Todas (3 regiones)" = "TODAS", regiones_estudio),
      selected = "TODAS"
    ),
    selectInput(
      "filtro_comuna",
      "Comuna prioritaria:",
      choices = comunas_19,
      selected = if ("Talca" %in% comunas_19) "Talca" else comunas_19[1]
    ),
    radioButtons(
      "filtro_escenario",
      "Escenario de hogares (Y2):",
      choices = c(
        "Tendencial (Base)" = "Tendencial",
        "Estable (Conservador)" = "Estable",
        "Ampliado (Expansivo)" = "Ampliado"
      ),
      selected = "Tendencial"
    ),
    checkboxInput(
      "mostrar_mc",
      "Mostrar banda Monte Carlo (P2,5–P97,5)",
      value = TRUE
    ),
    div(
      class = "sidebar-badge-box",
      tags$strong("Alcance verificado:"),
      tags$ul(
        style = "padding-left: 16px; margin: 6px 0 0 0;",
        tags$li("84 comunas auditadas (O'Higgins, Maule, Ñuble)"),
        tags$li("19 comunas prioritarias (Y2)"),
        tags$li("9 comunas foco + 4 polos Fase 2"),
        tags$li("26 comunas MINVU (7109 y 7308 corregidos)")
      )
    )
  ),

  # ----------------------------------------------------------------------------
  # MODULO 1: PANORAMA Y EDA
  # ----------------------------------------------------------------------------
  nav_panel(
    title = "1. Panorama y EDA",
    icon  = tags$i(class = "bi bi-bar-chart-line-fill"),
    div(
      class = "alert-note",
      tags$strong("Enfoque demográfico (Propuesta 02): "),
      "quien demanda vivienda es el hogar y no el individuo aislado. En 18 de las 19 comunas prioritarias el crecimiento intercensal de hogares (2017–2024) superó al poblacional."
    ),
    uiOutput("kpis_eda"),
    br(),
    navset_tab(
      nav_panel(
        "Resumen y Desacople",
        br(),
        layout_columns(
          col_widths = c(6, 6),
          div(
            class = "content-card",
            div(class = "content-card-header", "Volumen de hogares 2024 y tamaño medio (p/h)"),
            plotlyOutput("plot_top_hogares", height = "410px")
          ),
          div(
            class = "content-card",
            div(class = "content-card-header", "Desacople intercensal 2017–2024: Hogares vs. Población (%)"),
            plotlyOutput("plot_desacople", height = "410px")
          )
        ),
        div(
          class = "content-card",
          div(class = "content-card-header", "Resumen macro-regional (19 prioritarias y panel completo de 84 comunas)"),
          DTOutput("dt_resumen_regional")
        )
      ),
      nav_panel(
        "Descomposición Shift-Share",
        br(),
        div(
          class = "alert-lime",
          tags$strong("Lectura shift-share: "),
          "separa el crecimiento estimado de hogares en Efecto Población, Efecto Tamaño (fragmentación del hogar) e Interacción. En capitales como Talca (70,4 %) y Chillán (67,1 %) domina el achicamiento del hogar; en Maule (82,0 %) domina la llegada de población."
        ),
        div(
          class = "content-card",
          div(class = "content-card-header", "Contribución porcentual al crecimiento de hogares (2017–2024)"),
          plotlyOutput("plot_shift_share", height = "420px")
        ),
        div(
          class = "content-card",
          div(class = "content-card-header", "Tabla de descomposición aditiva por comuna"),
          DTOutput("dt_shift_share")
        )
      ),
      nav_panel(
        "Habitabilidad y Densidad Espacial",
        br(),
        layout_columns(
          col_widths = c(7, 5),
          div(
            class = "content-card",
            div(class = "content-card-header", "Parque habitacional histórico: Casas vs. Departamentos (Censo 2017)"),
            plotlyOutput("plot_parque_17", height = "390px")
          ),
          div(
            class = "content-card",
            div(
              class = "content-card-header",
              "Densidad espacial (m²/persona) por tipología",
              span(class = "badge-institucional", "n = 1.180 (código 7109 corregido)")
            ),
            plotlyOutput("plot_densidad_espacial", height = "390px")
          )
        ),
        layout_columns(
          col_widths = c(5, 7),
          div(
            class = "content-card",
            div(class = "content-card-header", "Composición familiar histórica (Censo 2017, códigos 1–7)"),
            plotlyOutput("plot_comp_familiar_17", height = "320px")
          ),
          div(
            class = "content-card",
            div(class = "content-card-header", "Tramos de superficie construida y densidad espacial media"),
            DTOutput("dt_sup_tramo")
          )
        ),
        div(
          class = "content-card",
          div(class = "content-card-header", "Indicadores de hacinamiento, allegamiento externo y verticalización por comuna"),
          DTOutput("dt_habitabilidad")
        )
      ),
      nav_panel(
        "Cohortes Etarias y DEIS",
        br(),
        layout_columns(
          col_widths = c(7, 5),
          div(
            class = "content-card",
            div(class = "content-card-header", "Estructura etaria y variación proyectada 2024–2031 (19 comunas INE)"),
            plotlyOutput("plot_cohortes", height = "360px")
          ),
          div(
            class = "content-card",
            div(class = "content-card-header", "Evolución de defunciones regionales DEIS (2017–2024)"),
            plotlyOutput("plot_deis", height = "360px")
          )
        )
      )
    )
  ),

  # ----------------------------------------------------------------------------
  # MODULO 2: PROYECCIONES Y2 Y MONTE CARLO
  # ----------------------------------------------------------------------------
  nav_panel(
    title = "2. Proyecciones Y2 y Monte Carlo",
    icon  = tags$i(class = "bi bi-graph-up-arrow"),
    div(
      class = "alert-note",
      tags$strong("Modelo Mankiw–Weil adaptado (Y2): "),
      "proyecta hogares mediante la tasa comunal agregada de hogares por habitante (H/P) bajo tres escenarios determinísticos y una simulación exploratoria Monte Carlo de 5.000 réplicas por comuna (no equivale a intervalos calibrados ni a ventas)."
    ),
    uiOutput("kpis_y2"),
    br(),
    layout_columns(
      col_widths = c(6, 6),
      div(
        class = "content-card",
        div(
          class = "content-card-header",
          textOutput("titulo_trayectoria_comuna", inline = TRUE),
          span(class = "badge-institucional", "Horizonte 2026–2031")
        ),
        plotlyOutput("plot_trayectoria_y2", height = "390px")
      ),
      div(
        class = "content-card",
        div(class = "content-card-header", "Formación neta 2026–2031 por escenario (comunas filtradas)"),
        plotlyOutput("plot_barras_escenarios", height = "390px")
      )
    ),
    div(
      class = "content-card",
      div(class = "content-card-header", "Matriz estratégica: Tamaño medio 2024 vs. Crecimiento tendencial 2026–2031 (%)"),
      plotlyOutput("plot_burbujas_mw", height = "390px")
    ),
    div(
      class = "content-card",
      div(
        class = "content-card-header",
        "Tabla maestra de proyecciones 2026–2031, sensibilidad y Monte Carlo",
        downloadButton("dl_proyecciones_csv", "Descargar CSV", class = "btn-sm btn-download")
      ),
      DTOutput("dt_y2_maestra")
    )
  ),

  # ----------------------------------------------------------------------------
  # MODULO 3: REGLA 100, TIPOLOGIAS Y GLM Y3
  # ----------------------------------------------------------------------------
  nav_panel(
    title = "3. Regla 100, Tipologías y GLM Y3",
    icon  = tags$i(class = "bi bi-building-gear"),
    navset_tab(
      nav_panel(
        "Regla de las 100 Viviendas",
        br(),
        div(
          class = "alert-note",
          tags$strong("Regla de las 100 viviendas (método de Hamilton): "),
          "traduce la distribución esperada al 2031 (1P / 2P / 3+P) a unidades enteras. El control deslizante reproduce la prueba de sensibilidad ±20 % sobre los parámetros ilustrativos (9,0 y 4,0) de la Sección 5.4."
        ),
        div(
          class = "content-card",
          layout_columns(
            col_widths = c(5, 7),
            sliderInput(
              "sens_pct_comp",
              "Sensibilidad sobre parámetros de desfragmentación (9,0 y 4,0):",
              min = -20, max = 20, value = 0, step = 5, post = " %"
            ),
            uiOutput("resumen_sens_regla100")
          )
        ),
        layout_columns(
          col_widths = c(6, 6),
          div(
            class = "content-card",
            div(class = "content-card-header", "Mezcla 1P / 2P / 3+P en 9 comunas foco: 2017 vs. 2031"),
            plotlyOutput("plot_comp_9_foco", height = "410px")
          ),
          div(
            class = "content-card",
            div(class = "content-card-header", "Comparativa por comuna seleccionada (Base 2017 vs. 2031 ajustado)"),
            plotlyOutput("plot_regla100_comuna", height = "410px")
          )
        ),
        div(
          class = "content-card",
          div(class = "content-card-header", "Tabla consolidada Regla de las 100 viviendas (sensibilidad en vivo)"),
          DTOutput("dt_regla_100")
        )
      ),
      nav_panel(
        "Matriz Arquitectónica y CASEN UF",
        br(),
        div(
          class = "content-card",
          div(class = "content-card-header", "Matriz arquitectónica referencial por tipo de hogar (42 a 70 m²)"),
          DTOutput("dt_matriz_arq")
        ),
        div(
          class = "content-card",
          div(
            class = "content-card-header",
            "Contexto socioeconómico regional CASEN 2024 y capacidad de financiamiento por quintil",
            span(class = "badge-institucional", "Nivel regional (sin falacia ecológica)")
          ),
          DTOutput("dt_casen_fin")
        )
      ),
      nav_panel(
        "Demanda MINVU (Y3) y LOOCV",
        br(),
        div(
          class = "alert-lime",
          tags$strong("Hallazgo clave en Y3 (n = 26 comunas, 55.140 viviendas): "),
          "tras corregir San Clemente (7109) y Teno (7308), el GLM Binomial Negativo reduce la dispersión de Pearson de 116,3 a 1,25. En validación cruzada LOOCV, el NB reducido (solo tamaño medio) logra el menor error fuera de muestra (RMSE = 653,84 vs. 692,77 del modelo inercial)."
        ),
        layout_columns(
          col_widths = c(5, 7),
          div(
            class = "content-card",
            div(class = "content-card-header", "Viviendas registradas por programa MINVU y región (19 comunas)"),
            plotlyOutput("plot_minvu_prog", height = "340px")
          ),
          div(
            class = "content-card",
            div(
              class = "content-card-header",
              "Comparación de ajuste y validación cruzada LOOCV",
              span(class = "badge-positivo", "Mejor RMSE LOOCV: NB reducido")
            ),
            DTOutput("dt_comp_y3")
          )
        ),
        layout_columns(
          col_widths = c(6, 6),
          div(
            class = "content-card",
            div(class = "content-card-header", "Parámetros estimados: GLM Binomial Negativo completo e IRR"),
            DTOutput("dt_coefs_nb")
          ),
          div(
            class = "content-card",
            div(class = "content-card-header", "Parámetros estimados: GLM Binomial Negativo reducido"),
            DTOutput("dt_coefs_nb_red")
          )
        ),
        layout_columns(
          col_widths = c(6, 6),
          div(
            class = "content-card",
            div(class = "content-card-header", "Diagnóstico: Residuos de devianza vs. valores ajustados"),
            plotlyOutput("plot_glm_residuos", height = "360px")
          ),
          div(
            class = "content-card",
            div(class = "content-card-header", "Diagnóstico: Distancia de Cook (umbral 4/n = 0,1538)"),
            plotlyOutput("plot_glm_cook", height = "360px")
          )
        ),
        div(
          class = "content-card",
          div(class = "content-card-header", "Sensibilidad al excluir comunas influyentes (Maule y Chillán Viejo)"),
          DTOutput("dt_sens_cook")
        )
      )
    )
  ),

  # ----------------------------------------------------------------------------
  # MODULO 4: FICHAS, ESTRATEGIA Y SENALES GERENCIALES
  # ----------------------------------------------------------------------------
  nav_panel(
    title = "4. Fichas, Estrategia y Señales",
    icon  = tags$i(class = "bi bi-compass-fill"),
    navset_tab(
      nav_panel(
        "Ficha Ejecutiva (9 Foco)",
        br(),
        div(
          class = "content-card no-print",
          layout_columns(
            col_widths = c(5, 7),
            selectInput("ficha_comuna", "Seleccionar comuna foco:", choices = comunas_foco, selected = "Talca"),
            div(
              style = "display: flex; align-items: flex-end; justify-content: flex-end; height: 100%; gap: 10px;",
              downloadButton("dl_fichas_csv", "Exportar fichas CSV", class = "btn-download"),
              tags$button(
                type = "button",
                class = "btn btn-outline-success",
                onclick = "window.print();",
                tags$i(class = "bi bi-printer"), " Imprimir ficha"
              )
            )
          )
        ),
        uiOutput("ficha_comuna_ui"),
        div(
          class = "content-card",
          div(class = "content-card-header", "Resumen ejecutivo de las 9 comunas foco"),
          DTOutput("dt_fichas_9")
        )
      ),
      nav_panel(
        "Estrategia por Fases y PRC/Sanitaria",
        br(),
        div(
          class = "alert-note",
          tags$strong("Sin índices subjetivos: "),
          "conforme a la revisión docente, la priorización se estructura por fases operativas (Fase 1 Consolidación, Fase 1 Expansión y Fase 2 Nacional comparativa en Biobío/Magallanes) condicionadas a factibilidad sanitaria y normativa PRC."
        ),
        div(
          class = "content-card",
          div(class = "content-card-header", "Estrategia territorial por fases de desarrollo (Tabla 20)"),
          DTOutput("dt_estrategia_fases")
        ),
        div(
          class = "content-card",
          div(class = "content-card-header", "Matriz de verificación sanitaria y normativa PRC (Tabla 21)"),
          DTOutput("dt_riesgos_norm")
        )
      ),
      nav_panel(
        "Señales Gerenciales y Metodología",
        br(),
        div(
          class = "content-card",
          div(class = "content-card-header", "Cuadro gerencial de resultados, recomendaciones y límites metodológicos (Tabla 22)"),
          DTOutput("dt_senales")
        ),
        div(
          class = "content-card",
          div(class = "content-card-header", "Evaluación comparativa de 10 metodologías (Tabla 8)"),
          DTOutput("dt_metodos")
        ),
        div(
          class = "content-card",
          div(class = "content-card-header", "Ética, alcance de datos y reproducibilidad"),
          tags$ul(
            style = "margin-bottom: 0; line-height: 1.65;",
            tags$li(tags$strong("Fuentes 100 % públicas:"), " Censos 2017 y 2024, Proyecciones INE 2002–2035, MINVU, CASEN 2024 y DEIS, sin datos internos ni comerciales de clientes."),
            tags$li(tags$strong("No equivalencia entre Y:"), " formación de hogares (Y2) y subsidios históricos (Y3) no miden ventas efectivas ni velocidad de absorción comercial (Y5–Y9)."),
            tags$li(tags$strong("Control de falacia ecológica:"), " CASEN 2024 se analiza solo a escala regional y se excluye como regresor comunal en el GLM."),
            tags$li(tags$strong("Reproducibilidad:"), " semilla 123 en Monte Carlo (5.000 réplicas) y recodificación explícita 7108→7109 (San Clemente) y 7306→7308 (Teno).")
          )
        )
      )
    )
  )
)

# ==============================================================================
# LOGICA DE SERVIDOR (SERVER)
# ==============================================================================
server <- function(input, output, session) {

  # Sincronizar comunas segun region seleccionada
  observeEvent(input$filtro_region, {
    comunas_disp <- if (input$filtro_region == "TODAS") {
      comunas_19
    } else {
      sort(unique(proyeccion_mw$comuna[proyeccion_mw$region_corta == input$filtro_region]))
    }
    seleccion <- if (input$filtro_comuna %in% comunas_disp) input$filtro_comuna else comunas_disp[1]
    updateSelectInput(session, "filtro_comuna", choices = comunas_disp, selected = seleccion)
  })

  panel_filtrado <- reactive({
    if (input$filtro_region == "TODAS") panel_eda else panel_eda %>% filter(region_corta == input$filtro_region)
  })

  proy_mw_filtrada <- reactive({
    if (input$filtro_region == "TODAS") proyeccion_mw else proyeccion_mw %>% filter(region_corta == input$filtro_region)
  })

  # ---------------- MODULO 1: KPIs y EDA ----------------
  output$kpis_eda <- renderUI({
    df <- panel_filtrado()
    hog_17 <- sum(df$hogares_2017, na.rm = TRUE)
    hog_24 <- sum(df$hogares_2024, na.rm = TRUE)
    pob_17 <- sum(df$pob_2017, na.rm = TRUE)
    pob_24 <- sum(df$pob_2024, na.rm = TRUE)
    crec_h <- (hog_24 / hog_17 - 1) * 100
    crec_p <- (pob_24 / pob_17 - 1) * 100
    tam_24 <- weighted.mean(df$tamano_medio_2024, df$hogares_2024, na.rm = TRUE)

    layout_columns(
      col_widths = c(3, 3, 3, 3),
      crear_kpi_card(
        "Hogares 2024 (Prioritarias)",
        formatear_entero(hog_24),
        paste0(nrow(df), " comunas en ámbito seleccionado"),
        "bi-houses-fill", "institucional"
      ),
      crear_kpi_card(
        "Crecimiento 2017–2024",
        formatear_porcentaje(crec_h, 2),
        paste0("Población creció ", formatear_porcentaje(crec_p, 2)),
        "bi-graph-up", "brillante"
      ),
      crear_kpi_card(
        "Tamaño Medio 2024",
        paste0(formatear_decimal(tam_24, 2), " p/h"),
        "Promedio ponderado por hogares",
        "bi-people-fill", "secundario"
      ),
      crear_kpi_card(
        "Desacople Demográfico",
        paste0("+", formatear_decimal(crec_h - crec_p, 2), " pp."),
        "Diferencia Δ% hogares vs. Δ% población",
        "bi-arrows-expand", "lima"
      )
    )
  })

  output$plot_top_hogares <- renderPlotly({
    df <- panel_filtrado() %>%
      arrange(desc(hogares_2024)) %>%
      slice_head(n = 15) %>%
      mutate(comuna = factor(comuna, levels = rev(comuna)))

    cols_reg <- c(
      "Maule"     = PALETA$verde_institucional,
      "O'Higgins" = PALETA$verde_secundario,
      "Ñuble"     = PALETA$verde_lima
    )

    p <- plot_ly(
      df,
      y = ~comuna, x = ~hogares_2024 / 1000,
      type = "bar", orientation = "h",
      color = ~region_corta, colors = cols_reg,
      text = ~paste0(round(tamano_medio_2024, 1), " p/h"),
      textposition = "outside",
      hovertemplate = paste(
        "<b>%{y}</b><br>",
        "Hogares 2024: %{x:,.1f} mil<br>",
        "Tamaño medio: %{text}<extra></extra>"
      )
    )
    aplicar_tema_plotly(p, xlab = "Miles de hogares (Censo 2024)", ylab = NULL)
  })

  output$plot_desacople <- renderPlotly({
    df <- panel_filtrado() %>% arrange(crec_hogares_pct)
    df$comuna <- factor(df$comuna, levels = df$comuna)

    p <- plot_ly(df, y = ~comuna) %>%
      add_bars(
        x = ~crec_hogares_pct, name = "Hogares (%)",
        marker = list(color = PALETA$verde_institucional),
        hovertemplate = "<b>%{y}</b><br>Hogares: %{x:.2f} %<extra></extra>"
      ) %>%
      add_bars(
        x = ~crec_pob_pct, name = "Población (%)",
        marker = list(color = PALETA$verde_lima),
        hovertemplate = "<b>%{y}</b><br>Población: %{x:.2f} %<extra></extra>"
      ) %>%
      layout(barmode = "group")
    aplicar_tema_plotly(p, xlab = "Variación intercensal 2017–2024 (%)", ylab = NULL)
  })

  output$dt_resumen_regional <- renderDT({
    df <- resumen_regional %>%
      mutate(
        `Hogares 2017`  = formatear_entero(`Hogares 2017`),
        `Hogares 2024`  = formatear_entero(`Hogares 2024`),
        `Población 2024`= formatear_entero(`Población 2024`),
        `Tam. 2024`     = formatear_decimal(`Tam. 2024`, 2),
        `Crec. (%)`     = formatear_porcentaje(`Crec. (%)`, 2)
      )
    tabla_dt(df, page_len = 5, dom_str = "t")
  })

  output$plot_shift_share <- renderPlotly({
    df <- if (input$filtro_region == "TODAS") shift_share_19 else shift_share_19 %>% filter(region == input$filtro_region)
    df <- df %>% arrange(pct_tam)
    df$comuna <- factor(df$comuna, levels = df$comuna)

    p <- plot_ly(df, y = ~comuna) %>%
      add_bars(
        x = ~pct_tam, name = "Efecto tamaño (%)",
        marker = list(color = PALETA$verde_institucional),
        hovertemplate = "<b>%{y}</b><br>Efecto tamaño: %{x:.1f} %<extra></extra>"
      ) %>%
      add_bars(
        x = ~pct_pob, name = "Efecto población (%)",
        marker = list(color = PALETA$verde_secundario),
        hovertemplate = "<b>%{y}</b><br>Efecto población: %{x:.1f} %<extra></extra>"
      ) %>%
      add_bars(
        x = ~pct_int, name = "Interacción (%)",
        marker = list(color = PALETA$verde_lima),
        hovertemplate = "<b>%{y}</b><br>Interacción: %{x:.1f} %<extra></extra>"
      ) %>%
      layout(barmode = "stack")
    aplicar_tema_plotly(p, xlab = "Participación en ΔH* estimado (%)", ylab = NULL)
  })

  output$dt_shift_share <- renderDT({
    df <- if (input$filtro_region == "TODAS") shift_share_19 else shift_share_19 %>% filter(region == input$filtro_region)
    out <- df %>%
      transmute(
        Región = region,
        Comuna = comuna,
        `ΔH obs.` = formatear_entero(delta_H_obs),
        `ΔH* est.` = formatear_decimal(delta_H_est, 1),
        `Ef. pob.` = formatear_decimal(ef_pob, 1),
        `Ef. tam.` = formatear_decimal(ef_tam, 1),
        `Interacc.` = formatear_decimal(ef_int, 1),
        `Dif. contable` = formatear_decimal(dif_cont, 1),
        `% Pob.` = formatear_porcentaje(pct_pob, 1),
        `% Tam.` = formatear_porcentaje(pct_tam, 1),
        `% Int.` = formatear_porcentaje(pct_int, 1)
      )
    tabla_dt(out, page_len = 19)
  })

  output$plot_parque_17 <- renderPlotly({
    df <- if (input$filtro_region == "TODAS") habitabilidad_19 else habitabilidad_19 %>% filter(region == input$filtro_region)
    df <- df %>% arrange(pct_deptos_17)
    df$comuna <- factor(df$comuna, levels = df$comuna)

    p <- plot_ly(df, y = ~comuna) %>%
      add_bars(
        x = ~pct_casas_17, name = "Casas (%)",
        marker = list(color = PALETA$verde_secundario),
        hovertemplate = "<b>%{y}</b><br>Casas: %{x:.1f} %<extra></extra>"
      ) %>%
      add_bars(
        x = ~pct_deptos_17, name = "Departamentos (%)",
        marker = list(color = PALETA$verde_institucional),
        hovertemplate = "<b>%{y}</b><br>Departamentos: %{x:.1f} %<extra></extra>"
      ) %>%
      layout(barmode = "stack")
    aplicar_tema_plotly(p, xlab = "Participación (%) en viviendas 2017", ylab = NULL)
  })

  output$plot_densidad_espacial <- renderPlotly({
    df <- if (input$filtro_region == "TODAS") superficie_eda else superficie_eda %>% filter(region_corta == input$filtro_region)
    validate(need(nrow(df) > 0, "Sin registros en la muestra de superficies para el filtro seleccionado."))

    p <- plot_ly(
      df,
      x = ~tipo_vivienda, y = ~m2_por_persona,
      type = "box",
      color = ~tipo_vivienda,
      colors = c("Casa" = PALETA$verde_secundario, "Departamento" = PALETA$verde_institucional),
      boxpoints = "outliers",
      hoverinfo = "y"
    ) %>%
      layout(showlegend = FALSE)
    aplicar_tema_plotly(p, xlab = "Tipología constructiva", ylab = "m² por persona")
  })

  output$plot_comp_familiar_17 <- renderPlotly({
    df <- comp_familiar_17 %>% arrange(Participacion_pct)
    df$tipo_hogar_label <- factor(df$tipo_hogar_label, levels = df$tipo_hogar_label)

    p <- plot_ly(
      df,
      y = ~tipo_hogar_label, x = ~Participacion_pct,
      type = "bar", orientation = "h",
      marker = list(color = PALETA$verde_institucional),
      text = ~paste0(round(Participacion_pct, 1), "% (", formatear_entero(Cantidad), ")"),
      textposition = "outside",
      hovertemplate = "<b>%{y}</b><br>Participación: %{x:.1f} %<extra></extra>"
    ) %>%
      layout(xaxis = list(range = c(0, 48)))
    aplicar_tema_plotly(p, xlab = "Participación (%) — Censo 2017", ylab = NULL)
  })

  output$dt_sup_tramo <- renderDT({
    df <- sup_tramo %>%
      transmute(
        Tipología = tipo_vivienda,
        `Tramo de superficie` = tramo_superficie,
        Viviendas = Viv,
        `Sup. media (m²)` = formatear_decimal(Sup_media_m2, 1),
        Integrantes = formatear_decimal(Integrantes, 2),
        `m² / persona` = formatear_decimal(m2_persona, 1)
      )
    tabla_dt(df, page_len = 8, dom_str = "t")
  })

  output$dt_habitabilidad <- renderDT({
    df <- if (input$filtro_region == "TODAS") habitabilidad_19 else habitabilidad_19 %>% filter(region == input$filtro_region)
    out <- df %>%
      transmute(
        Región = region,
        Comuna = comuna,
        `Deptos 17 (%)` = formatear_decimal(pct_deptos_17, 2),
        `Alleg. 17 (%)` = formatear_decimal(pct_multihogar_2017, 2),
        `Multihog. 24` = formatear_entero(viv_multihogar),
        `Alleg. 24 (%)` = formatear_decimal(pct_allegamiento_externo, 2),
        `Hac. medio` = formatear_entero(hac_medio),
        `Hac. crítico` = formatear_entero(hac_critico),
        `Hac. total (%)` = formatear_decimal(pct_hacinamiento, 2)
      )
    tabla_dt(out, page_len = 10)
  })

  output$plot_cohortes <- renderPlotly({
    df <- cohortes_19 %>%
      mutate(across(c(Pob_2017, Pob_2024, Pob_2031), ~ .x / sum(.x) * 100)) %>%
      pivot_longer(cols = c(Pob_2017, Pob_2024, Pob_2031), names_to = "anio", values_to = "pct") %>%
      mutate(anio = recode(anio, Pob_2017 = "2017", Pob_2024 = "2024", Pob_2031 = "2031"))

    p <- plot_ly(
      df,
      x = ~grupo_edad, y = ~pct, color = ~anio, type = "bar",
      colors = c("2017" = PALETA$verde_secundario, "2024" = PALETA$verde_lima, "2031" = PALETA$verde_institucional),
      hovertemplate = "Tramo %{x} (%{fullData.name}): %{y:.1f} %<extra></extra>"
    ) %>%
      layout(barmode = "group")
    aplicar_tema_plotly(p, xlab = "Tramo etario", ylab = "Participación (%)")
  })

  output$plot_deis <- renderPlotly({
    df <- defunciones_deis %>%
      mutate(reg_corta = ifelse(grepl("O'Higgins", region), "O'Higgins", region))

    p <- plot_ly(
      df,
      x = ~anio, y = ~tasa_bruta_mortalidad, color = ~reg_corta,
      type = "scatter", mode = "lines+markers",
      colors = c("Maule" = PALETA$verde_institucional, "Ñuble" = PALETA$verde_lima, "O'Higgins" = PALETA$verde_secundario),
      marker = list(size = 7),
      hovertemplate = "<b>%{fullData.name}</b> (%{x})<br>Tasa: %{y:.2f} ‰<extra></extra>"
    )
    aplicar_tema_plotly(p, xlab = "Año", ylab = "Tasa bruta de mortalidad (‰)")
  })

  # ---------------- MODULO 2: PROYECCIONES Y2 Y MONTE CARLO ----------------
  output$kpis_y2 <- renderUI({
    fila <- proyeccion_mw %>% filter(comuna == input$filtro_comuna)
    mc31 <- incertidumbre_y2 %>% filter(comuna == input$filtro_comuna, anio == 2031)
    validate(need(nrow(fila) == 1, "Seleccione una comuna válida."))

    hog26 <- switch(
      input$filtro_escenario,
      "Estable"    = fila$hogares_2026_estable,
      "Ampliado"   = fila$hogares_2026_ampliado,
      fila$hogares_2026_base
    )
    hog31 <- switch(
      input$filtro_escenario,
      "Estable"    = fila$hogares_2031_estable,
      "Ampliado"   = fila$hogares_2031_ampliado,
      fila$hogares_2031_base
    )
    neta <- switch(
      input$filtro_escenario,
      "Estable"    = fila$demanda_estable,
      "Ampliado"   = fila$demanda_ampliada,
      fila$demanda_base_y2
    )

    layout_columns(
      col_widths = c(3, 3, 3, 3),
      crear_kpi_card(
        paste0("Stock 2026 (", input$filtro_comuna, ")"),
        formatear_entero(hog26),
        paste("Escenario:", input$filtro_escenario),
        "bi-house-door", "secundario"
      ),
      crear_kpi_card(
        "Stock Proyectado 2031",
        formatear_entero(hog31),
        paste0("Tasa H/P 2024: ", formatear_decimal(fila$jefatura_2024, 3)),
        "bi-houses", "institucional"
      ),
      crear_kpi_card(
        "Formación Neta 2026–2031",
        paste0(ifelse(neta >= 0, "+", ""), formatear_entero(neta)),
        paste0("Rango escenarios: [", formatear_entero(fila$demanda_min_escenarios), "; ", formatear_entero(fila$demanda_max_escenarios), "]"),
        "bi-plus-circle-fill", "brillante"
      ),
      crear_kpi_card(
        "Monte Carlo 2031 (P2,5–P97,5)",
        paste0("[", formatear_entero(mc31$Limite_inferior), "; ", formatear_entero(mc31$Limite_superior), "]"),
        paste0("EE Monte Carlo: ", formatear_decimal(mc31$EE_MC, 1), " hogares"),
        "bi-shuffle", "lima"
      )
    )
  })

  output$titulo_trayectoria_comuna <- renderText({
    paste0("Trayectoria de hogares 2026–2031: ", input$filtro_comuna)
  })

  output$plot_trayectoria_y2 <- renderPlotly({
    df_an <- proyecciones_anuales %>% filter(comuna == input$filtro_comuna) %>% arrange(anio)
    df_mc <- incertidumbre_y2 %>% filter(comuna == input$filtro_comuna) %>% arrange(anio)

    p <- plot_ly()
    if (isTRUE(input$mostrar_mc)) {
      p <- p %>%
        add_ribbons(
          data = df_mc, x = ~anio,
          ymin = ~Limite_inferior, ymax = ~Limite_superior,
          name = "Banda MC (P2,5–P97,5)",
          fillcolor = "rgba(85, 157, 136, 0.22)",
          line = list(color = "transparent"),
          hoverinfo = "skip"
        )
    }

    p <- p %>%
      add_lines(
        data = df_an, x = ~anio, y = ~hogares_estable,
        name = "Estable (Conservador)",
        line = list(color = PALETA$verde_secundario, width = 2.5, dash = "dot"),
        hovertemplate = "Estable (%{x}): %{y:,.0f} hog.<extra></extra>"
      ) %>%
      add_lines(
        data = df_an, x = ~anio, y = ~hogares_tendencial,
        name = "Tendencial (Base)",
        line = list(color = PALETA$verde_institucional, width = 3.5),
        hovertemplate = "Tendencial (%{x}): %{y:,.0f} hog.<extra></extra>"
      ) %>%
      add_lines(
        data = df_an, x = ~anio, y = ~hogares_ampliado,
        name = "Ampliado (Expansivo)",
        line = list(color = PALETA$verde_lima, width = 2.5, dash = "dash"),
        hovertemplate = "Ampliado (%{x}): %{y:,.0f} hog.<extra></extra>"
      ) %>%
      add_markers(
        data = df_an, x = ~anio, y = ~hogares_tendencial,
        showlegend = FALSE, marker = list(color = PALETA$verde_institucional, size = 7),
        hoverinfo = "skip"
      )

    aplicar_tema_plotly(p, xlab = "Año", ylab = "Hogares proyectados")
  })

  output$plot_barras_escenarios <- renderPlotly({
    df <- proy_mw_filtrada() %>%
      arrange(demanda_base_y2) %>%
      mutate(comuna = factor(comuna, levels = comuna))

    p <- plot_ly(df, y = ~comuna) %>%
      add_bars(
        x = ~demanda_estable, name = "Estable",
        marker = list(color = PALETA$verde_secundario)
      ) %>%
      add_bars(
        x = ~demanda_base_y2, name = "Tendencial",
        marker = list(color = PALETA$verde_institucional)
      ) %>%
      add_bars(
        x = ~demanda_ampliada, name = "Ampliado",
        marker = list(color = PALETA$verde_lima)
      ) %>%
      layout(barmode = "group")
    aplicar_tema_plotly(p, xlab = "Formación neta de hogares 2026–2031", ylab = NULL)
  })

  output$plot_burbujas_mw <- renderPlotly({
    df <- proy_mw_filtrada()
    cols_reg <- c(
      "Maule"     = PALETA$verde_institucional,
      "O'Higgins" = PALETA$verde_secundario,
      "Ñuble"     = PALETA$verde_lima
    )

    p <- plot_ly(
      df,
      x = ~tamano_medio_2024, y = ~crec_neto_26_31_pct,
      size = ~hogares_2026_base, color = ~region_corta, colors = cols_reg,
      type = "scatter", mode = "markers+text",
      text = ~comuna, textposition = "top center",
      textfont = list(size = 10, color = PALETA$gris_grafito),
      marker = list(opacity = 0.82, sizemode = "area", line = list(width = 1, color = PALETA$blanco)),
      hovertemplate = paste(
        "<b>%{text}</b><br>",
        "Tamaño medio 2024: %{x:.2f} p/h<br>",
        "Crec. tendencial 26–31: %{y:.2f} %<br>",
        "Hogares 2026: %{marker.size:,.0f}<extra></extra>"
      )
    )
    aplicar_tema_plotly(p, xlab = "Tamaño medio del hogar 2024 (p/h)", ylab = "Crecimiento tendencial 2026–2031 (%)")
  })

  tabla_y2_compuesta <- reactive({
    sens_31 <- proyecciones_anuales %>%
      filter(anio == 2031) %>%
      select(comuna, amplitud_relativa_pct)
    mc_31 <- incertidumbre_y2 %>%
      filter(anio == 2031) %>%
      select(comuna, EE_MC, Limite_inferior, Limite_superior)

    proy_mw_filtrada() %>%
      left_join(sens_31, by = "comuna") %>%
      left_join(mc_31, by = "comuna") %>%
      arrange(desc(demanda_base_y2)) %>%
      transmute(
        Región = region_corta,
        Comuna = comuna,
        j_2017 = round(jefatura_2017, 3),
        j_2024 = round(jefatura_2024, 3),
        `Hog. 2026` = round(hogares_2026_base),
        `Hog. 2031` = round(hogares_2031_base),
        Estable = round(demanda_estable),
        Tendencial = round(demanda_base_y2),
        Ampliado = round(demanda_ampliada),
        `Diferencia (%)` = round(amplitud_relativa_pct, 1),
        `Rango MC 2031` = paste0("[", formatear_entero(Limite_inferior), "; ", formatear_entero(Limite_superior), "]"),
        `Error MC` = round(EE_MC, 1)
      )
  })

  output$dt_y2_maestra <- renderDT({
    df <- tabla_y2_compuesta() %>%
      mutate(
        j_2017 = formatear_decimal(j_2017, 3),
        j_2024 = formatear_decimal(j_2024, 3),
        `Hog. 2026` = formatear_entero(`Hog. 2026`),
        `Hog. 2031` = formatear_entero(`Hog. 2031`),
        Estable = formatear_entero(Estable),
        Tendencial = formatear_entero(Tendencial),
        Ampliado = formatear_entero(Ampliado),
        `Diferencia (%)` = formatear_porcentaje(`Diferencia (%)`, 1),
        `Error MC` = formatear_decimal(`Error MC`, 1)
      )
    tabla_dt(df, page_len = 19)
  })

  output$dl_proyecciones_csv <- downloadHandler(
    filename = function() paste0("proyecciones_y2_independencia_", Sys.Date(), ".csv"),
    content  = function(file) write.csv(tabla_y2_compuesta(), file, row.names = FALSE, fileEncoding = "UTF-8")
  )

  # ---------------- MODULO 3: REGLA 100, TIPOLOGIAS Y GLM Y3 ----------------
  regla_100_dinamica <- reactive({
    factor_sens <- 1 + (input$sens_pct_comp / 100)

    comp_tamano_2031 %>%
      mutate(
        p_1p_adj   = pmin(95, pmax(1, p_1p_est + (p_1p_tend - p_1p_est) * factor_sens)),
        p_2p_adj   = pmin(95, pmax(1, p_2p_est + (p_2p_tend - p_2p_est) * factor_sens)),
        p_3mas_adj = pmax(1, 100 - p_1p_adj - p_2p_adj),
        unid_17 = purrr::pmap(list(p_1p_est, p_2p_est, p_3mas_est), ~ redondear_100(c(..1, ..2, ..3))),
        u1_17 = purrr::map_dbl(unid_17, ~ .x[1]),
        u2_17 = purrr::map_dbl(unid_17, ~ .x[2]),
        u3_17 = purrr::map_dbl(unid_17, ~ .x[3]),
        unid_31 = purrr::pmap(list(p_1p_adj, p_2p_adj, p_3mas_adj), ~ redondear_100(c(..1, ..2, ..3))),
        u1_31 = purrr::map_dbl(unid_31, ~ .x[1]),
        u2_31 = purrr::map_dbl(unid_31, ~ .x[2]),
        u3_31 = purrr::map_dbl(unid_31, ~ .x[3]),
        hogares_2031_int = round(hogares_2031_base),
        hog_1p = round(hogares_2031_int * p_1p_adj / 100),
        hog_2p = round(hogares_2031_int * p_2p_adj / 100),
        hog_3mas = hogares_2031_int - hog_1p - hog_2p
      )
  })

  output$resumen_sens_regla100 <- renderUI({
    df <- regla_100_dinamica() %>% filter(comuna == input$filtro_comuna)
    validate(need(nrow(df) == 1, ""))
    div(
      class = "alert-lime",
      style = "margin-bottom: 0;",
      tags$strong(paste0("Resultado en ", input$filtro_comuna, " (ajuste ", sprintf("%+d%%", input$sens_pct_comp), "): ")),
      paste0(
        "Base 2017 = ", df$u1_17, "/", df$u2_17, "/", df$u3_17,
        "  →  2031 = ", df$u1_31, "/", df$u2_31, "/", df$u3_31,
        " (cada 100 viviendas; compactas 1P+2P = ", df$u1_31 + df$u2_31, " unidades)."
      )
    )
  })

  output$plot_comp_9_foco <- renderPlotly({
    df <- regla_100_dinamica() %>%
      filter(comuna %in% comunas_foco) %>%
      arrange(match(comuna, comunas_foco)) %>%
      select(comuna, `1P` = p_1p_adj, `2P` = p_2p_adj, `3+P` = p_3mas_adj)
    df$comuna <- factor(df$comuna, levels = rev(df$comuna))

    p <- plot_ly(df, y = ~comuna) %>%
      add_bars(x = ~`1P`, name = "1 Persona", marker = list(color = PALETA$verde_lima)) %>%
      add_bars(x = ~`2P`, name = "2 Personas", marker = list(color = PALETA$verde_secundario)) %>%
      add_bars(x = ~`3+P`, name = "3+ Personas", marker = list(color = PALETA$verde_institucional)) %>%
      layout(barmode = "stack")
    aplicar_tema_plotly(p, xlab = "Participación proyectada al 2031 (%)", ylab = NULL)
  })

  output$plot_regla100_comuna <- renderPlotly({
    df <- regla_100_dinamica() %>% filter(comuna == input$filtro_comuna)
    validate(need(nrow(df) == 1, "Seleccione una comuna válida."))

    df_plot <- tibble::tibble(
      Tamano = factor(c("1 Persona", "2 Personas", "3+ Personas"), levels = c("1 Persona", "2 Personas", "3+ Personas")),
      `Censo 2017` = c(df$u1_17, df$u2_17, df$u3_17),
      `Proyección 2031` = c(df$u1_31, df$u2_31, df$u3_31)
    )

    p <- plot_ly(df_plot, x = ~Tamano) %>%
      add_bars(y = ~`Censo 2017`, name = "Censo 2017", marker = list(color = PALETA$verde_secundario)) %>%
      add_bars(y = ~`Proyección 2031`, name = "Proyección 2031", marker = list(color = PALETA$verde_institucional)) %>%
      layout(barmode = "group")
    aplicar_tema_plotly(p, xlab = "Tamaño de hogar", ylab = "Viviendas por cada 100 unidades")
  })

  output$dt_regla_100 <- renderDT({
    df <- regla_100_dinamica() %>%
      arrange(desc(comuna %in% comunas_foco), desc(demanda_neta_y2)) %>%
      transmute(
        Comuna = paste0(comuna, " (", region, ")"),
        Foco = ifelse(comuna %in% comunas_foco, "Sí (Foco)", "Panel 19"),
        `Hogares 2031` = formatear_entero(hogares_2031_int),
        `Formación neta 26–31` = formatear_entero(demanda_neta_y2),
        `Distribución 2017` = paste0(u1_17, "/", u2_17, "/", u3_17),
        `Distribución 2031` = paste0(u1_31, "/", u2_31, "/", u3_31),
        `Variación` = paste0(sprintf("%+d", u1_31 - u1_17), "/", sprintf("%+d", u2_31 - u2_17), "/", sprintf("%+d", u3_31 - u3_17)),
        `Hogares 1P / 2P / 3+ (2031)` = paste0(formatear_entero(hog_1p), " / ", formatear_entero(hog_2p), " / ", formatear_entero(hog_3mas))
      )
    tabla_dt(df, page_len = 10)
  })

  output$dt_matriz_arq <- renderDT(tabla_dt(matriz_100_arq, page_len = 5, dom_str = "t"))
  output$dt_casen_fin  <- renderDT(tabla_dt(tabla_casen_fin, page_len = 6, dom_str = "t"))

  output$plot_minvu_prog <- renderPlotly({
    df <- programas_minvu_19 %>%
      mutate(prog_corto = case_when(
        grepl("DS01", programa) ~ "DS01 Sect. Medios",
        grepl("DS19", programa) ~ "DS19 Integ. Social",
        grepl("DS49", programa) ~ "DS49 Fondo Solid.",
        TRUE ~ programa
      ))

    p <- plot_ly(
      df,
      x = ~region, y = ~viviendas, color = ~prog_corto, type = "bar",
      colors = c(
        "DS01 Sect. Medios"  = PALETA$verde_lima,
        "DS19 Integ. Social" = PALETA$verde_institucional,
        "DS49 Fondo Solid."  = PALETA$verde_secundario
      ),
      hovertemplate = "<b>%{x}</b> — %{fullData.name}<br>Viviendas: %{y:,.0f}<extra></extra>"
    ) %>%
      layout(barmode = "group")
    aplicar_tema_plotly(p, xlab = NULL, ylab = "Viviendas registradas MINVU")
  })

  output$dt_comp_y3 <- renderDT({
    df <- tabla_comp_y3 %>%
      transmute(
        Modelo = Modelo,
        `Disp. Pearson` = formatear_decimal(Disp_Pearson, 2),
        AIC = formatear_decimal(AIC, 2),
        BIC = formatear_decimal(BIC, 2),
        `RMSE (LOOCV)` = formatear_decimal(RMSE_LOOCV, 2),
        `MAE (LOOCV)` = formatear_decimal(MAE_LOOCV, 2),
        `MAE tasa (x1.000 hog.)` = formatear_decimal(MAE_tasa, 2)
      )
    tabla_dt(df, page_len = 5, dom_str = "t")
  })

  output$dt_coefs_nb <- renderDT({
    df <- tabla_coefs_nb %>%
      transmute(
        Parámetro = Parametro,
        Estimación = formatear_decimal(Estimacion, 4),
        EE = formatear_decimal(EE, 4),
        z = formatear_decimal(z, 4),
        `Valor p` = ifelse(Valor_p < 0.0001, "< 0,0001", formatear_decimal(Valor_p, 4)),
        `IC 95%` = paste0("[", formatear_decimal(IC_inf, 4), "; ", formatear_decimal(IC_sup, 4), "]"),
        IRR = formatear_decimal(IRR, 4)
      )
    tabla_dt(df, page_len = 5, dom_str = "t")
  })

  output$dt_coefs_nb_red <- renderDT({
    df <- tabla_coefs_nb_red %>%
      transmute(
        Parámetro = Parametro,
        Estimación = formatear_decimal(Estimacion, 4),
        EE = formatear_decimal(EE, 4),
        z = formatear_decimal(z, 4),
        `Valor p` = ifelse(Valor_p < 0.0001, "< 0,0001", formatear_decimal(Valor_p, 4)),
        `IC 95%` = paste0("[", formatear_decimal(IC_inf, 4), "; ", formatear_decimal(IC_sup, 4), "]"),
        IRR = formatear_decimal(IRR, 4)
      )
    tabla_dt(df, page_len = 5, dom_str = "t")
  })

  output$plot_glm_residuos <- renderPlotly({
    df <- diag_glm_df %>%
      mutate(Tipo = ifelse(influyente, "Influyente (Cook > 4/n)", "Regular"))

    p <- plot_ly(
      df,
      x = ~fitted_k, y = ~dev_res, color = ~Tipo,
      colors = c("Regular" = PALETA$verde_institucional, "Influyente (Cook > 4/n)" = PALETA$verde_lima),
      type = "scatter", mode = "markers+text",
      text = ~ifelse(abs(dev_res) > 1.2 | influyente, comuna, ""),
      textposition = "top center",
      textfont = list(size = 10, color = PALETA$gris_grafito),
      marker = list(size = 9, line = list(width = 1, color = PALETA$gris_grafito)),
      customdata = ~comuna,
      hovertemplate = "<b>%{customdata}</b><br>Ajustado: %{x:.2f} mil<br>Residuo devianza: %{y:.2f}<extra></extra>"
    ) %>%
      layout(
        shapes = list(
          list(type = "line", x0 = 0, x1 = max(df$fitted_k) * 1.05, y0 = 0, y1 = 0,
               line = list(color = PALETA$gris_grafito, width = 1)),
          list(type = "line", x0 = 0, x1 = max(df$fitted_k) * 1.05, y0 = 2, y1 = 2,
               line = list(color = PALETA$verde_secundario, width = 1, dash = "dash")),
          list(type = "line", x0 = 0, x1 = max(df$fitted_k) * 1.05, y0 = -2, y1 = -2,
               line = list(color = PALETA$verde_secundario, width = 1, dash = "dash"))
        )
      )
    aplicar_tema_plotly(p, xlab = "Viviendas ajustadas (miles)", ylab = "Residuo de devianza")
  })

  output$plot_glm_cook <- renderPlotly({
    df <- diag_glm_df %>%
      arrange(cook) %>%
      mutate(
        comuna = factor(comuna, levels = comuna),
        Tipo = ifelse(influyente, "Sobre umbral 4/n", "Bajo umbral")
      )

    p <- plot_ly(
      df,
      y = ~comuna, x = ~cook, color = ~Tipo,
      colors = c("Bajo umbral" = PALETA$verde_secundario, "Sobre umbral 4/n" = PALETA$verde_lima),
      type = "bar", orientation = "h",
      hovertemplate = "<b>%{y}</b><br>Distancia de Cook: %{x:.4f}<extra></extra>"
    ) %>%
      layout(
        shapes = list(
          list(type = "line", x0 = 4 / 26, x1 = 4 / 26, y0 = -0.5, y1 = nrow(df) - 0.5,
               line = list(color = PALETA$verde_institucional, width = 2, dash = "dash"))
        )
      )
    aplicar_tema_plotly(p, xlab = "Distancia de Cook", ylab = NULL)
  })

  output$dt_sens_cook <- renderDT({
    df <- sensibilidad_cook %>%
      mutate(`Valor p` = ifelse(Valor_p < 0.0001, "< 0,0001", formatear_decimal(Valor_p, 4)))
    tabla_dt(df, page_len = 12, dom_str = "t")
  })

  # ---------------- MODULO 4: FICHAS, ESTRATEGIA Y SENALES ----------------
  output$ficha_comuna_ui <- renderUI({
    f <- fichas_directivas %>% filter(comuna == input$ficha_comuna)
    validate(need(nrow(f) == 1, "Seleccione una comuna foco."))

    div(
      class = "content-card",
      div(
        class = "ficha-header",
        div(
          style = "display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 10px;",
          div(
            tags$h4(style = "margin: 0; font-weight: 800;", paste0(f$comuna, " — Región de ", f$region)),
            tags$div(style = "font-size: 0.85rem; opacity: 0.95;", paste0("Estrategia: ", f$fase))
          ),
          span(
            style = "background-color: #FFFFFF; color: #167D5E; font-weight: 800; padding: 5px 12px; border-radius: 999px; font-size: 0.85rem;",
            paste0("Mezcla 2031: ", f$regla_100_31)
          )
        )
      ),
      layout_columns(
        col_widths = c(3, 3, 3, 3),
        div(
          class = "ficha-box",
          tags$div(style = "font-size: 0.74rem; font-weight: 700; color: #559D88;", "FORMACIÓN NETA 2026–2031"),
          tags$div(style = "font-size: 1.35rem; font-weight: 800;", paste0("+", formatear_entero(f$demanda_neta_y2))),
          tags$div(style = "font-size: 0.78rem;", paste("Rango:", f$rango_escenarios))
        ),
        div(
          class = "ficha-box",
          tags$div(style = "font-size: 0.74rem; font-weight: 700; color: #559D88;", "REGLA DE LAS 100 VIVIENDAS"),
          tags$div(style = "font-size: 1.35rem; font-weight: 800;", f$regla_100_31),
          tags$div(style = "font-size: 0.78rem;", paste0("Base 2017: ", f$regla_100_17, " (", f$variacion_100, ")"))
        ),
        div(
          class = "ficha-box",
          tags$div(style = "font-size: 0.74rem; font-weight: 700; color: #559D88;", "SEGMENTOS POR EVALUAR"),
          tags$div(style = "font-size: 1.05rem; font-weight: 800; margin-top: 4px;", f$segmento_prioritario)
        ),
        div(
          class = "ficha-box",
          tags$div(style = "font-size: 0.74rem; font-weight: 700; color: #559D88;", "ORIENTACIÓN EJECUTIVA"),
          tags$div(style = "font-size: 0.92rem; font-weight: 700; margin-top: 4px;", f$veredicto)
        )
      )
    )
  })

  output$dt_fichas_9 <- renderDT({
    df <- fichas_directivas %>%
      transmute(
        Comuna = paste0(comuna, " (", region, ")"),
        Fase = fase,
        `Formación neta y rango` = paste0(formatear_entero(demanda_neta_y2), " ", rango_escenarios),
        `Distribución 2031 (1P/2P/3+)` = regla_100_31,
        `Segmentos por evaluar` = segmento_prioritario,
        `Orientación ejecutiva` = veredicto
      )
    tabla_dt(df, page_len = 9, dom_str = "t")
  })

  output$dl_fichas_csv <- downloadHandler(
    filename = function() paste0("fichas_ejecutivas_9_foco_", Sys.Date(), ".csv"),
    content = function(file) {
      out <- fichas_directivas %>%
        select(comuna, region, fase, hogares_2031_entero, demanda_neta_y2,
               rango_escenarios, regla_100_17, regla_100_31, variacion_100,
               segmento_prioritario, veredicto)
      write.csv(out, file, row.names = FALSE, fileEncoding = "UTF-8")
    }
  )

  output$dt_estrategia_fases <- renderDT(tabla_dt(tabla_expansion, page_len = 10, dom_str = "t"))
  output$dt_riesgos_norm     <- renderDT(tabla_dt(tabla_riesgos_norm, page_len = 6, dom_str = "t"))
  output$dt_senales          <- renderDT(tabla_dt(tabla_senales, page_len = 6, dom_str = "t"))
  output$dt_metodos          <- renderDT(tabla_dt(tabla_metodos, page_len = 10, dom_str = "t"))
}

shinyApp(ui = ui, server = server)

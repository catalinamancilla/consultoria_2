# ==============================================================================
# Script de generacion de datos para dashboard_independencia_v2
# Alineado 100% con informe_final____.Rmd (Constructora Independencia)
# Ejecutar desde la raiz del proyecto: Rscript dashboard_independencia_v2/generar_datos.R
# ==============================================================================

libs_cand <- c(
  "C:/Users/Catalina Mancilla/AppData/Local/R/win-library/4.4",
  "C:/Users/HP/AppData/Local/R/win-library/4.3"
)
for (p in libs_cand) {
  if (dir.exists(p)) .libPaths(c(p, .libPaths()))
}

suppressPackageStartupMessages({
  library(MASS)
  library(tidyverse)
  library(readxl)
})

select <- dplyr::select
filter <- dplyr::filter

out_dir <- "dashboard_independencia_v2/data"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

convertir_numerico <- function(x) suppressWarnings(as.numeric(as.character(x)))
validar_codigo <- function(x) !is.na(x) & is.finite(x) & x > 0
sumar_seguro <- function(x) if (all(is.na(x))) NA_real_ else sum(x, na.rm = TRUE)

fmt_num <- function(x, dec = 0) {
  format(round(x, dec), big.mark = ".", decimal.mark = ",", scientific = FALSE, trim = TRUE)
}

comunas_estudio <- c(
  "Rancagua", "Machalí", "Graneros", "Rengo", "San Fernando", "Pichilemu",
  "Talca", "Maule", "Curicó", "Linares", "Constitución", "San Clemente",
  "Parral", "San Javier",
  "Chillán", "Chillán Viejo", "San Carlos", "Coihueco", "Bulnes"
)

comunas_foco <- c(
  "Talca", "Curicó", "Linares", "Constitución",
  "Maule", "Rancagua", "Machalí", "Chillán", "San Carlos"
)

# 1. Censo 2024 (V1 y V3) ------------------------------------------------------
v1_raw <- readxl::read_excel("V1_Viviendas-y-hogares-censados.xlsx", sheet = "6", skip = 3)
names(v1_raw)[1:8] <- c("cod_reg", "region", "cod_prov", "provincia", "cod_com", "comuna", "hogares_2024", "tamano_medio_2024")
censo2024_hogares <- v1_raw %>%
  mutate(
    cod_reg = convertir_numerico(cod_reg),
    cod_com = convertir_numerico(cod_com),
    hogares_2024 = convertir_numerico(hogares_2024),
    tamano_medio_2024 = convertir_numerico(tamano_medio_2024)
  ) %>%
  filter(validar_codigo(cod_com), !is.na(hogares_2024))

v3_raw_dorm <- readxl::read_excel("V3_N-de-dormitorios-hacinamiento-y-viv-con-mas-de-un-hogar.xlsx", sheet = "2", skip = 3)
names(v3_raw_dorm)[1:13] <- c(
  "cod_reg", "region", "cod_prov", "provincia", "cod_com", "comuna",
  "total_viv_dorm", "dorm_0", "dorm_1", "dorm_2", "dorm_3", "dorm_4", "dorm_5mas"
)
censo2024_dorm <- v3_raw_dorm %>%
  mutate(
    cod_reg = convertir_numerico(cod_reg),
    cod_com = convertir_numerico(cod_com),
    across(c(total_viv_dorm, dorm_0, dorm_1, dorm_2, dorm_3, dorm_4, dorm_5mas), convertir_numerico)
  ) %>%
  filter(validar_codigo(cod_com), !is.na(total_viv_dorm))

v3_raw_hac <- readxl::read_excel("V3_N-de-dormitorios-hacinamiento-y-viv-con-mas-de-un-hogar.xlsx", sheet = "4", skip = 3)
names(v3_raw_hac)[1:10] <- c(
  "cod_reg", "region", "cod_prov", "provincia", "cod_com", "comuna",
  "total_viv_hac", "sin_hacinamiento", "hacinamiento_medio", "hacinamiento_critico"
)
censo2024_hac <- v3_raw_hac %>%
  mutate(
    cod_reg = convertir_numerico(cod_reg),
    cod_com = convertir_numerico(cod_com),
    across(c(total_viv_hac, sin_hacinamiento, hacinamiento_medio, hacinamiento_critico), convertir_numerico)
  ) %>%
  filter(validar_codigo(cod_com), !is.na(total_viv_hac)) %>%
  mutate(
    tot_viviendas_hac = total_viv_hac,
    hac_medio = hacinamiento_medio,
    hac_critico = hacinamiento_critico,
    pct_hacinamiento = if_else(
      tot_viviendas_hac > 0 & !is.na(hac_medio) & !is.na(hac_critico),
      (hac_medio + hac_critico) / tot_viviendas_hac * 100, NA_real_
    )
  )

v3_raw_alleg <- readxl::read_excel("V3_N-de-dormitorios-hacinamiento-y-viv-con-mas-de-un-hogar.xlsx", sheet = "6", skip = 3)
names(v3_raw_alleg)[1:11] <- c(
  "cod_reg", "region", "cod_prov", "provincia", "cod_com", "comuna",
  "total_viv_alleg", "viv_1_hogar", "viv_2_hogares", "viv_3_hogares", "viv_4mas_hogares"
)
censo2024_allegamiento <- v3_raw_alleg %>%
  mutate(
    cod_reg = convertir_numerico(cod_reg),
    cod_com = convertir_numerico(cod_com),
    across(c(total_viv_alleg, viv_1_hogar, viv_2_hogares, viv_3_hogares, viv_4mas_hogares), convertir_numerico)
  ) %>%
  filter(validar_codigo(cod_com), !is.na(total_viv_alleg)) %>%
  mutate(
    tot_viv_alleg = total_viv_alleg,
    viv_multihogar = viv_2_hogares + viv_3_hogares + viv_4mas_hogares,
    pct_allegamiento_externo = if_else(
      tot_viv_alleg > 0 & !is.na(viv_multihogar),
      viv_multihogar / tot_viv_alleg * 100, NA_real_
    )
  )

# 2. Censo 2017 ----------------------------------------------------------------
censo2017_hogares <- readr::read_delim("censo2017_hogares_comunal.csv", delim = ";", show_col_types = FALSE) %>%
  mutate(cod_reg = convertir_numerico(cod_reg), cod_com = convertir_numerico(cod_com), hogares_2017 = convertir_numerico(hogares_2017)) %>%
  filter(validar_codigo(cod_com))

censo2017_viviendas <- readr::read_delim("censo2017_viviendas_comunal.csv", delim = ";", show_col_types = FALSE) %>%
  mutate(
    cod_reg = convertir_numerico(cod_reg), cod_com = convertir_numerico(cod_com),
    casas_2017 = convertir_numerico(casas_2017), deptos_2017 = convertir_numerico(deptos_2017),
    pct_multihogar_2017 = convertir_numerico(gsub(",", ".", as.character(pct_multihogar_2017))),
    tamano_medio_censo_2017 = convertir_numerico(gsub(",", ".", as.character(tamano_medio_censo_2017)))
  ) %>%
  filter(validar_codigo(cod_com))

hogares2017_micro <- readr::read_delim("censo2017_hogares_regiones.csv", delim = ";", show_col_types = FALSE) %>%
  filter(TIPO_OPERATIVO == 1) %>%
  mutate(cod_reg = convertir_numerico(REGION), cod_com = convertir_numerico(COMUNA), tipo_hogar_cod = convertir_numerico(TIPO_HOGAR)) %>%
  filter(validar_codigo(cod_com))

# 3. Proyecciones INE ----------------------------------------------------------
proyecciones_raw <- read.csv("estimaciones-y-proyecciones-2002-2035-comunas.csv", fileEncoding = "latin1", stringsAsFactors = FALSE)
names(proyecciones_raw) <- make.names(names(proyecciones_raw))
proyecciones_raw <- proyecciones_raw %>%
  mutate(
    cod_com = convertir_numerico(Comuna),
    Edad_num = convertir_numerico(Edad),
    across(c(Poblacion.2017, Poblacion.2024, Poblacion.2026, Poblacion.2031), convertir_numerico)
  ) %>%
  filter(validar_codigo(cod_com))

pob_ine_edad <- proyecciones_raw %>%
  filter(!is.na(Edad_num)) %>%
  group_by(cod_com, Comuna_Nombre = Nombre.Comuna, Edad_num) %>%
  summarise(
    pob_2017 = sumar_seguro(Poblacion.2017), pob_2024 = sumar_seguro(Poblacion.2024),
    pob_2026 = sumar_seguro(Poblacion.2026), pob_2031 = sumar_seguro(Poblacion.2031),
    .groups = "drop"
  )

pob_ine_comunal <- pob_ine_edad %>%
  group_by(cod_com, Comuna_Nombre) %>%
  summarise(
    pob_2017 = sumar_seguro(pob_2017), pob_2024 = sumar_seguro(pob_2024),
    pob_2026 = sumar_seguro(pob_2026), pob_2031 = sumar_seguro(pob_2031),
    .groups = "drop"
  )

# 4. MINVU, Superficies (recodificacion San Clemente 7108->7109, Teno 7306->7308), DEIS y CASEN
subsidios_minvu <- readr::read_csv("DS49_DS19_viviendas.csv", show_col_types = FALSE) %>%
  mutate(
    cod_com = convertir_numerico(cod_com),
    viviendas = convertir_numerico(viviendas),
    cod_com = case_when(
      comuna == "San Clemente" & cod_com == 7108 ~ 7109,
      comuna == "Teno" & cod_com == 7306 ~ 7308,
      TRUE ~ cod_com
    )
  ) %>%
  filter(validar_codigo(cod_com))

base_superficie <- readr::read_csv("base_superficie_viviendas.csv", show_col_types = FALSE) %>%
  mutate(
    cod_com = convertir_numerico(cod_com),
    superficie_m2 = convertir_numerico(superficie_m2),
    personas_hogar = convertir_numerico(personas_hogar),
    m2_por_persona = convertir_numerico(m2_por_persona),
    cod_com = if_else(comuna == "San Clemente" & cod_com == 7108, 7109, cod_com)
  ) %>%
  filter(validar_codigo(cod_com), !is.na(superficie_m2), superficie_m2 > 0)

defunciones_deis <- readr::read_csv("defunciones_regionales.csv", show_col_types = FALSE)

casen_h234 <- readxl::read_excel("Vivienda_Casen_2024.xlsx", sheet = "234", skip = 5, n_max = 17, .name_repair = "minimal")
names(casen_h234)[1:2] <- c("categoria", "region")
casen_gasto_est <- casen_h234 %>%
  filter(str_detect(str_to_lower(region), "higgins|maule|ñuble")) %>%
  select(region, `2011`, `2017`, `2024`) %>%
  mutate(
    across(c(`2011`, `2017`, `2024`), convertir_numerico),
    uf_2024 = round(`2024` / 37800, 2)
  )

casen_h256 <- readxl::read_excel("Vivienda_Casen_2024.xlsx", sheet = "256", skip = 5, n_max = 35, .name_repair = "minimal")
names(casen_h256)[1:2] <- c("categoria", "region")
casen_no_aseq <- casen_h256 %>%
  filter(categoria == "No asequible", str_detect(str_to_lower(region), "higgins|maule|ñuble")) %>%
  select(region, pct_2024 = `2024`) %>%
  mutate(pct_2024 = convertir_numerico(pct_2024))

# 5. Panel comunal (84 comunas) y panel EDA (19 comunas) -----------------------
panel_comunal <- censo2024_hogares %>%
  inner_join(censo2017_hogares %>% select(cod_com, hogares_2017, unipersonal_2017, biparental_sin_hijos_2017), by = "cod_com") %>%
  inner_join(censo2017_viviendas %>% select(cod_com, casas_2017, deptos_2017, pct_multihogar_2017, tamano_medio_censo_2017), by = "cod_com") %>%
  inner_join(pob_ine_comunal %>% select(cod_com, pob_2017, pob_2024, pob_2026, pob_2031), by = "cod_com") %>%
  mutate(
    region_corta = ifelse(grepl("O'Higgins", region), "O'Higgins", region),
    crec_hogares_abs = hogares_2024 - hogares_2017,
    crec_hogares_pct = if_else(hogares_2017 > 0, (hogares_2024 / hogares_2017 - 1) * 100, NA_real_),
    crec_pob_pct = if_else(pob_2017 > 0, (pob_2024 / pob_2017 - 1) * 100, NA_real_),
    desacople_pct = crec_hogares_pct - crec_pob_pct,
    r_pob_anual = if_else(pob_2017 > 0 & pob_2024 > 0, (pob_2024 / pob_2017)^(1/7) - 1, NA_real_),
    delta_s_anual = if_else(!is.na(tamano_medio_censo_2017) & !is.na(tamano_medio_2024),
                            (tamano_medio_2024 - tamano_medio_censo_2017) / 7, NA_real_),
    es_prioritaria = comuna %in% comunas_estudio,
    es_foco = comuna %in% comunas_foco
  )

panel_eda <- panel_comunal %>% filter(comuna %in% comunas_estudio)

# Resumen regional (Tabla 9)
resumen_19 <- panel_eda %>%
  group_by(Región = region_corta) %>%
  summarise(
    Ámbito = "19 prioritarias",
    Comunas = n_distinct(cod_com),
    `Hogares 2017` = sum(hogares_2017, na.rm = TRUE),
    `Hogares 2024` = sum(hogares_2024, na.rm = TRUE),
    `Población 2024` = sum(pob_2024, na.rm = TRUE),
    `Tam. 2024` = round(weighted.mean(tamano_medio_2024, hogares_2024, na.rm = TRUE), 2),
    `Crec. (%)` = round((sum(hogares_2024, na.rm = TRUE) / sum(hogares_2017, na.rm = TRUE) - 1) * 100, 2),
    .groups = "drop"
  )

resumen_84 <- panel_comunal %>%
  summarise(
    Región = "Total 3 regiones (panel completo)",
    Ámbito = "84 comunas",
    Comunas = n_distinct(cod_com),
    `Hogares 2017` = sum(hogares_2017, na.rm = TRUE),
    `Hogares 2024` = sum(hogares_2024, na.rm = TRUE),
    `Población 2024` = sum(pob_2024, na.rm = TRUE),
    `Tam. 2024` = round(weighted.mean(tamano_medio_2024, hogares_2024, na.rm = TRUE), 2),
    `Crec. (%)` = round((sum(hogares_2024, na.rm = TRUE) / sum(hogares_2017, na.rm = TRUE) - 1) * 100, 2)
  )
resumen_regional <- bind_rows(resumen_19, resumen_84)

# Shift-share (Tabla 10)
shift_share_19 <- panel_eda %>%
  filter(pob_2017 > 0, pob_2024 > 0, tamano_medio_censo_2017 > 0, tamano_medio_2024 > 0) %>%
  mutate(
    delta_H_obs = hogares_2024 - hogares_2017,
    delta_P = pob_2024 - pob_2017,
    ef_pob = delta_P / tamano_medio_censo_2017,
    ef_tam = pob_2017 * (1 / tamano_medio_2024 - 1 / tamano_medio_censo_2017),
    ef_int = delta_P * (1 / tamano_medio_2024 - 1 / tamano_medio_censo_2017),
    delta_H_est = ef_pob + ef_tam + ef_int,
    dif_cont = delta_H_obs - delta_H_est,
    pct_pob = ef_pob / delta_H_est * 100,
    pct_tam = ef_tam / delta_H_est * 100,
    pct_int = ef_int / delta_H_est * 100
  ) %>%
  arrange(desc(delta_H_obs)) %>%
  select(region = region_corta, comuna, cod_com, delta_H_obs, delta_H_est, ef_pob, ef_tam, ef_int, dif_cont, pct_pob, pct_tam, pct_int)

# Composicion familiar 2017 (codigos 1:7)
comp_familiar_17 <- hogares2017_micro %>%
  filter(cod_com %in% panel_eda$cod_com, tipo_hogar_cod %in% 1:7) %>%
  mutate(tipo_hogar_label = case_when(
    tipo_hogar_cod == 1 ~ "Unipersonal",
    tipo_hogar_cod == 2 ~ "Monoparental",
    tipo_hogar_cod == 3 ~ "Pareja sin hijos",
    tipo_hogar_cod == 4 ~ "Pareja con hijos",
    tipo_hogar_cod %in% c(5, 6, 7) ~ "Extenso / Comp. / Sin núcleo"
  )) %>%
  count(tipo_hogar_label, name = "Cantidad") %>%
  mutate(Participacion_pct = Cantidad / sum(Cantidad) * 100) %>%
  arrange(desc(Participacion_pct))

# Habitabilidad y fisico por comuna
habitabilidad_19 <- panel_eda %>%
  left_join(censo2024_hac %>% select(cod_com, hac_medio, hac_critico, pct_hacinamiento), by = "cod_com") %>%
  left_join(censo2024_allegamiento %>% select(cod_com, viv_multihogar, pct_allegamiento_externo), by = "cod_com") %>%
  left_join(censo2024_dorm %>% select(cod_com, total_viv_dorm, dorm_0, dorm_1, dorm_2, dorm_3, dorm_4, dorm_5mas), by = "cod_com") %>%
  mutate(
    pct_casas_17 = casas_2017 / (casas_2017 + deptos_2017) * 100,
    pct_deptos_17 = deptos_2017 / (casas_2017 + deptos_2017) * 100,
    pct_dorm_0_2 = (dorm_0 + dorm_1 + dorm_2) / total_viv_dorm * 100,
    pct_dorm_3mas = (dorm_3 + dorm_4 + dorm_5mas) / total_viv_dorm * 100
  ) %>%
  select(
    region = region_corta, comuna, cod_com, casas_2017, deptos_2017,
    pct_casas_17, pct_deptos_17, pct_multihogar_2017,
    viv_multihogar, pct_allegamiento_externo,
    hac_medio, hac_critico, pct_hacinamiento,
    total_viv_dorm, pct_dorm_0_2, pct_dorm_3mas
  ) %>%
  arrange(desc(pct_hacinamiento))

# Base superficies filtrada a 19 prioritarias (SIN umbral <15 m2/p)
superficie_eda <- base_superficie %>%
  inner_join(panel_eda %>% select(cod_com, region_corta), by = "cod_com") %>%
  filter(!is.na(tipo_vivienda))

sup_tramo <- superficie_eda %>%
  group_by(tipo_vivienda, tramo_superficie) %>%
  summarise(
    Viv = n(),
    Sup_media_m2 = round(mean(superficie_m2), 1),
    Integrantes = round(mean(personas_hogar), 2),
    m2_persona = round(mean(m2_por_persona), 1),
    .groups = "drop"
  ) %>%
  arrange(tipo_vivienda, desc(Sup_media_m2))

# Cohortes etarias INE (19 prioritarias)
cohortes_19 <- proyecciones_raw %>%
  filter(cod_com %in% unique(panel_eda$cod_com), !is.na(Edad_num), Edad_num >= 0) %>%
  mutate(grupo_edad = case_when(
    Edad_num < 15 ~ "0–14",
    Edad_num < 30 ~ "15–29",
    Edad_num < 45 ~ "30–44",
    Edad_num < 65 ~ "45–64",
    TRUE ~ "65+"
  )) %>%
  group_by(grupo_edad) %>%
  summarise(
    Pob_2017 = sum(Poblacion.2017, na.rm = TRUE),
    Pob_2024 = sum(Poblacion.2024, na.rm = TRUE),
    Pob_2031 = sum(Poblacion.2031, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  mutate(
    Crec_24_31_pct = (Pob_2031 / Pob_2024 - 1) * 100,
    grupo_edad = factor(grupo_edad, levels = c("0–14", "15–29", "30–44", "45–64", "65+"))
  ) %>%
  arrange(grupo_edad)

# 6. Mankiw-Weil adaptado (Y2) + Monte Carlo -----------------------------------
tasas_formacion <- panel_eda %>%
  mutate(
    jefatura_2017 = if_else(pob_2017 > 0, hogares_2017 / pob_2017, NA_real_),
    jefatura_2024 = if_else(pob_2024 > 0, hogares_2024 / pob_2024, NA_real_),
    cambio_jefatura_pct = if_else(jefatura_2017 > 0, (jefatura_2024 / jefatura_2017 - 1) * 100, NA_real_),
    delta_jef_anual = (jefatura_2024 - jefatura_2017) / 7
  )

proyeccion_mankiw_weil <- tasas_formacion %>%
  filter(
    !is.na(pob_2026), !is.na(pob_2031), !is.na(jefatura_2017), !is.na(jefatura_2024),
    pob_2026 > 0, pob_2031 > 0, jefatura_2017 >= 0, jefatura_2024 >= 0,
    jefatura_2017 <= 1, jefatura_2024 <= 1
  ) %>%
  mutate(
    hogares_2026_estable = pob_2026 * jefatura_2024,
    hogares_2031_estable = pob_2031 * jefatura_2024,
    demanda_estable = hogares_2031_estable - hogares_2026_estable,

    jef_2026_base = pmin(1, pmax(0, jefatura_2024 + 2 * delta_jef_anual)),
    jef_2031_base = pmin(1, pmax(0, jefatura_2024 + 7 * delta_jef_anual)),
    hogares_2026_base = pob_2026 * jef_2026_base,
    hogares_2031_base = pob_2031 * jef_2031_base,
    demanda_base_y2 = hogares_2031_base - hogares_2026_base,
    crec_neto_26_31_pct = 100 * demanda_base_y2 / hogares_2026_base,

    jef_2026_ampliado = pmin(1, pmax(0, jefatura_2024 + 3 * delta_jef_anual)),
    jef_2031_ampliado = pmin(1, pmax(0, jefatura_2024 + 10.5 * delta_jef_anual)),
    hogares_2026_ampliado = pob_2026 * jef_2026_ampliado,
    hogares_2031_ampliado = pob_2031 * jef_2031_ampliado,
    demanda_ampliada = hogares_2031_ampliado - hogares_2026_ampliado,

    demanda_min_escenarios = pmin(demanda_estable, demanda_base_y2, demanda_ampliada),
    demanda_max_escenarios = pmax(demanda_estable, demanda_base_y2, demanda_ampliada),
    demanda_neta_y2 = demanda_base_y2,
    hogares_2031_efectivo = hogares_2031_base
  )

proyecciones_anuales <- tidyr::crossing(proyeccion_mankiw_weil, anio = 2026:2031) %>%
  mutate(
    poblacion_estimada = pob_2026 + (pob_2031 - pob_2026) * (anio - 2026) / 5,
    tasa_estable = jefatura_2024,
    tasa_tendencial = pmin(1, pmax(0, jefatura_2024 + (anio - 2024) * delta_jef_anual)),
    tasa_ampliada = pmin(1, pmax(0, jefatura_2024 + 1.5 * (anio - 2024) * delta_jef_anual)),
    hogares_estable = poblacion_estimada * tasa_estable,
    hogares_tendencial = poblacion_estimada * tasa_tendencial,
    hogares_ampliado = poblacion_estimada * tasa_ampliada,
    minimo_escenarios = pmin(hogares_estable, hogares_tendencial, hogares_ampliado),
    maximo_escenarios = pmax(hogares_estable, hogares_tendencial, hogares_ampliado),
    amplitud = maximo_escenarios - minimo_escenarios,
    amplitud_relativa_pct = if_else(hogares_tendencial > 0, 100 * amplitud / hogares_tendencial, NA_real_)
  ) %>%
  group_by(comuna) %>%
  mutate(incremento_acumulado_tendencial = hogares_tendencial - hogares_tendencial[anio == 2026]) %>%
  ungroup()

set.seed(123)
n_sim <- 5000
simulaciones_y2 <- proyeccion_mankiw_weil %>%
  select(region = region_corta, comuna, pob_2026, pob_2031, jefatura_2024, delta_jef_anual) %>%
  tidyr::crossing(simulacion = seq_len(n_sim)) %>%
  mutate(
    sd_tendencia = pmax(abs(delta_jef_anual) * 0.50, 0.002),
    tendencia_simulada = rnorm(n = dplyr::n(), mean = delta_jef_anual, sd = sd_tendencia)
  ) %>%
  tidyr::crossing(anio = 2027:2031) %>%
  mutate(
    poblacion = pob_2026 + (pob_2031 - pob_2026) * (anio - 2026) / 5,
    tasa_simulada = pmin(1, pmax(0, jefatura_2024 + (anio - 2024) * tendencia_simulada)),
    hogares_simulados = poblacion * tasa_simulada
  )

incertidumbre_y2 <- simulaciones_y2 %>%
  group_by(region, comuna, anio) %>%
  summarise(
    Media = mean(hogares_simulados),
    SD_MC = sd(hogares_simulados),
    EE_MC = SD_MC / sqrt(n_sim),
    Mediana = median(hogares_simulados),
    Limite_inferior = as.numeric(quantile(hogares_simulados, 0.025)),
    Limite_superior = as.numeric(quantile(hogares_simulados, 0.975)),
    .groups = "drop"
  )

# 7. GLM Binomial Negativo (completo y reducido), Cook y LOOCV (Y3) -----------
datos_glm <- subsidios_minvu %>%
  filter(cod_com %in% panel_comunal$cod_com) %>%
  group_by(cod_com) %>%
  summarise(viviendas_subsidio = sum(viviendas, na.rm = TRUE), .groups = "drop") %>%
  inner_join(panel_comunal %>% select(cod_com, region = region_corta, comuna, hogares_2024, tamano_medio_2024), by = "cod_com") %>%
  inner_join(censo2024_hac %>% select(cod_com, pct_hacinamiento), by = "cod_com") %>%
  filter(
    is.finite(viviendas_subsidio), is.finite(hogares_2024),
    is.finite(pct_hacinamiento), is.finite(tamano_medio_2024),
    viviendas_subsidio >= 0, hogares_2024 > 0
  ) %>%
  mutate(tasa_por_1000 = 1000 * viviendas_subsidio / hogares_2024)

formula_glm     <- viviendas_subsidio ~ pct_hacinamiento + tamano_medio_2024 + offset(log(hogares_2024))
formula_glm_red <- viviendas_subsidio ~ tamano_medio_2024 + offset(log(hogares_2024))
mod_poisson <- glm(formula_glm, family = poisson(link = "log"), data = datos_glm)
mod_nb      <- MASS::glm.nb(formula_glm, data = datos_glm)
mod_nb_red  <- MASS::glm.nb(formula_glm_red, data = datos_glm)

disp_poisson <- sum(residuals(mod_poisson, type = "pearson")^2) / df.residual(mod_poisson)
disp_nb      <- sum(residuals(mod_nb, type = "pearson")^2) / df.residual(mod_nb)
disp_nb_red  <- sum(residuals(mod_nb_red, type = "pearson")^2) / df.residual(mod_nb_red)

n_obs_glm <- nrow(datos_glm)
pred_nb <- pred_nb_red <- pred_base <- rep(NA_real_, n_obs_glm)
for (i in seq_len(n_obs_glm)) {
  train_data <- datos_glm[-i, ]
  test_data  <- datos_glm[i, , drop = FALSE]
  mod_nb_train     <- MASS::glm.nb(formula_glm, data = train_data)
  mod_nb_red_train <- MASS::glm.nb(formula_glm_red, data = train_data)
  pred_nb[i]     <- as.numeric(predict(mod_nb_train, newdata = test_data, type = "response"))
  pred_nb_red[i] <- as.numeric(predict(mod_nb_red_train, newdata = test_data, type = "response"))
  tasa_media     <- sum(train_data$viviendas_subsidio) / sum(train_data$hogares_2024)
  pred_base[i]   <- test_data$hogares_2024 * tasa_media
}

rmse_fn <- function(y, yhat) sqrt(mean((y - yhat)^2))
mae_fn  <- function(y, yhat) mean(abs(y - yhat))

tabla_comp_y3 <- tibble::tribble(
  ~Modelo, ~Disp_Pearson, ~AIC, ~BIC, ~RMSE_LOOCV, ~MAE_LOOCV, ~MAE_tasa,
  "GLM Poisson", disp_poisson, AIC(mod_poisson), BIC(mod_poisson), NA_real_, NA_real_, NA_real_,
  "GLM Binomial Negativo completo", disp_nb, AIC(mod_nb), BIC(mod_nb),
  rmse_fn(datos_glm$viviendas_subsidio, pred_nb),
  mae_fn(datos_glm$viviendas_subsidio, pred_nb),
  mae_fn(1000 * datos_glm$viviendas_subsidio / datos_glm$hogares_2024, 1000 * pred_nb / datos_glm$hogares_2024),
  "GLM Binomial Negativo reducido", disp_nb_red, AIC(mod_nb_red), BIC(mod_nb_red),
  rmse_fn(datos_glm$viviendas_subsidio, pred_nb_red),
  mae_fn(datos_glm$viviendas_subsidio, pred_nb_red),
  mae_fn(1000 * datos_glm$viviendas_subsidio / datos_glm$hogares_2024, 1000 * pred_nb_red / datos_glm$hogares_2024),
  "Modelo inercial (tasa media)", NA_real_, NA_real_, NA_real_,
  rmse_fn(datos_glm$viviendas_subsidio, pred_base),
  mae_fn(datos_glm$viviendas_subsidio, pred_base),
  mae_fn(1000 * datos_glm$viviendas_subsidio / datos_glm$hogares_2024, 1000 * pred_base / datos_glm$hogares_2024)
)

sum_nb <- summary(mod_nb)$coefficients
ci_nb  <- suppressMessages(confint(mod_nb))
tabla_coefs_nb <- tibble::tibble(
  Modelo = "NB completo",
  Parametro = c("Intercepto (B0)", "Hacinamiento % (B2)", "Tamaño medio del hogar (B3)"),
  Estimacion = as.numeric(sum_nb[, 1]),
  EE = as.numeric(sum_nb[, 2]),
  z = as.numeric(sum_nb[, 3]),
  Valor_p = as.numeric(sum_nb[, 4]),
  IC_inf = as.numeric(ci_nb[, 1]),
  IC_sup = as.numeric(ci_nb[, 2]),
  IRR = exp(as.numeric(sum_nb[, 1]))
)

sum_red <- summary(mod_nb_red)$coefficients
ci_red  <- suppressMessages(confint(mod_nb_red))
tabla_coefs_nb_red <- tibble::tibble(
  Modelo = "NB reducido",
  Parametro = c("Intercepto (B0)", "Tamaño medio del hogar (B3)"),
  Estimacion = as.numeric(sum_red[, 1]),
  EE = as.numeric(sum_red[, 2]),
  z = as.numeric(sum_red[, 3]),
  Valor_p = as.numeric(sum_red[, 4]),
  IC_inf = as.numeric(ci_red[, 1]),
  IC_sup = as.numeric(ci_red[, 2]),
  IRR = exp(as.numeric(sum_red[, 1]))
)

diag_glm_df <- tibble::tibble(
  comuna = datos_glm$comuna,
  region = datos_glm$region,
  viviendas_observadas = datos_glm$viviendas_subsidio,
  pred_loocv_nb = round(pred_nb),
  pred_loocv_red = round(pred_nb_red),
  pred_loocv_inercial = round(pred_base),
  fitted_k = as.numeric(fitted(mod_nb)) / 1000,
  dev_res = as.numeric(residuals(mod_nb, type = "deviance")),
  cook = as.numeric(cooks.distance(mod_nb)),
  influyente = as.numeric(cooks.distance(mod_nb)) > (4 / nobs(mod_nb))
)

extraer_sens <- function(modelo, nombre) {
  cs <- summary(modelo)$coefficients
  tibble::tibble(
    Modelo = nombre,
    n = nobs(modelo),
    Variable = c("Intercepto", "Hacinamiento (%)", "Tamaño medio 2024"),
    Estimacion = round(as.numeric(cs[, 1]), 4),
    EE = round(as.numeric(cs[, 2]), 4),
    Valor_p = as.numeric(cs[, 4]),
    IRR = round(exp(as.numeric(cs[, 1])), 3)
  )
}
sensibilidad_cook <- dplyr::bind_rows(
  extraer_sens(mod_nb, "Original (n = 26)"),
  extraer_sens(update(mod_nb, data = datos_glm %>% filter(comuna != "Maule")), "Sin Maule (n = 25)"),
  extraer_sens(update(mod_nb, data = datos_glm %>% filter(comuna != "Chillán Viejo")), "Sin Chillán Viejo (n = 25)"),
  extraer_sens(update(mod_nb, data = datos_glm %>% filter(!comuna %in% c("Maule", "Chillán Viejo"))), "Sin ambas (n = 24)")
)

programas_minvu_19 <- subsidios_minvu %>%
  inner_join(panel_eda %>% select(cod_com, reg_corta = region_corta), by = "cod_com") %>%
  group_by(region = reg_corta, programa) %>%
  summarise(viviendas = sum(viviendas, na.rm = TRUE), .groups = "drop")

# 8. Composicion por tamano 2031 y Regla de las 100 viviendas -----------------
datos_comp_2031 <- readr::read_delim("proyeccion_composicion_hogares_2031.csv", delim = ";", show_col_types = FALSE) %>%
  mutate(COMUNA = as.numeric(COMUNA), across(c(tam_17, tam_24, delta_tam, starts_with("p_")), as.numeric))

redondea_a_100 <- function(x) {
  base <- floor(x)
  faltantes <- 100 - sum(base)
  if (faltantes > 0) {
    idx <- order(x - base, decreasing = TRUE)[seq_len(faltantes)]
    base[idx] <- base[idx] + 1
  }
  base
}

proyeccion_hogares_tamano_2031 <- proyeccion_mankiw_weil %>%
  select(
    region = region_corta, comuna, cod_com, hogares_2024,
    hogares_2026_base, hogares_2031_base, demanda_neta_y2,
    demanda_min_escenarios, demanda_max_escenarios
  ) %>%
  left_join(datos_comp_2031, by = c("cod_com" = "COMUNA")) %>%
  mutate(
    hogares_2031_entero = round(hogares_2031_base),
    hog_1p_2031_tend = round(hogares_2031_entero * (p_1p_tend / 100)),
    hog_2p_2031_tend = round(hogares_2031_entero * (p_2p_tend / 100)),
    hog_3mas_2031_tend = as.integer(hogares_2031_entero - hog_1p_2031_tend - hog_2p_2031_tend)
  )

regla_100_resultado <- proyeccion_hogares_tamano_2031 %>%
  mutate(
    unidades_17 = purrr::pmap(list(p_1p_est, p_2p_est, p_3mas_est), ~ redondea_a_100(c(..1, ..2, ..3))),
    u_1p_17 = purrr::map_dbl(unidades_17, ~ .x[1]),
    u_2p_17 = purrr::map_dbl(unidades_17, ~ .x[2]),
    u_3mas_17 = purrr::map_dbl(unidades_17, ~ .x[3]),
    unidades_31 = purrr::pmap(list(p_1p_tend, p_2p_tend, p_3mas_tend), ~ redondea_a_100(c(..1, ..2, ..3))),
    u_1p_31 = purrr::map_dbl(unidades_31, ~ .x[1]),
    u_2p_31 = purrr::map_dbl(unidades_31, ~ .x[2]),
    u_3mas_31 = purrr::map_dbl(unidades_31, ~ .x[3]),
    var_1p = as.integer(u_1p_31 - u_1p_17),
    var_2p = as.integer(u_2p_31 - u_2p_17),
    var_3mas = as.integer(u_3mas_31 - u_3mas_17),
    es_foco = comuna %in% comunas_foco
  )

# 9. Tablas ejecutivas del informe (Tablas 13, 18, 19, 20, 21, 22, 8) ----------
tabla_casen_fin <- tibble::tribble(
  ~`Región / Grupo`, ~`Indicadores y supuestos`, ~Resultado, ~`Implicancia para el proyecto`,
  "O'Higgins", "Pobreza ingresos / multidim.; gasto vivienda; no asequibles",
  paste0("6,9% / 15,2%; ", fmt_num(casen_gasto_est$uf_2024[1], 2), " UF; ", fmt_num(casen_no_aseq$pct_2024[1], 1), "%"),
  "Presión económica asociada al gasto en vivienda.",
  "Maule", "Pobreza ingresos / multidim.; gasto vivienda; no asequibles",
  paste0("7,8% / 17,4%; ", fmt_num(casen_gasto_est$uf_2024[2], 2), " UF; ", fmt_num(casen_no_aseq$pct_2024[2], 1), "%"),
  "Se observa un aumento de la sobrecarga del gasto en vivienda.",
  "Ñuble", "Pobreza ingresos / multidim.; gasto vivienda; no asequibles",
  paste0("11,8% / 20,9%; ", fmt_num(casen_gasto_est$uf_2024[3], 2), " UF; ", fmt_num(casen_no_aseq$pct_2024[3], 1), "%"),
  "Mayor vulnerabilidad económica y necesidad de apoyo habitacional.",
  "Quintiles I–II", "Ingreso: $380 mil–$680 mil; dividendo máximo: 25% del ingreso",
  "536–962 UF", "Acceso principalmente mediante DS49 o DS19 vulnerable.",
  "Quintiles III–IV", "Ingreso: $1,05–$1,65 millones; dividendo máximo: 25–28%",
  "1.484–2.612 UF", "Posible acceso a proyectos DS19 para sectores medios y DS1.",
  "Quintil V", "Ingreso: $3,20 millones; dividendo máximo: 30%",
  "5.431 UF", "Mayor posibilidad de acceso al mercado inmobiliario privado."
)

matriz_100_arq <- tibble::tribble(
  ~`Tipo de hogar`, ~`Tipología y accesibilidad sugerida`, ~`Dorm.`, ~`Sup. ref. (m²)`, ~`Programas por evaluar`,
  "Unipersonal", "Departamento o casa compacta con acceso universal.", "1-2", 42, "DS19 / DS1 / Privado",
  "Parejas sin hijos", "Departamento o casa pareada compacta.", "1-2", 54, "DS19 / DS1",
  "Hogares pequeños o monoparentales", "Departamento funcional con espacios bien distribuidos.", "2", 56, "DS19 / DS49",
  "Familiar de 3+ personas", "Casa pareada con espacios familiares.", "2-3", 62, "DS19 / DS49",
  "Familiar amplio", "Casa aislada o con posibilidad de ampliación.", "3+", 70, "DS1 / DS10 / Privado"
)

fichas_directivas <- regla_100_resultado %>%
  filter(comuna %in% comunas_foco) %>%
  arrange(match(comuna, comunas_foco)) %>%
  mutate(
    rango_escenarios = paste0("[", fmt_num(demanda_min_escenarios), " – ", fmt_num(demanda_max_escenarios), "]"),
    regla_100_17 = paste0(u_1p_17, "/", u_2p_17, "/", u_3mas_17),
    regla_100_31 = paste0(u_1p_31, "/", u_2p_31, "/", u_3mas_31),
    variacion_100 = paste0(sprintf("%+d", var_1p), "/", sprintf("%+d", var_2p), "/", sprintf("%+d", var_3mas)),
    segmento_prioritario = case_when(
      comuna %in% c("Talca", "Rancagua", "Chillán") ~ "DS19: departamentos y casas",
      comuna %in% c("Maule", "Machalí") ~ "DS19 / DS1 / Privado",
      comuna %in% c("Curicó", "Linares", "San Carlos") ~ "DS19 / DS49",
      TRUE ~ "Según mercado local"
    ),
    veredicto = case_when(
      comuna == "Maule" ~ "Evaluar conjuntos de viviendas familiares.",
      comuna == "Talca" ~ "Evaluar proyectos mixtos de departamentos y casas.",
      comuna == "Machalí" ~ "Evaluar viviendas familiares para sectores medios.",
      comuna == "Chillán" ~ "Evaluar conjuntos habitacionales mixtos.",
      comuna == "Rancagua" ~ "Evaluar proyectos mixtos y densificación.",
      comuna == "Curicó" ~ "Evaluar proyectos mixtos de escala moderada.",
      comuna == "Linares" ~ "Evaluar proyectos mixtos y segmentos subsidiados.",
      comuna == "San Carlos" ~ "Evaluar viviendas compactas y familiares.",
      TRUE ~ "Mantener monitoreo comercial."
    ),
    fase = case_when(
      comuna %in% c("Talca", "Curicó", "Linares", "Constitución") ~ "Fase 1 - Consolidación",
      TRUE ~ "Fase 1 - Expansión"
    )
  )

tabla_expansion <- tibble::tribble(
  ~Zona, ~`Comuna foco`, ~Fase, ~`Formación neta 2026-2031`, ~`Aspectos por evaluar`, ~`Recomendación estratégica`,
  "Maule", "Talca", "Fase 1 - Consolidación", "7.729", "Disponibilidad de suelo", "Evaluar proyectos mixtos de departamentos y casas DS19.",
  "Maule", "Curicó", "Fase 1 - Consolidación", "5.204", "Precio y disponibilidad de suelo", "Evaluar proyectos mixtos de escala moderada.",
  "Maule", "Linares / Constitución", "Fase 1 - Consolidación", "2.148 / 1.275", "Factibilidad predial y comercial", "Evaluar proyectos de escala moderada y demanda subsidiada.",
  "Maule", "Maule", "Fase 1 - Expansión", "2.011", "Disponibilidad de terrenos", "Evaluar conjuntos de viviendas familiares DS19.",
  "O'Higgins", "Rancagua / Machalí", "Fase 1 - Expansión", "7.399 / 2.040", "Precio de suelo y densificación", "Evaluar proyectos mixtos DS19 y viviendas familiares.",
  "Ñuble", "Chillán / Chillán Viejo", "Fase 1 - Expansión", "5.531 / 918", "Suelo periurbano y servicios", "Evaluar conjuntos habitacionales DS19 y DS49.",
  "Ñuble", "San Carlos", "Fase 1 - Expansión", "1.512", "Factibilidad predial", "Evaluar proyectos compactos y subsidiados.",
  "Biobío", "Los Ángeles / Concepción / San Pedro de la Paz", "Fase 2 - Nacional", "No estimada", "Suelo, competencia y mercado", "Estudiar oportunidades de expansión y aplicación del DS19.",
  "Magallanes", "Punta Arenas", "Fase 2 - Nacional", "No estimada", "Condiciones locales y costos constructivos", "Evaluar oportunidades de expansión a largo plazo."
)

tabla_riesgos_normativos <- tibble::tribble(
  ~`Polo urbano`, ~`Prestador por confirmar`, ~`Verificación sanitaria`, ~`Revisión normativa`, ~`Aspectos por evaluar y acciones preventivas`,
  "Talca / Maule", "Nuevosur", "Solicitar certificado de factibilidad de agua potable y alcantarillado.", "Zonificación, densidad y extensión urbana.", "Verificar capacidad de redes antes de adquirir terrenos.",
  "Curicó / Linares / Constitución", "Nuevosur", "Verificar factibilidad sanitaria y conexiones.", "Uso de suelo, constructibilidad y restricciones.", "Evaluar disponibilidad de suelo urbanizado y escala del proyecto.",
  "Rancagua / Machalí", "Essbio / operador local", "Verificar capacidad de las redes sanitarias.", "PRC, densidad y conectividad.", "Evaluar costos de suelo y urbanización antes de invertir.",
  "Chillán / Chillán Viejo / San Carlos", "Essbio / operador local", "Solicitar certificados de factibilidad sanitaria.", "Uso de suelo y expansión urbana.", "Evaluar accesibilidad, servicios y condiciones de los terrenos.",
  "Los Ángeles / Concepción / San Pedro de la Paz / Punta Arenas", "Operador local", "Verificar disponibilidad sanitaria e infraestructura.", "Normativa urbana y subdivisión.", "Evaluar competencia, condiciones climáticas y costos constructivos."
)

tabla_senales <- tibble::tribble(
  ~`Resultado del estudio`, ~`Recomendación gerencial`, ~`Limitación metodológica`,
  "Aumento de hogares pequeños: de 42 a 46 unidades por cada 100 viviendas en Talca, Rancagua y Chillán. En Maule y Machalí predominan los hogares familiares.",
  "Evaluar una mayor oferta de viviendas compactas en las capitales regionales y mantener una orientación familiar en Maule y Machalí, considerando accesibilidad y distribución de espacios.",
  "La composición proyectada de hogares no equivale a ventas ni determina directamente la cantidad de dormitorios.",
  "Registros MINVU: 29.290 viviendas DS19 y 16.910 viviendas DS49.",
  "Evaluar proyectos DS19 y DS49 en Talca, Chillán, Curicó y Linares, además de alternativas DS1 y privadas en Machalí.",
  "Los registros MINVU no representan demanda insatisfecha. Los proyectos están sujetos a requisitos, cupos y financiamiento.",
  "Sensibilidad entre escenarios: Bulnes (21,3 %), Pichilemu (18,6 %) y Coihueco (17,1 %). En Talca, la amplitud alcanza 12.253 hogares.",
  "Evaluar proyectos por etapas, utilizando el escenario tendencial como referencia y el menor valor entre escenarios para analizar condiciones desfavorables.",
  "Los rangos de escenarios y las bandas Monte Carlo son exploratorios y no corresponden a intervalos de confianza calibrados.",
  "Existencia de hogares con dificultades de acceso habitacional y necesidad de verificar suelo y redes sanitarias.",
  "Verificar factibilidad sanitaria, normativa, disponibilidad de suelo y capacidad de financiamiento antes de comprometer inversiones.",
  "La evaluación territorial no sustituye los estudios técnicos, comerciales y financieros de cada proyecto.",
  "Ausencia de series comerciales internas correspondientes a las variables Y5-Y9.",
  "Registrar precios, reservas, ventas y tiempos de comercialización. Incorporar indicadores económicos y evaluar futuros modelos de tiempo hasta la venta.",
  "Las bases utilizadas no permiten estimar directamente la velocidad de venta, la demanda comercial efectiva ni la rentabilidad."
)

tabla_metodos <- tibble::tribble(
  ~No, ~Metodología, ~Tipo, ~`Ventaja principal`, ~`Limitación clave`, ~Decisión,
  1, "Mankiw–Weil adaptado", "Demográfico", "Transparente por tasas; no requiere ventas.", "No incorpora tasas hipotecarias.", "ELEGIDO para Y2 (hogares)",
  2, "GLM Binomial Negativo (completo y reducido)", "Estadístico", "Modela conteos y corrige sobredispersión; versión reducida mejora RMSE en LOOCV.", "Sensible a n pequeño y endogeneidad.", "ELEGIDO para Y3 (subsidios)",
  3, "GLM Poisson", "Estadístico", "Modelo clásico base para conteos.", "Subestima EE ante sobredispersión (116,3).", "DESCARTADO (sobredispersión)",
  4, "Modelo Inercial (Tasa Media)", "Benchmark", "Simple, estable y sin sobreajuste.", "No explica covariables territoriales.", "ELEGIDO como base LOOCV",
  5, "Regresión Lineal / MCO", "Estadístico", "Interpretación directa.", "Puede predecir conteos negativos.", "DESCARTADO para conteos",
  6, "Random Forest", "Machine Learning", "Captura no linealidades complejas.", "Alta varianza en muestras pequeñas.", "NO definitivo (n acotado)",
  7, "XGBoost", "Machine Learning", "Alta precisión en grandes volúmenes.", "Alto sobreajuste con n = 26.", "NO definitivo (n acotado)",
  8, "Regresión Espacial (SAR)", "Econométrico", "Captura dependencia espacial vecina.", "Exige matriz W y mayor cobertura.", "DESCARTADO (alcance datos)",
  9, "Supervivencia (Weibull)", "Tiempo de falla", "Estima meses hasta venta con censura.", "Requiere fechas de oferta y venta.", "NO estimado (sin CRM)",
  10, "Redes Neuronales / LSTM", "Deep Learning", "Dinámicas temporales no lineales.", "Exige miles de series largas.", "DESCARTADO (solo 2 censos)"
)

# Guardar RDS ------------------------------------------------------------------
saveRDS(panel_comunal,                  file.path(out_dir, "panel_comunal.rds"))
saveRDS(panel_eda,                      file.path(out_dir, "panel_eda.rds"))
saveRDS(resumen_regional,               file.path(out_dir, "resumen_regional.rds"))
saveRDS(shift_share_19,                 file.path(out_dir, "shift_share_19.rds"))
saveRDS(comp_familiar_17,               file.path(out_dir, "comp_familiar_17.rds"))
saveRDS(habitabilidad_19,               file.path(out_dir, "habitabilidad_19.rds"))
saveRDS(superficie_eda,                 file.path(out_dir, "superficie_eda.rds"))
saveRDS(sup_tramo,                      file.path(out_dir, "sup_tramo.rds"))
saveRDS(cohortes_19,                    file.path(out_dir, "cohortes_19.rds"))
saveRDS(defunciones_deis,               file.path(out_dir, "defunciones_deis.rds"))
saveRDS(proyeccion_mankiw_weil,         file.path(out_dir, "proyeccion_mankiw_weil.rds"))
saveRDS(proyecciones_anuales,           file.path(out_dir, "proyecciones_anuales.rds"))
saveRDS(incertidumbre_y2,               file.path(out_dir, "incertidumbre_y2.rds"))
saveRDS(datos_glm,                      file.path(out_dir, "datos_glm.rds"))
saveRDS(tabla_comp_y3,                  file.path(out_dir, "tabla_comp_y3.rds"))
saveRDS(tabla_coefs_nb,                 file.path(out_dir, "tabla_coefs_nb.rds"))
saveRDS(tabla_coefs_nb_red,             file.path(out_dir, "tabla_coefs_nb_red.rds"))
saveRDS(diag_glm_df,                    file.path(out_dir, "diag_glm_df.rds"))
saveRDS(sensibilidad_cook,              file.path(out_dir, "sensibilidad_cook.rds"))
saveRDS(programas_minvu_19,             file.path(out_dir, "programas_minvu_19.rds"))
saveRDS(proyeccion_hogares_tamano_2031, file.path(out_dir, "proyeccion_hogares_tamano_2031.rds"))
saveRDS(regla_100_resultado,            file.path(out_dir, "regla_100_resultado.rds"))
saveRDS(tabla_casen_fin,                file.path(out_dir, "tabla_casen_fin.rds"))
saveRDS(matriz_100_arq,                 file.path(out_dir, "matriz_100_arq.rds"))
saveRDS(fichas_directivas,              file.path(out_dir, "fichas_directivas.rds"))
saveRDS(tabla_expansion,                file.path(out_dir, "tabla_expansion.rds"))
saveRDS(tabla_riesgos_normativos,       file.path(out_dir, "tabla_riesgos_normativos.rds"))
saveRDS(tabla_senales,                  file.path(out_dir, "tabla_senales.rds"))
saveRDS(tabla_metodos,                  file.path(out_dir, "tabla_metodos.rds"))

message("Datos generados exitosamente en: ", out_dir)

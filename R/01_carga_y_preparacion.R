# ==============================================================================
# 01_carga_y_preparacion.R
# Carga, validacion, recodificacion y construccion del panel comunal (84 / 19)
# Todas las rutas son relativas a la raiz del repositorio (Base_datos/)
# ==============================================================================

convertir_numerico <- function(x) suppressWarnings(as.numeric(as.character(x)))
validar_codigo     <- function(x) !is.na(x) & is.finite(x) & x > 0
sumar_seguro       <- function(x) if (all(is.na(x))) NA_real_ else sum(x, na.rm = TRUE)

comunas_estudio <- c(
  "Rancagua", "Machalí", "Graneros", "Rengo", "San Fernando", "Pichilemu",
  "Talca", "Maule", "Curicó", "Linares", "Constitución", "San Clemente",
  "Parral", "San Javier",
  "Chillán", "Chillán Viejo", "San Carlos", "Coihueco", "Bulnes",
  "Concepción", "San Pedro de la Paz", "Los Ángeles", "Punta Arenas"
)

# Validacion previa de archivos requeridos en Base_datos/
archivos_req <- c(
  "Base_datos/V1_Viviendas-y-hogares-censados.xlsx",
  "Base_datos/V3_N-de-dormitorios-hacinamiento-y-viv-con-mas-de-un-hogar.xlsx",
  "Base_datos/censo2017_hogares_comunal.csv",
  "Base_datos/censo2017_viviendas_comunal.csv",
  "Base_datos/censo2017_hogares_regiones.csv.gz",
  "Base_datos/estimaciones-y-proyecciones-2002-2035-comunas.csv",
  "Base_datos/DS49_DS19_viviendas.csv",
  "Base_datos/base_superficie_viviendas.csv",
  "Base_datos/defunciones_regionales.csv",
  "Base_datos/Vivienda_Casen_2024.xlsx"
)
faltantes_datos <- archivos_req[!file.exists(archivos_req)]
if (length(faltantes_datos) > 0) {
  stop("Faltan archivos requeridos en Base_datos/: ", paste(faltantes_datos, collapse = ", "))
}

# 1. Censo 2024 (V1 y V3: dormitorios, hacinamiento y allegamiento) -------------
v1_raw <- readxl::read_excel("Base_datos/V1_Viviendas-y-hogares-censados.xlsx", sheet = "6", skip = 3)
names(v1_raw)[1:8] <- c("cod_reg", "region", "cod_prov", "provincia", "cod_com", "comuna", "hogares_2024", "tamano_medio_2024")
censo2024_hogares <- v1_raw %>%
  mutate(
    cod_reg = convertir_numerico(cod_reg),
    cod_com = convertir_numerico(cod_com),
    hogares_2024 = convertir_numerico(hogares_2024),
    tamano_medio_2024 = convertir_numerico(tamano_medio_2024)
  ) %>%
  filter(validar_codigo(cod_com), !is.na(hogares_2024))

v3_raw_dorm <- readxl::read_excel("Base_datos/V3_N-de-dormitorios-hacinamiento-y-viv-con-mas-de-un-hogar.xlsx", sheet = "2", skip = 3)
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

v3_raw_hac <- readxl::read_excel("Base_datos/V3_N-de-dormitorios-hacinamiento-y-viv-con-mas-de-un-hogar.xlsx", sheet = "4", skip = 3)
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

v3_raw_alleg <- readxl::read_excel("Base_datos/V3_N-de-dormitorios-hacinamiento-y-viv-con-mas-de-un-hogar.xlsx", sheet = "6", skip = 3)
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

# 2. Censo 2017 (comunal y microdatos regionales comprimidos en .csv.gz) --------
censo2017_hogares <- readr::read_delim("Base_datos/censo2017_hogares_comunal.csv", delim = ";", show_col_types = FALSE) %>%
  mutate(cod_reg = convertir_numerico(cod_reg), cod_com = convertir_numerico(cod_com), hogares_2017 = convertir_numerico(hogares_2017)) %>%
  filter(validar_codigo(cod_com))

censo2017_viviendas <- readr::read_delim("Base_datos/censo2017_viviendas_comunal.csv", delim = ";", show_col_types = FALSE) %>%
  mutate(
    cod_reg = convertir_numerico(cod_reg), cod_com = convertir_numerico(cod_com),
    casas_2017 = convertir_numerico(casas_2017), deptos_2017 = convertir_numerico(deptos_2017),
    pct_multihogar_2017 = convertir_numerico(gsub(",", ".", as.character(pct_multihogar_2017))),
    tamano_medio_censo_2017 = convertir_numerico(gsub(",", ".", as.character(tamano_medio_censo_2017)))
  ) %>%
  filter(validar_codigo(cod_com))

hogares2017_micro <- readr::read_delim("Base_datos/censo2017_hogares_regiones.csv.gz", delim = ";", show_col_types = FALSE) %>%
  filter(TIPO_OPERATIVO == 1) %>%
  mutate(cod_reg = convertir_numerico(REGION), cod_com = convertir_numerico(COMUNA), tipo_hogar_cod = convertir_numerico(TIPO_HOGAR)) %>%
  filter(validar_codigo(cod_com))

# 3. Proyecciones INE ----------------------------------------------------------
proyecciones_raw <- read.csv("Base_datos/estimaciones-y-proyecciones-2002-2035-comunas.csv", fileEncoding = "latin1", stringsAsFactors = FALSE)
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

# 4. MINVU, Superficies (recodificacion cod_com), DEIS y CASEN 2024 ------------
subsidios_minvu <- readr::read_csv("Base_datos/DS49_DS19_viviendas.csv", show_col_types = FALSE) %>%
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

base_superficie <- readr::read_csv("Base_datos/base_superficie_viviendas.csv", show_col_types = FALSE) %>%
  mutate(
    cod_com = convertir_numerico(cod_com),
    superficie_m2 = convertir_numerico(superficie_m2),
    personas_hogar = convertir_numerico(personas_hogar),
    m2_por_persona = convertir_numerico(m2_por_persona),
    cod_com = if_else(comuna == "San Clemente" & cod_com == 7108, 7109, cod_com)
  ) %>%
  filter(validar_codigo(cod_com), !is.na(superficie_m2), superficie_m2 > 0)

defunciones_deis <- readr::read_csv("Base_datos/defunciones_regionales.csv", show_col_types = FALSE)

casen_h234 <- readxl::read_excel("Base_datos/Vivienda_Casen_2024.xlsx", sheet = "234", skip = 5, n_max = 17, .name_repair = "minimal")
names(casen_h234)[1:2] <- c("categoria", "region")
casen_gasto_est <- casen_h234 %>%
  filter(str_detect(str_to_lower(region), "higgins|maule|ñuble")) %>%
  select(region, `2011`, `2017`, `2024`) %>%
  mutate(
    across(c(`2011`, `2017`, `2024`), convertir_numerico),
    uf_2024 = round(`2024` / 37800, 2)
  )

casen_h256 <- readxl::read_excel("Base_datos/Vivienda_Casen_2024.xlsx", sheet = "256", skip = 5, n_max = 35, .name_repair = "minimal")
names(casen_h256)[1:2] <- c("categoria", "region")
casen_no_aseq <- casen_h256 %>%
  filter(categoria == "No asequible", str_detect(str_to_lower(region), "higgins|maule|ñuble")) %>%
  select(region, pct_2024 = `2024`) %>%
  mutate(pct_2024 = convertir_numerico(pct_2024))

# 5. Panel intercensal comunal (84 comunas y 19 prioritarias) ------------------
panel_comunal <- censo2024_hogares %>%
  inner_join(censo2017_hogares %>% select(cod_com, hogares_2017, unipersonal_2017, biparental_sin_hijos_2017), by = "cod_com") %>%
  inner_join(censo2017_viviendas %>% select(cod_com, casas_2017, deptos_2017, pct_multihogar_2017, tamano_medio_censo_2017), by = "cod_com") %>%
  inner_join(pob_ine_comunal %>% select(cod_com, pob_2017, pob_2024, pob_2026, pob_2031), by = "cod_com") %>%
  mutate(
    crec_hogares_abs = hogares_2024 - hogares_2017,
    crec_hogares_pct = if_else(hogares_2017 > 0, (hogares_2024 / hogares_2017 - 1) * 100, NA_real_),
    crec_pob_pct     = if_else(pob_2017 > 0, (pob_2024 / pob_2017 - 1) * 100, NA_real_),
    desacople_pct    = crec_hogares_pct - crec_pob_pct,
    r_pob_anual      = if_else(pob_2017 > 0 & pob_2024 > 0, (pob_2024 / pob_2017)^(1/7) - 1, NA_real_),
    delta_s_anual    = if_else(!is.na(tamano_medio_censo_2017) & !is.na(tamano_medio_2024),
                               (tamano_medio_2024 - tamano_medio_censo_2017) / 7, NA_real_)
  )

panel_eda <- panel_comunal %>% filter(comuna %in% comunas_estudio)
n_excluidas_nac <- nrow(censo2024_hogares) - nrow(panel_comunal)

# Dormitorios Censo 2024 en las 19 comunas prioritarias
dorm_19 <- censo2024_dorm %>%
  filter(cod_com %in% panel_eda$cod_com) %>%
  summarise(across(c(total_viv_dorm, dorm_0, dorm_1, dorm_2, dorm_3, dorm_4, dorm_5mas), ~ sum(.x, na.rm = TRUE)))
pct_dorm_0_2  <- (dorm_19$dorm_0 + dorm_19$dorm_1 + dorm_19$dorm_2) / dorm_19$total_viv_dorm * 100
pct_dorm_3mas <- (dorm_19$dorm_3 + dorm_19$dorm_4 + dorm_19$dorm_5mas) / dorm_19$total_viv_dorm * 100

# Resumenes de superficies y subsidios MINVU para texto inline
superficie_eda <- base_superficie %>%
  inner_join(panel_eda %>% select(cod_com), by = "cod_com") %>%
  filter(!is.na(tipo_vivienda))
sup_res_eda <- superficie_eda %>%
  group_by(tipo_vivienda) %>%
  summarise(
    n = n(), media_m2 = mean(superficie_m2), med_m2 = median(superficie_m2),
    min_m2 = min(superficie_m2), max_m2 = max(superficie_m2),
    media_pers = mean(personas_hogar), media_m2p = mean(m2_por_persona), med_m2p = median(m2_por_persona),
    .groups = "drop"
  )
sup_casa  <- sup_res_eda %>% filter(tipo_vivienda == "Casa")
sup_depto <- sup_res_eda %>% filter(tipo_vivienda == "Departamento")
sup_tramo <- superficie_eda %>%
  group_by(tipo_vivienda, tramo_superficie) %>%
  summarise(
    n = n(), media_m2 = mean(superficie_m2), media_pers = mean(personas_hogar),
    media_m2p = mean(m2_por_persona), .groups = "drop"
  )

sub_19_reg <- subsidios_minvu %>%
  inner_join(panel_eda %>% select(cod_com, reg_est = region), by = "cod_com") %>%
  group_by(reg_est, programa) %>%
  summarise(viv = sum(viviendas, na.rm = TRUE), .groups = "drop")
sub_maule_tot <- sum(sub_19_reg$viv[sub_19_reg$reg_est == "Maule"])
sub_ohig_tot  <- sum(sub_19_reg$viv[grepl("O'Higgins", sub_19_reg$reg_est)])
sub_nuble_tot <- sum(sub_19_reg$viv[sub_19_reg$reg_est == "Ñuble"])

# Validaciones de integridad del panel
stopifnot(
  nrow(panel_comunal) == 84,
  nrow(panel_eda) == 19,
  sum(is.na(panel_comunal$cod_com)) == 0,
  all(panel_comunal$hogares_2024 > 0)
)

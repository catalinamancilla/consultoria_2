# ==============================================================================
# 03_composicion_y_regla100.R
# Proyeccion de composicion de hogares por tamano al 2031 y Regla de las 100 viv.
# ==============================================================================

ruta_comp <- "Base_datos/proyeccion_composicion_hogares_2031.csv"
if (!file.exists(ruta_comp)) {
  stop("No se encuentra el archivo requerido: ", ruta_comp)
}

datos_comp_2031 <- readr::read_delim(ruta_comp, delim = ";", show_col_types = FALSE) %>%
  mutate(COMUNA = as.numeric(COMUNA), across(c(tam_17, tam_24, delta_tam, starts_with("p_")), as.numeric))

proyeccion_hogares_tamano_2031 <- proyeccion_mankiw_weil %>%
  select(
    region, comuna, cod_com, hogares_2024, hogares_2031_base, demanda_neta_y2,
    demanda_min_escenarios, demanda_max_escenarios
  ) %>%
  left_join(datos_comp_2031, by = c("cod_com" = "COMUNA")) %>%
  mutate(
    hogares_2031_entero = round(hogares_2031_base),
    hog_1p_2031_tend    = round(hogares_2031_entero * (p_1p_tend / 100)),
    hog_2p_2031_tend    = round(hogares_2031_entero * (p_2p_tend / 100)),
    hog_3mas_2031_tend  = as.integer(hogares_2031_entero - hog_1p_2031_tend - hog_2p_2031_tend)
  )

redondea_a_100 <- function(x) {
  base <- floor(x)
  faltantes <- 100 - sum(base)
  if (faltantes > 0) {
    idx <- order(x - base, decreasing = TRUE)[seq_len(faltantes)]
    base[idx] <- base[idx] + 1
  }
  base
}

regla_100_resultado <- proyeccion_hogares_tamano_2031 %>%
  mutate(
    unidades_17 = purrr::pmap(list(p_1p_est, p_2p_est, p_3mas_est), ~ redondea_a_100(c(..1, ..2, ..3))),
    u_1p_17     = purrr::map_dbl(unidades_17, ~ .x[1]),
    u_2p_17     = purrr::map_dbl(unidades_17, ~ .x[2]),
    u_3mas_17   = purrr::map_dbl(unidades_17, ~ .x[3]),
    unidades_31 = purrr::pmap(list(p_1p_tend, p_2p_tend, p_3mas_tend), ~ redondea_a_100(c(..1, ..2, ..3))),
    u_1p_31     = purrr::map_dbl(unidades_31, ~ .x[1]),
    u_2p_31     = purrr::map_dbl(unidades_31, ~ .x[2]),
    u_3mas_31   = purrr::map_dbl(unidades_31, ~ .x[3]),
    var_1p      = as.integer(u_1p_31 - u_1p_17),
    var_2p      = as.integer(u_2p_31 - u_2p_17),
    var_3mas    = as.integer(u_3mas_31 - u_3mas_17)
  )

# Validacion: todas las filas de la Regla 100 deben sumar exactamente 100
stopifnot(
  all(regla_100_resultado$u_1p_17 + regla_100_resultado$u_2p_17 + regla_100_resultado$u_3mas_17 == 100),
  all(regla_100_resultado$u_1p_31 + regla_100_resultado$u_2p_31 + regla_100_resultado$u_3mas_31 == 100)
)

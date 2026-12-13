# ==============================================================================
# 02_modelos_y_simulacion.R
# Modelo demografico Mankiw-Weil adaptado (Y2), simulacion Monte Carlo (seed 123)
# y modelos lineales generalizados de conteo MINVU (Y3) con validacion LOOCV
# ==============================================================================

# 6. Mankiw-Weil adaptado (Y2) -------------------------------------------------
tasas_formacion <- panel_eda %>%
  mutate(
    jefatura_2017       = if_else(pob_2017 > 0, hogares_2017 / pob_2017, NA_real_),
    jefatura_2024       = if_else(pob_2024 > 0, hogares_2024 / pob_2024, NA_real_),
    cambio_jefatura_pct = if_else(jefatura_2017 > 0, (jefatura_2024 / jefatura_2017 - 1) * 100, NA_real_),
    delta_jef_anual     = (jefatura_2024 - jefatura_2017) / 7
  )

proyeccion_mankiw_weil <- tasas_formacion %>%
  filter(
    !is.na(pob_2026), !is.na(pob_2031), !is.na(jefatura_2017), !is.na(jefatura_2024),
    pob_2026 > 0, pob_2031 > 0, jefatura_2017 >= 0, jefatura_2024 >= 0,
    jefatura_2017 <= 1, jefatura_2024 <= 1
  ) %>%
  mutate(
    hogares_2026_estable   = pob_2026 * jefatura_2024,
    hogares_2031_estable   = pob_2031 * jefatura_2024,
    demanda_estable        = hogares_2031_estable - hogares_2026_estable,

    jef_2026_base          = pmin(1, pmax(0, jefatura_2024 + 2 * delta_jef_anual)),
    jef_2031_base          = pmin(1, pmax(0, jefatura_2024 + 7 * delta_jef_anual)),
    hogares_2026_base      = pob_2026 * jef_2026_base,
    hogares_2031_base      = pob_2031 * jef_2031_base,
    demanda_base_y2        = hogares_2031_base - hogares_2026_base,
    crec_neto_26_31_pct    = 100 * demanda_base_y2 / hogares_2026_base,

    jef_2026_ampliado      = pmin(1, pmax(0, jefatura_2024 + 3 * delta_jef_anual)),
    jef_2031_ampliado      = pmin(1, pmax(0, jefatura_2024 + 10.5 * delta_jef_anual)),
    hogares_2026_ampliado  = pob_2026 * jef_2026_ampliado,
    hogares_2031_ampliado  = pob_2031 * jef_2031_ampliado,
    demanda_ampliada       = hogares_2031_ampliado - hogares_2026_ampliado,

    demanda_min_escenarios = pmin(demanda_estable, demanda_base_y2, demanda_ampliada),
    demanda_max_escenarios = pmax(demanda_estable, demanda_base_y2, demanda_ampliada),
    demanda_neta_y2        = demanda_base_y2,
    hogares_2031_efectivo  = hogares_2031_base
  )

proyecciones_anuales <- tidyr::crossing(proyeccion_mankiw_weil, anio = 2026:2031) %>%
  mutate(
    poblacion_estimada    = pob_2026 + (pob_2031 - pob_2026) * (anio - 2026) / 5,
    tasa_estable          = jefatura_2024,
    tasa_tendencial       = pmin(1, pmax(0, jefatura_2024 + (anio - 2024) * delta_jef_anual)),
    tasa_ampliada         = pmin(1, pmax(0, jefatura_2024 + 1.5 * (anio - 2024) * delta_jef_anual)),
    hogares_estable       = poblacion_estimada * tasa_estable,
    hogares_tendencial    = poblacion_estimada * tasa_tendencial,
    hogares_ampliado      = poblacion_estimada * tasa_ampliada,
    minimo_escenarios     = pmin(hogares_estable, hogares_tendencial, hogares_ampliado),
    maximo_escenarios     = pmax(hogares_estable, hogares_tendencial, hogares_ampliado),
    amplitud              = maximo_escenarios - minimo_escenarios,
    amplitud_relativa_pct = if_else(hogares_tendencial > 0, 100 * amplitud / hogares_tendencial, NA_real_)
  ) %>%
  group_by(comuna) %>%
  mutate(incremento_acumulado_tendencial = hogares_tendencial - hogares_tendencial[anio == 2026]) %>%
  ungroup()

# 7. Simulacion Monte Carlo exploratoria por trayectoria (seed 123, 5000 replicas)
set.seed(123)
n_sim <- 5000
simulaciones_y2 <- proyeccion_mankiw_weil %>%
  select(region, comuna, pob_2026, pob_2031, jefatura_2024, delta_jef_anual) %>%
  tidyr::crossing(simulacion = seq_len(n_sim)) %>%
  mutate(
    sd_tendencia       = pmax(abs(delta_jef_anual) * 0.50, 0.002),
    tendencia_simulada = rnorm(n = dplyr::n(), mean = delta_jef_anual, sd = sd_tendencia)
  ) %>%
  tidyr::crossing(anio = 2027:2031) %>%
  mutate(
    poblacion         = pob_2026 + (pob_2031 - pob_2026) * (anio - 2026) / 5,
    tasa_simulada     = pmin(1, pmax(0, jefatura_2024 + (anio - 2024) * tendencia_simulada)),
    hogares_simulados = poblacion * tasa_simulada
  )

incertidumbre_y2 <- simulaciones_y2 %>%
  group_by(region, comuna, anio) %>%
  summarise(
    Media           = mean(hogares_simulados),
    SD_MC           = sd(hogares_simulados),
    EE_MC           = SD_MC / sqrt(n_sim),
    Mediana         = median(hogares_simulados),
    Limite_inferior = as.numeric(quantile(hogares_simulados, 0.025)),
    Limite_superior = as.numeric(quantile(hogares_simulados, 0.975)),
    .groups = "drop"
  )

# 8. GLM Binomial Negativo vs Poisson y validacion LOOCV (Y3) ------------------
datos_glm <- subsidios_minvu %>%
  filter(cod_com %in% panel_comunal$cod_com) %>%
  group_by(cod_com) %>%
  summarise(viviendas_subsidio = sum(viviendas, na.rm = TRUE), .groups = "drop") %>%
  inner_join(panel_comunal %>% select(cod_com, region, comuna, hogares_2024, tamano_medio_2024), by = "cod_com") %>%
  inner_join(censo2024_hac %>% select(cod_com, pct_hacinamiento), by = "cod_com") %>%
  filter(
    is.finite(viviendas_subsidio), is.finite(hogares_2024),
    is.finite(pct_hacinamiento), is.finite(tamano_medio_2024),
    viviendas_subsidio >= 0, hogares_2024 > 0
  )

formula_glm     <- viviendas_subsidio ~ pct_hacinamiento + tamano_medio_2024 + offset(log(hogares_2024))
formula_glm_red <- viviendas_subsidio ~ tamano_medio_2024 + offset(log(hogares_2024))
mod_poisson <- glm(formula_glm, family = poisson(link = "log"), data = datos_glm)
mod_nb      <- MASS::glm.nb(formula_glm, data = datos_glm)
mod_nb_red  <- MASS::glm.nb(formula_glm_red, data = datos_glm)

disp_poisson <- sum(residuals(mod_poisson, type = "pearson")^2) / df.residual(mod_poisson)
disp_nb      <- sum(residuals(mod_nb, type = "pearson")^2) / df.residual(mod_nb)
disp_nb_red  <- sum(residuals(mod_nb_red, type = "pearson")^2) / df.residual(mod_nb_red)
vif_glm      <- 1 / (1 - cor(datos_glm$pct_hacinamiento, datos_glm$tamano_medio_2024)^2)
cook_nb      <- cooks.distance(mod_nb)
max_cook_nb  <- max(cook_nb)
dev_res_nb   <- residuals(mod_nb, type = "deviance")
fitted_nb    <- fitted(mod_nb)

# Validacion cruzada dejando una comuna fuera (LOOCV deterministico)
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
rmse_base <- rmse_fn(datos_glm$viviendas_subsidio, pred_base)
rmse_nb   <- rmse_fn(datos_glm$viviendas_subsidio, pred_nb)
rmse_red  <- rmse_fn(datos_glm$viviendas_subsidio, pred_nb_red)
mae_base  <- mae_fn(datos_glm$viviendas_subsidio, pred_base)
mae_nb    <- mae_fn(datos_glm$viviendas_subsidio, pred_nb)
mae_red   <- mae_fn(datos_glm$viviendas_subsidio, pred_nb_red)
mae_tasa_base <- mae_fn(1000 * datos_glm$viviendas_subsidio / datos_glm$hogares_2024, 1000 * pred_base / datos_glm$hogares_2024)
mae_tasa_nb   <- mae_fn(1000 * datos_glm$viviendas_subsidio / datos_glm$hogares_2024, 1000 * pred_nb / datos_glm$hogares_2024)
mae_tasa_red  <- mae_fn(1000 * datos_glm$viviendas_subsidio / datos_glm$hogares_2024, 1000 * pred_nb_red / datos_glm$hogares_2024)

# Objetos auxiliares inline para el informe
sum_nb     <- summary(mod_nb)$coefficients
ci_nb_prof <- suppressMessages(confint(mod_nb))
irr_nb     <- exp(coef(mod_nb))
sum_nb_red <- summary(mod_nb_red)$coefficients

# Validaciones de modelamiento
stopifnot(
  nrow(proyeccion_mankiw_weil) == 19,
  nrow(datos_glm) == 26,
  all(incertidumbre_y2$Limite_inferior <= incertidumbre_y2$Mediana),
  all(incertidumbre_y2$Mediana <= incertidumbre_y2$Limite_superior)
)

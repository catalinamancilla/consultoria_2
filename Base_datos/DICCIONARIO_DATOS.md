# Diccionario de Datos y Nota Ética (`Base_datos/`)

Este directorio contiene exclusivamente **fuentes oficiales públicas chilenas y compilaciones referenciales derivadas**, en cumplimiento estricto de los acuerdos de confidencialidad y ética del estudio (sin datos comerciales internos, sin registros de clientes y sin identificadores personales).

---

## 1. Inventario de archivos en `Base_datos/`

| Archivo | Formato | Fuente original | Uso principal |
| :--- | :--- | :--- | :--- |
| `V1_Viviendas-y-hogares-censados.xlsx` | Excel (`.xlsx`, hoja `6`) | Censo 2024 (INE) | Hogares censados y tamaño medio del hogar por comuna (2024). |
| `V3_N-de-dormitorios-hacinamiento-y-viv-con-mas-de-un-hogar.xlsx` | Excel (`.xlsx`, hojas `2`, `4`, `6`) | Censo 2024 (INE) | Dormitorios por vivienda (`dorm_0` a `dorm_5mas`), hacinamiento (`X2`) y allegamiento externo. |
| `censo2017_hogares_comunal.csv` | CSV (`;` delimitado) | Censo 2017 (INE) | Total de hogares 2017, hogares unipersonales y biparentales sin hijos por comuna. |
| `censo2017_viviendas_comunal.csv` | CSV (`;` delimitado) | Censo 2017 (INE) | Casas, departamentos, porcentaje multihogar y tamaño medio comunal (2017). |
| `censo2017_hogares_regiones.csv.gz` | CSV comprimido (`.csv.gz`, `;`) | Censo 2017 (INE) | Microdatos de hogares (O'Higgins, Maule y Ñuble) para clasificación familiar (`TIPO_HOGAR`, códigos 1–7). |
| `censo2017_viviendas_regiones.csv.gz` | CSV comprimido (`.csv.gz`, `;`) | Censo 2017 (INE) | Microdatos regionales de viviendas del Censo 2017 (respaldo censal). |
| `estimaciones-y-proyecciones-2002-2035-comunas.csv` | CSV (`,`, `latin1`) | Proyecciones INE | Población comunal por edad simple y año (2017, 2024, 2026 y 2031). |
| `DS49_DS19_viviendas.csv` | CSV (`,`) | Compilación referencial MINVU | Conteo acumulado de viviendas vinculadas a programas DS19, DS49 y DS1 ($Y_3$). |
| `base_superficie_viviendas.csv` | CSV (`,`) | Compilación referencial | Superficie útil (`m²`), personas por hogar y `m²/persona` para casas y departamentos. |
| `defunciones_regionales.csv` | CSV (`,`) | DEIS (MINSAL) | Defunciones regionales 2017–2024 para contextualización demográfica senior. |
| `Vivienda_Casen_2024.xlsx` | Excel (`.xlsx`, hojas `234`, `256`) | CASEN 2024 (MDSF) | Gasto en vivienda (pesos/UF) y porcentaje de hogares con vivienda no asequible por región. |
| `proyeccion_composicion_hogares_2031.csv` | CSV (`;` delimitado) | Elaboración censal | Participación observada 2017 y escenarios proyectados al 2031 por tamaño de hogar (`1P`, `2P`, `3+P`). |

---

## 2. Diccionario de variables principales del panel y modelamiento

| Variable | Descripción | Unidad / Tipo | Fuente | Rol en el estudio |
| :--- | :--- | :--- | :--- | :--- |
| `cod_com` | Código único territorial INE de la comuna. | Entero (5 dígitos) | Todas | Llave primaria de integración comunal. |
| `cod_reg` / `region` | Código y nombre de la región (O'Higgins, Maule, Ñuble). | Entero / Texto | INE | Agrupación territorial. |
| `hogares_2017` / `hogares_2024` | Cantidad de hogares particulares censados en 2017 y 2024. | Conteo (hogares) | Censos 2017 / 2024 | Línea base $Y_2$ y offset `log(hogares_2024)`. |
| `pob_2017`, `pob_2024`, `pob_2026`, `pob_2031` | Población comunal observada/proyectada en año $t$. | Conteo (personas) | Proyecciones INE | Exposición demográfica $P(c, t)$ en Mankiw–Weil. |
| `tamano_medio_censo_2017` / `tamano_medio_2024` ($s_{c,t}$) | Promedio de personas por hogar en comuna $c$. | Personas/hogar | Censos 2017 / 2024 | Desacople, descomposición aditiva y covariable $X_3$ en MLG. |
| `jefatura_2017` / `jefatura_2024` ($j_{c,t}$) | Tasa agregada de hogares por habitante ($H_{c,t} / P_{c,t}$). | Proporción $[0, 1]$ | Derivada (Censo/INE) | Parámetro de proyección demográfica ($Y_2$). |
| `pct_hacinamiento` ($X_2$) | Porcentaje de viviendas con hacinamiento medio o crítico. | Porcentaje $(0\text{–}100)$ | Censo 2024 (`V3` hoja `4`) | Covariable $X_2$ en MLG. |
| `pct_allegamiento_externo` | Porcentaje de viviendas particulares con 2 o más hogares residentes. | Porcentaje $(0\text{–}100)$ | Censo 2017 / 2024 (`V3` hoja `6`) | Diagnóstico exploratorio de habitabilidad. |
| `dorm_0` .. `dorm_5mas` | Cantidad de viviendas ocupadas según número de dormitorios. | Conteo (viviendas) | Censo 2024 (`V3` hoja `2`) | Diagnóstico del parque físico actual. |
| `viviendas_subsidio` ($Y_3$) | Viviendas acumuladas registradas en programas DS19, DS49 y DS1. | Conteo (viviendas) | `DS49_DS19_viviendas.csv` | Variable respuesta $Y_3$ (MLG conteo y LOOCV). |
| `superficie_m2` / `m2_por_persona` | Superficie útil construida y metraje disponible por residente. | $\text{m}^2$ y $\text{m}^2/\text{persona}$ | `base_superficie_viviendas.csv` | Referencia física y umbral de densidad espacial (`< 15 m²/persona`). |
| `p_1p_*`, `p_2p_*`, `p_3mas_*` | Participación de hogares de 1, 2 y 3+ personas (observada 2017 y escenarios 2031). | Porcentaje (suma 100) | `proyeccion_composicion_hogares_2031.csv` | Regla de las 100 viviendas. |

---

## 3. Reglas de depuración y confidencialidad aplicadas

* **Corrección explícita de códigos comunales (`cod_com`):** en `DS49_DS19_viviendas.csv` se recodificó `San Clemente` (`7108 -> 7109`) y `Teno` (`7306 -> 7308`); en `base_superficie_viviendas.csv` se recodificó `San Clemente` (`7108 -> 7109`). Esto permite un emparejamiento exacto contra el maestro INE de 84 comunas.
* **Cobertura del panel:** la integración de Censo 2024, Censo 2017 y Proyecciones INE conserva exactamente las **84 comunas** de las regiones de O'Higgins, Maule y Ñuble, con foco estratégico en **19 comunas prioritarias**.
* **Confidencialidad y ética:** no se publican datos comerciales de la empresa ($Y_5\text{–}Y_9$), precios internos, clientes ni registros con datos personales. Las bases compiladas (`DS49_DS19_viviendas.csv` y `base_superficie_viviendas.csv`) son referencias agregadas de alcance exploratorio para el estudio.

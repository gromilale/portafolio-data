# Análisis de Transacciones Bancarias (Python + T-SQL)

## Pregunta guía
**¿En qué tipos de comercio y horarios se concentran los montos pequeños y grandes, y qué operaciones resultan atípicas?**

---

## 1. Descripción del dataset y alcance
- **Fuente:** Dataset público de transacciones bancarias con tarjeta (Kaggle: `fraudTrain.csv` y `fraudTest.csv`).
- **Volumen:** **1,852,394** transacciones limpias (0 registros duplicados).
- **Periodo analizado:** 1 de enero de 2019 al 31 de diciembre de 2020 (24 meses completos).
- **Herramientas:** Python (`pandas`, `matplotlib`), SQL Server / T-SQL (SSMS), Git y GitHub.

---

## 2. Estructura del proyecto
```text
01-transacciones-bancarias/
├── README.md
├── notebooks/
│   └── 01_eda_limpieza.ipynb        # Limpieza, transformación, merge y 3 gráficos
├── sql/
│   └── 02_consultas_negocio.sql     # 8 consultas de negocio (CTEs y window functions)
└── images/                          # Gráficos exportados desde matplotlib (.png)
```
*(Nota: la carpeta `data/` con los archivos CSV crudos y procesados se mantiene local y excluida mediante `.gitignore`.)*

---

## 3. Decisiones clave de limpieza y transformación (Python)
1. **Estandarización de estructura y tipos:** se eliminó la columna residual `Unnamed: 0`, se limpió el prefijo `fraud_` en `merchant` y se convirtieron `trans_date_trans_time` y `dob` a formato `datetime64`.
2. **Tratamiento de valores atípicos (*outliers*):** mediante el método IQR se estableció el umbral superior en **$193.29**, identificando **95,054 operaciones atípicas (5.13%)**. Se conservaron todos los registros creando la columna bandera `es_atipico`, ya que los montos extremos corresponden a operaciones válidas de ticket alto y son parte central del análisis.
3. **Ingeniería de variables:** se extrajeron `anio`, `mes`, `dia_semana`, `hora` y `franja_horaria`, y se segmentó `amt` en cuatro rangos consistentes con los cuartiles y el umbral IQR: **Pequeño** (≤$10), **Mediano** ($10–$100), **Grande** ($100–$193.29) y **Atípico** (>$193.29).
4. **Cruce con catálogo auxiliar (`merge`):** se construyó una tabla catálogo para separar el rubro en español (`rubro_es`, 11 rubros) del canal (`Presencial`, `Online`, `General`), validando **0 valores nulos** tras el `left join`.

---

## 4. Principales hallazgos

### A. Análisis exploratorio en Python (`01_eda_limpieza.ipynb`)
- **Rubros líderes y foco de atípicos:** al unificar canales (`_pos` y `_net`), **Compras / Retail** (305,785 ops; $25.25M), **Supermercado** (241,069 ops; $24.03M) y **Varios** (204,883 ops) lideran el volumen y concentran el **70.5%** de todas las transacciones atípicas del banco (67,043 de 95,054).
- **Perfiles de gasto opuestos:**
  - **Viajes** registra el menor volumen (57,956 ops), pero la **mayor tasa de atípicos (13%)** y la brecha más amplia entre mediana ($6.24) y media ($111.77): el 97.7% de sus compras cae en los extremos (Pequeño o Atípico).
  - **Supermercado** lidera las operaciones de rango **Grande** (81,111 ops) y presenta la mediana más alta del banco ($91.71).
  - **Gasolina y transporte** es el rubro más estable y predecible: **0 operaciones atípicas** (mediana $62.86 vs. media $63.48).
- **Canal Presencial vs. Online:** entre los rubros con canal identificado, **Presencial** concentra mayor volumen (456,883 ops), ticket promedio ($89.40) y tasa de atípicos (10%). **Online** (294,854 ops) muestra la mayor asimetría interna (media $77.55 vs. mediana $23.35).
- **Patrón horario:** las operaciones **Grandes** se mantienen estables a lo largo del día (~59k–61k por franja), mientras que las compras **Pequeñas** más que se duplican en **Tarde** (168,215) y **Noche** (167,930) frente a Madrugada y Mañana (~72k). Esto explica que Madrugada y Mañana dupliquen la mediana (~$61 vs. ~$34) y tengan mayor *tasa* de atípicos (~6%), aunque **Noche** (28,502) y **Tarde** (24,744) acumulen el mayor *volumen* absoluto de atípicos.

### B. Consultas de negocio en T-SQL (`02_consultas_negocio.sql`)
Se resolvieron 8 preguntas de negocio utilizando **CTEs (`WITH`)** y **funciones de ventana (`RANK`, `ROW_NUMBER`, `SUM() OVER`, `LAG`)**:
- **Top comercios por rubro:** los comercios individuales con mayor facturación de todo el banco pertenecen al rubro **Supermercado** (`Pacocha-O'Reilly` con $424.1k, `Murray-Smitham` con $422.7k y `Goodwin-Nitzsche` con $422.2k).
- **Montos máximos vs. fraude:** las 5 transacciones más altas de 2019 (hasta **$28,948.90**) y de 2020 (hasta **$27,119.77**) tienen `is_fraud = 0`, confirmando que los picos máximos del dataset corresponden a consumo legítimo de ticket alto.
- **Estacionalidad mensual:** en ambos años **diciembre prácticamente duplica** el volumen de noviembre ($9.92M en dic-2019 y $9.60M en dic-2020), cerrando con facturaciones anuales casi idénticas (~$64.98M en 2019 vs. ~$64.80M en 2020).
- **Concentración geográfica (Pareto por estado):** **Texas (7.36%)**, **Nueva York (6.58%)** y **Pensilvania (6.32%)** concentran el **20.26%** del dinero movido (1 de cada 5 dólares). La distribución es moderada y no un Pareto 80/20 extremo: se necesitan **13 estados** para superar el 50% del volumen y **27–28 estados** para alcanzar el ~80%.

---

## 5. Visualizaciones
![Distribución de montos por rubro](images/01_boxplot_montos_por_rubro.png)
![Atípicos por rubro: volumen vs tasa](images/02_atipicos_por_rubro.png)
![Comportamiento de montos por franja horaria](images/03_montos_por_franja_horaria.png)

---

## 6. Próximos pasos
Este dataset limpio sirve como insumo directo para el **Proyecto 2 (Dashboard ejecutivo en Power BI + Power Automate)**, donde se construirá un modelo estrella con tabla calendario, medidas DAX intermedias validadas contra estas consultas SQL y alertas automatizadas.

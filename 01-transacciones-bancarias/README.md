# Proyecto 1: Análisis de transacciones bancarias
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

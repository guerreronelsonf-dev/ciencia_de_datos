# ciencia_de_datos

Repositorio organizado con el material práctico de **Ciencia de Datos (Especialización en IA)**.

- 🌐 **Página principal (GitHub Pages)**: https://guerreronelsonf-dev.github.io/ciencia_de_datos/

## Estructura del repositorio

```text
ciencia_de_datos/
├── index.html                               # Página principal para GitHub Pages
├── README.md                                # Documentación del repositorio
├── .gitignore
├── notebooks/
│   └── clase_01_carga_y_limpieza.ipynb      # Notebook de la Clase 1 (Pandas, EDA y limpieza)
├── data/
│   └── dataset_clase_1.csv                  # Dataset sociodemográfico (30 registros, 12 variables)
└── docs/
    └── taller_02_consumo_energetico.pdf     # Guía del Taller II (Optimización del consumo energético)
```

## Contenido

1. **Clase 1 — Carga y Limpieza de Datos** ([`notebooks/clase_01_carga_y_limpieza.ipynb`](notebooks/clase_01_carga_y_limpieza.ipynb))
   - Exploración inicial de datos (`info`, `describe`, `value_counts`).
   - Detección de nulos, registros duplicados, errores lógicos y valores atípicos (IQR).
   - Estandarización de variables categóricas y normalización numérica (Z-score y Min-Max).
2. **Dataset Clase 1** ([`data/dataset_clase_1.csv`](data/dataset_clase_1.csv))
   - Datos sociodemográficos de 30 registros con casos intencionales de limpieza (nulos, duplicados, formatos mixtos, ingresos negativos y edad atípica).
3. **Taller II — Preparación de datos y Optimización del Consumo Energético** ([`docs/taller_02_consumo_energetico.pdf`](docs/taller_02_consumo_energetico.pdf))
   - Metodología en 4 fases aplicada a sedes UPTC (énfasis en sede Duitama): carga, limpieza, análisis exploratorio (EDA) y preparación de *features* para modelos de predicción.

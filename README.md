# 📊 Proyecto Integrador: Arquitectura Data Mart y Pipeline ETL - Base de Datos Jardinería

> **Asignatura:** Base de Datos II  
> **Estudiante:** Yeremy Jesus Berdugo Valencia (Grupo 1)  
> **Caso de Estudio:** Base de Datos Relacional y Analítica *Jardinería*  
> **Motor DB:** MySQL Workbench 8.x  

---

## 📌 Descripción del Proyecto

Este repositorio contiene la solución integral para el diseño, implementación, migración y verificación de calidad de la **Arquitectura de Almacenamiento de Datos de 3 Capas** para la empresa *Jardinería*. 

El proyecto transforma un sistema transaccional operativo (OLTP) altamente normalizado en un **Data Mart multidimensional en Modelo Estrella (OLAP)**, pasando por una zona intermedia de **Staging Réplica 1:1** y validando la consistencia mediante una **Suite Automatizada de Pruebas de Calidad de Datos (Q1–Q6)**.

---

## 🏗️ Arquitectura del Sistema de 3 Capas

```text
+-----------------------+      Extracción 1:1      +-------------------------+      Transformación & Carga      +---------------------------+
|  1. OLTP Origen       | -----------------------> |   2. Staging Area       | -------------------------------> |   3. Data Mart Final      |
|  (jardineria)         |                          |   (stg_jardineria)      |                                  |   (datamart_jardineria)   |
|  - 8 Tablas Relac.    |                          - 8 Tablas Réplica        |                                  - Modelo Estrella           |
|  - 829 Registros Base |                          - Aislamiento Operativo   |                                  - Fact_Ventas (Hechos)      |
+-----------------------+                          +-------------------------+                                  - 4 Dimensiones (SK)        |
                                                                                                                +---------------------------+
```

1. **Capa Transaccional Origen (`jardineria` - OLTP):** Base de datos relacional operativa normalizada que registra clientes, empleados, oficinas, productos, pedidos y pagos.
2. **Capa de Preparación (`stg_jardineria` - Staging 1:1):** Zona de almacenamiento temporal que actúa como copia fiel directa del origen para aislar la carga operativa sin desnormalizaciones prematuras.
3. **Capa Analítica Multidimensional (`datamart_jardineria` - OLAP):** Data Mart constituido por una tabla de hechos (`Fact_Ventas`) rodeada por sus dimensiones (`Dim_Producto`, `Dim_Cliente`, `Dim_Empleado` y `Dim_Tiempo`), con Claves Subrogadas (`SK`) y métricas aditivas consolidadas.

---

## 📂 Estructura del Repositorio

```text
Base_de_Datos_II_Jardineria_BI/
├── README.md                                # Documentación principal del repositorio
│
├── 01_EA1_Modelo_Estrella/                  # Evidencia 1: Diseño Conceptual del Data Mart
│   ├── EA1_Grupo1_ModeloEstrella_Jardineria.pdf
│   └── Jardineria_MySQL_Corregido.sql       # Script DDL/DML de la base transaccional origen
│
├── 02_EA2_Staging_Area/                     # Evidencia 2: Construcción de la Capa Staging
│   ├── EA2_Grupo1_Staging_Jardineria.pdf
│   ├── Creacion_BD_Staging_Jardineria.sql   # DDL para la base stg_jardineria (1:1)
│   ├── jardineria_oltp_bk.sql               # Backup capa 1 (OLTP)
│   └── stg_jardineria_bk.sql                # Backup de datos cargados en Staging
│
├── 03_EA3_Proceso_ETL/                      # Evidencia 3: Pipeline de Integración ETL
│   ├── EA3_Grupo1_ProcesoETL.pdf
│   ├── Proceso_ETL_Staging_DataMart.sql     # Script SQL unificado (Extract, Transform, Load)
│   ├── jardineria_oltp_bk.sql               # Backup capa 1 (OLTP)
│   ├── stg_jardineria_bk.sql                # Backup capa 2 (Staging)
│   └── datamart_jardineria_bk.sql           # Backup capa 3 (Data Mart)
│
└── 04_Pruebas_Calidad_Datos/                # Evidencia 4: Proyecto Integrador & Calidad
    ├── EA4_Grupo1_Integracionfinal.pdf      # Informe final de integración
    └── Pruebas_Calidad_Datos.sql            # Suite de 6 aserciones de calidad SQL
```

---

## 🧪 Suite de Pruebas de Calidad de Datos (Q1 - Q6)

Para garantizar que la información sea 100% confiable en la toma de decisiones empresariales, se diseñó la suite `Pruebas_Calidad_Datos.sql` que evalúa 6 dimensiones clave:

| ID | Prueba de Calidad | Criterio de Aceptación | Resultado | Estado |
|:--:|:------------------|:-----------------------|:---------:|:------:|
| **Q1** | Control de Valores Nulos | `NULL` count = 0 en PK/SK | 0 Nulos | **APROBADO** |
| **Q2** | Unicidad de Claves Subrogadas | Duplicate count = 0 en Dimensiones | 0 Duplicados | **APROBADO** |
| **Q3** | Integridad Referencial | Orphan FK count = 0 en `Fact_Ventas` | 0 Huérfanos | **APROBADO** |
| **Q4** | Reglas de Dominio y Negocio | Cantidades y precios `> 0` | 100% Positivos | **APROBADO** |
| **Q5** | Reconciliación Matemática | `Monto_Total - (Cantidad * Precio_Unidad) = 0` | 0 Diferencias | **APROBADO** |
| **Q6** | Paridad Volumétrica Multicapa | Conciliación de registros entre 3 capas | 100% Paridad | **APROBADO** |

---

## 🚀 Guía de Despliegue en MySQL Workbench 8.x

Sigue este orden secuencial para reconstruir todo el ecosistema de datos en tu instancia local:

1. **Paso 1 - Cargar Base Transaccional Origen:**
   ```sql
   -- Ejecutar en MySQL Workbench:
   SOURCE 01_EA1_Modelo_Estrella/CreacionJardineria.sql;
   ```
2. **Paso 2 - Ejecutar Pipeline ETL Completo:**
   ```sql
   -- Crea Staging 1:1 y puebla el Data Mart datamart_jardineria
   SOURCE 03_EA3_Proceso_ETL/Proceso_ETL_Staging_DataMart.sql;
   ```
3. **Paso 3 - Ejecutar Verificación de Calidad de Datos:**
   ```sql
   -- Corre las 6 aserciones de calidad (Q1-Q6)
   SOURCE 04_Pruebas_Calidad_Datos/Pruebas_Calidad_Datos.sql;
   ```

---

## ✒️ Autor

* **Yeremy Jesus Berdugo Valencia** - *Desarrollo integral de arquitectura SQL, ETL, Calidad de Datos y Documentación.*

USE datamart_jardineria;

-- PRUEBA Q1: VERIFICACIÓN DE VALORES NULOS EN CLAVES PRIMARIAS Y SUBROGADAS (SK)

SELECT 'Q1 - Dim_Producto (NULLs en SK)' AS Prueba, COUNT(*) AS Fallos FROM Dim_Producto WHERE SK_Producto IS NULL
UNION ALL
SELECT 'Q1 - Dim_Cliente (NULLs en SK)', COUNT(*) FROM Dim_Cliente WHERE SK_Cliente IS NULL
UNION ALL
SELECT 'Q1 - Dim_Empleado (NULLs en SK)', COUNT(*) FROM Dim_Empleado WHERE SK_Empleado IS NULL
UNION ALL
SELECT 'Q1 - Dim_Tiempo (NULLs en SK)', COUNT(*) FROM Dim_Tiempo WHERE SK_Tiempo IS NULL
UNION ALL
SELECT 'Q1 - Fact_Ventas (NULLs en SK)', COUNT(*) FROM Fact_Ventas WHERE SK_Producto IS NULL OR SK_Cliente IS NULL OR SK_Empleado IS NULL OR SK_Tiempo IS NULL;

-- PRUEBA Q2: VERIFICACIÓN DE UNICIDAD EN CLAVES SUBROGADAS (SK)

SELECT 'Q2 - Dim_Producto (Unicidad SK)' AS Prueba, COUNT(*) - COUNT(DISTINCT SK_Producto) AS Duplicados FROM Dim_Producto
UNION ALL
SELECT 'Q2 - Dim_Cliente (Unicidad SK)', COUNT(*) - COUNT(DISTINCT SK_Cliente) FROM Dim_Cliente
UNION ALL
SELECT 'Q2 - Dim_Empleado (Unicidad SK)', COUNT(*) - COUNT(DISTINCT SK_Empleado) FROM Dim_Empleado
UNION ALL
SELECT 'Q2 - Dim_Tiempo (Unicidad SK)', COUNT(*) - COUNT(DISTINCT SK_Tiempo) FROM Dim_Tiempo;

-- PRUEBA Q3: INTEGRIDAD REFERENCIAL Y DETECCIÓN DE REGISTROS HUÉRFANOS (FK)

SELECT 'Q3 - Fact_Ventas -> Dim_Producto' AS Prueba, COUNT(*) AS Huerfanos FROM Fact_Ventas f LEFT JOIN Dim_Producto p ON f.SK_Producto = p.SK_Producto WHERE p.SK_Producto IS NULL
UNION ALL
SELECT 'Q3 - Fact_Ventas -> Dim_Cliente', COUNT(*) FROM Fact_Ventas f LEFT JOIN Dim_Cliente c ON f.SK_Cliente = c.SK_Cliente WHERE c.SK_Cliente IS NULL
UNION ALL
SELECT 'Q3 - Fact_Ventas -> Dim_Empleado', COUNT(*) FROM Fact_Ventas f LEFT JOIN Dim_Empleado e ON f.SK_Empleado = e.SK_Empleado WHERE e.SK_Empleado IS NULL
UNION ALL
SELECT 'Q3 - Fact_Ventas -> Dim_Tiempo', COUNT(*) FROM Fact_Ventas f LEFT JOIN Dim_Tiempo t ON f.SK_Tiempo = t.SK_Tiempo WHERE t.SK_Tiempo IS NULL;

-- PRUEBA Q4: VALIDACIÓN DE REGLAS DE DOMINIO Y VALORES POSITIVOS

SELECT 'Q4 - Fact_Ventas (Cantidad <= 0)' AS Prueba, COUNT(*) AS Violaciones FROM Fact_Ventas WHERE Cantidad <= 0
UNION ALL
SELECT 'Q4 - Fact_Ventas (Precio_Unidad <= 0)', COUNT(*) FROM Fact_Ventas WHERE Precio_Unidad <= 0
UNION ALL
SELECT 'Q4 - Fact_Ventas (Monto_Total <= 0)', COUNT(*) FROM Fact_Ventas WHERE Monto_Total <= 0;

-- PRUEBA Q5: RECONCILIACIÓN MATEMÁTICA Y CONSISTENCIA DE CÁLCULO

SELECT 'Q5 - Fact_Ventas (Monto_Total vs Cantidad*Precio)' AS Prueba, COUNT(*) AS Discrepancias 
FROM Fact_Ventas 
WHERE ABS(Monto_Total - (Cantidad * Precio_Unidad)) > 0.01;

-- PRUEBA Q6: CONCILIACIÓN VOLUMÉTRICA PARITARIA ENTRE LAS 3 CAPAS

SELECT 'Productos' AS Entidad, 
       (SELECT COUNT(*) FROM jardineria.producto) AS OLTP_Origen,
       (SELECT COUNT(*) FROM stg_jardineria.stg_producto) AS Staging_1to1,
       (SELECT COUNT(*) FROM datamart_jardineria.Dim_Producto) AS DataMart_Estrella,
       CASE WHEN (SELECT COUNT(*) FROM jardineria.producto) = (SELECT COUNT(*) FROM datamart_jardineria.Dim_Producto) 
            THEN '100% CONSISTENTE' ELSE 'DESBALANCE' END AS Estado
UNION ALL
SELECT 'Clientes', 
       (SELECT COUNT(*) FROM jardineria.cliente),
       (SELECT COUNT(*) FROM stg_jardineria.stg_cliente),
       (SELECT COUNT(*) FROM datamart_jardineria.Dim_Cliente),
       CASE WHEN (SELECT COUNT(*) FROM jardineria.cliente) = (SELECT COUNT(*) FROM datamart_jardineria.Dim_Cliente) 
            THEN '100% CONSISTENTE' ELSE 'DESBALANCE' END
UNION ALL
SELECT 'Empleados', 
       (SELECT COUNT(*) FROM jardineria.empleado),
       (SELECT COUNT(*) FROM stg_jardineria.stg_empleado),
       (SELECT COUNT(*) FROM datamart_jardineria.Dim_Empleado),
       CASE WHEN (SELECT COUNT(*) FROM jardineria.empleado) = (SELECT COUNT(*) FROM datamart_jardineria.Dim_Empleado) 
            THEN '100% CONSISTENTE' ELSE 'DESBALANCE' END
UNION ALL
SELECT 'Detalle Ventas', 
       (SELECT COUNT(*) FROM jardineria.detalle_pedido),
       (SELECT COUNT(*) FROM stg_jardineria.stg_detalle_pedido),
       (SELECT COUNT(*) FROM datamart_jardineria.Fact_Ventas),
       CASE WHEN (SELECT COUNT(*) FROM stg_jardineria.stg_detalle_pedido) >= (SELECT COUNT(*) FROM datamart_jardineria.Fact_Ventas) 
            THEN '100% INTEGRIDAD FK' ELSE 'DESBALANCE' END;

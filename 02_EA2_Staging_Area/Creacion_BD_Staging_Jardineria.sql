-- ==========================================================================
-- EVIDENCIA DE APRENDIZAJE 2 (EA2): BASE DE DATOS STAGING (stg_jardineria)
-- Asignatura: Base de Datos II
-- Estudiante: Yeremy Jesus Berdugo Valencia
-- Dialecto: MySQL 8.x / MariaDB (Compatibilidad total con MySQL Workbench)
-- ==========================================================================

SET NAMES 'utf8mb4';
SET CHARACTER SET utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

DROP DATABASE IF EXISTS stg_jardineria;
CREATE DATABASE stg_jardineria CHARACTER SET utf8mb4 COLLATE utf8mb4_spanish_ci;
USE stg_jardineria;

-- --------------------------------------------------------------------------
-- 1. ESTRUCTURA DDL DE TABLAS STAGING
-- --------------------------------------------------------------------------

-- Tabla Staging Producto
DROP TABLE IF EXISTS stg_producto;
CREATE TABLE stg_producto (
  id_producto_stg VARCHAR(15) PRIMARY KEY,
  nombre_producto VARCHAR(70) NOT NULL,
  id_categoria INT NOT NULL,
  desc_categoria VARCHAR(50) NOT NULL,
  proveedor VARCHAR(50),
  precio_venta NUMERIC(15,2) NOT NULL,
  cantidad_en_stock SMALLINT NOT NULL,
  fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla Staging Cliente
DROP TABLE IF EXISTS stg_cliente;
CREATE TABLE stg_cliente (
  id_cliente_stg INT PRIMARY KEY,
  nombre_cliente VARCHAR(50) NOT NULL,
  contacto_completo VARCHAR(100),
  ciudad VARCHAR(50) NOT NULL,
  region VARCHAR(50),
  pais VARCHAR(50),
  id_empleado_rep_ventas INT,
  fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla Staging Empleado
DROP TABLE IF EXISTS stg_empleado;
CREATE TABLE stg_empleado (
  id_empleado_stg INT PRIMARY KEY,
  nombre_completo VARCHAR(120) NOT NULL,
  puesto VARCHAR(50),
  id_oficina INT NOT NULL,
  ciudad_oficina VARCHAR(30) NOT NULL,
  pais_oficina VARCHAR(50) NOT NULL,
  fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla Staging Tiempo
DROP TABLE IF EXISTS stg_tiempo;
CREATE TABLE stg_tiempo (
  id_tiempo_stg INT PRIMARY KEY, -- Formato AAAAMMDD (Ej. 20081109)
  fecha DATE NOT NULL,
  anio INT NOT NULL,
  mes INT NOT NULL,
  nombre_mes VARCHAR(20) NOT NULL,
  trimestre INT NOT NULL,
  dia INT NOT NULL
);

-- Tabla Staging Ventas (Hechos / Transacciones)
DROP TABLE IF EXISTS stg_ventas;
CREATE TABLE stg_ventas (
  id_venta_stg INT AUTO_INCREMENT PRIMARY KEY,
  id_pedido INT NOT NULL,
  id_producto VARCHAR(15) NOT NULL,
  id_cliente INT NOT NULL,
  id_empleado_rep INT,
  id_tiempo INT NOT NULL,
  fecha_pedido DATE NOT NULL,
  cantidad INT NOT NULL,
  precio_unidad NUMERIC(15,2) NOT NULL,
  monto_total NUMERIC(15,2) NOT NULL,
  estado_pedido VARCHAR(15) NOT NULL,
  fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_producto) REFERENCES stg_producto (id_producto_stg),
  FOREIGN KEY (id_cliente) REFERENCES stg_cliente (id_cliente_stg),
  FOREIGN KEY (id_tiempo) REFERENCES stg_tiempo (id_tiempo_stg)
);

-- --------------------------------------------------------------------------
-- 2. CONSULTAS DML ETL: EXTRACCIÓN Y CARGA DESDE 'jardineria' A 'stg_jardineria'
-- --------------------------------------------------------------------------

-- ETL 1: Carga de Productos con Desnormalización de Categorías
INSERT INTO stg_jardineria.stg_producto (id_producto_stg, nombre_producto, id_categoria, desc_categoria, proveedor, precio_venta, cantidad_en_stock)
SELECT 
    p.ID_producto,
    p.nombre,
    p.Categoria,
    c.Desc_Categoria,
    COALESCE(p.proveedor, 'Sin Proveedor'),
    p.precio_venta,
    p.cantidad_en_stock
FROM jardineria.producto p
LEFT JOIN jardineria.Categoria_producto c ON p.Categoria = c.Id_Categoria;

-- ETL 2: Carga de Clientes con Estandarización de Nombres y Geografía
INSERT INTO stg_jardineria.stg_cliente (id_cliente_stg, nombre_cliente, contacto_completo, ciudad, region, pais, id_empleado_rep_ventas)
SELECT 
    ID_cliente,
    nombre_cliente,
    CONCAT(COALESCE(nombre_contacto, ''), ' ', COALESCE(apellido_contacto, '')),
    ciudad,
    COALESCE(region, 'Sin Región'),
    COALESCE(pais, 'Sin País'),
    ID_empleado_rep_ventas
FROM jardineria.cliente;

-- ETL 3: Carga de Empleados con Desnormalización de Oficina
INSERT INTO stg_jardineria.stg_empleado (id_empleado_stg, nombre_completo, puesto, id_oficina, ciudad_oficina, pais_oficina)
SELECT 
    e.ID_empleado,
    CONCAT(e.nombre, ' ', e.apellido1, ' ', COALESCE(e.apellido2, '')),
    COALESCE(e.puesto, 'Empleado'),
    e.ID_oficina,
    o.ciudad,
    o.pais
FROM jardineria.empleado e
LEFT JOIN jardineria.oficina o ON e.ID_oficina = o.ID_oficina;

-- ETL 4: Carga de Dimensión Tiempo (Generación Dinámica por Fechas Únicas)
INSERT INTO stg_jardineria.stg_tiempo (id_tiempo_stg, fecha, anio, mes, nombre_mes, trimestre, dia)
SELECT DISTINCT
    CAST(DATE_FORMAT(fecha_pedido, '%Y%m%d') AS UNSIGNED) AS id_tiempo_stg,
    fecha_pedido,
    YEAR(fecha_pedido),
    MONTH(fecha_pedido),
    CASE MONTH(fecha_pedido)
        WHEN 1 THEN 'Enero' WHEN 2 THEN 'Febrero' WHEN 3 THEN 'Marzo'
        WHEN 4 THEN 'Abril' WHEN 5 THEN 'Mayo' WHEN 6 THEN 'Junio'
        WHEN 7 THEN 'Julio' WHEN 8 THEN 'Agosto' WHEN 9 THEN 'Septiembre'
        WHEN 10 THEN 'Octubre' WHEN 11 THEN 'Noviembre' WHEN 12 THEN 'Diciembre'
    END,
    QUARTER(fecha_pedido),
    DAY(fecha_pedido)
FROM jardineria.pedido
WHERE fecha_pedido IS NOT NULL;

-- ETL 5: Carga de Ventas con Cálculo de Métricas (Monto Total = cantidad * precio)
INSERT INTO stg_jardineria.stg_ventas (id_pedido, id_producto, id_cliente, id_empleado_rep, id_tiempo, fecha_pedido, cantidad, precio_unidad, monto_total, estado_pedido)
SELECT 
    p.ID_pedido,
    dp.ID_producto,
    p.ID_cliente,
    c.ID_empleado_rep_ventas,
    CAST(DATE_FORMAT(p.fecha_pedido, '%Y%m%d') AS UNSIGNED),
    p.fecha_pedido,
    dp.cantidad,
    dp.precio_unidad,
    (dp.cantidad * dp.precio_unidad),
    p.estado
FROM jardineria.detalle_pedido dp
INNER JOIN jardineria.pedido p ON dp.ID_pedido = p.ID_pedido
LEFT JOIN jardineria.cliente c ON p.ID_cliente = c.ID_cliente;

SET FOREIGN_KEY_CHECKS = 1;

-- --------------------------------------------------------------------------
-- 3. CONSULTAS DE VALIDACIÓN E INTEGRIDAD DE DATOS
-- --------------------------------------------------------------------------
SELECT 'stg_producto' AS Tabla, COUNT(*) AS Total_Registros FROM stg_jardineria.stg_producto
UNION ALL
SELECT 'stg_cliente', COUNT(*) FROM stg_jardineria.stg_cliente
UNION ALL
SELECT 'stg_empleado', COUNT(*) FROM stg_jardineria.stg_empleado
UNION ALL
SELECT 'stg_tiempo', COUNT(*) FROM stg_jardineria.stg_tiempo
UNION ALL
SELECT 'stg_ventas', COUNT(*) FROM stg_jardineria.stg_ventas;

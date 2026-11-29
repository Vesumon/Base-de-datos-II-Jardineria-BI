-- ==========================================================================
-- EVIDENCIA DE APRENDIZAJE 3 (EA3): PROCESO ETL Y CARGA AL DATA MART FINAL
-- Asignatura: Base de Datos II
-- Estudiante: Yeremy Jesus Berdugo Valencia
-- ==========================================================================

SET NAMES 'utf8mb4';
SET CHARACTER SET utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

ALTER DATABASE jardineria CHARACTER SET utf8mb4;
ALTER TABLE jardineria.oficina CONVERT TO CHARACTER SET utf8mb4;
ALTER TABLE jardineria.empleado CONVERT TO CHARACTER SET utf8mb4;
ALTER TABLE jardineria.Categoria_producto CONVERT TO CHARACTER SET utf8mb4;
ALTER TABLE jardineria.cliente CONVERT TO CHARACTER SET utf8mb4;
ALTER TABLE jardineria.producto CONVERT TO CHARACTER SET utf8mb4;
ALTER TABLE jardineria.pedido CONVERT TO CHARACTER SET utf8mb4;
ALTER TABLE jardineria.detalle_pedido CONVERT TO CHARACTER SET utf8mb4;
ALTER TABLE jardineria.pago CONVERT TO CHARACTER SET utf8mb4;

DROP DATABASE IF EXISTS stg_jardineria;
CREATE DATABASE stg_jardineria CHARACTER SET utf8mb4;
USE stg_jardineria;

CREATE TABLE stg_oficina (
  ID_oficina INT PRIMARY KEY,
  Descripcion VARCHAR(10) NOT NULL,
  ciudad VARCHAR(30) NOT NULL,
  pais VARCHAR(50) NOT NULL,
  region VARCHAR(50) DEFAULT NULL
) CHARACTER SET utf8mb4;

CREATE TABLE stg_empleado (
  ID_empleado INT PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL,
  apellido1 VARCHAR(50) NOT NULL,
  apellido2 VARCHAR(50) DEFAULT NULL,
  ID_oficina INT NOT NULL,
  puesto VARCHAR(50) DEFAULT NULL
) CHARACTER SET utf8mb4;

CREATE TABLE stg_categoria_producto (
  Id_Categoria INT PRIMARY KEY,
  Desc_Categoria VARCHAR(50) NOT NULL
) CHARACTER SET utf8mb4;

CREATE TABLE stg_cliente (
  ID_cliente INT PRIMARY KEY,
  nombre_cliente VARCHAR(50) NOT NULL,
  ciudad VARCHAR(50) NOT NULL,
  region VARCHAR(50) DEFAULT NULL,
  pais VARCHAR(50) DEFAULT NULL,
  ID_empleado_rep_ventas INT DEFAULT NULL
) CHARACTER SET utf8mb4;

CREATE TABLE stg_producto (
  ID_producto VARCHAR(15) PRIMARY KEY,
  nombre VARCHAR(70) NOT NULL,
  Categoria VARCHAR(50) NOT NULL,
  proveedor VARCHAR(50) DEFAULT NULL,
  precio_venta NUMERIC(15,2) NOT NULL
) CHARACTER SET utf8mb4;

CREATE TABLE stg_pedido (
  ID_pedido INT PRIMARY KEY,
  fecha_pedido DATE NOT NULL,
  estado VARCHAR(15) NOT NULL,
  ID_cliente INT NOT NULL
) CHARACTER SET utf8mb4;

CREATE TABLE stg_detalle_pedido (
  ID_pedido INT NOT NULL,
  ID_producto VARCHAR(15) NOT NULL,
  cantidad INT NOT NULL,
  precio_unidad NUMERIC(15,2) NOT NULL,
  PRIMARY KEY (ID_pedido, ID_producto)
) CHARACTER SET utf8mb4;

CREATE TABLE stg_pago (
  ID_cliente INT NOT NULL,
  forma_pago VARCHAR(40) NOT NULL,
  id_transaccion VARCHAR(50) NOT NULL,
  fecha_pago DATE NOT NULL,
  total NUMERIC(15,2) NOT NULL,
  PRIMARY KEY (ID_cliente, id_transaccion)
) CHARACTER SET utf8mb4;

INSERT INTO stg_oficina 
SELECT ID_oficina, Descripcion, ciudad, pais, region 
FROM jardineria.oficina;

INSERT INTO stg_empleado 
SELECT ID_empleado, nombre, apellido1, apellido2, ID_oficina, puesto 
FROM jardineria.empleado;

INSERT INTO stg_categoria_producto 
SELECT Id_Categoria, Desc_Categoria 
FROM jardineria.Categoria_producto;

INSERT INTO stg_cliente 
SELECT ID_cliente, nombre_cliente, ciudad, region, pais, ID_empleado_rep_ventas 
FROM jardineria.cliente;

INSERT INTO stg_producto 
SELECT ID_producto, nombre, Categoria, proveedor, precio_venta 
FROM jardineria.producto;

INSERT INTO stg_pedido 
SELECT ID_pedido, fecha_pedido, estado, ID_cliente 
FROM jardineria.pedido;

INSERT INTO stg_detalle_pedido 
SELECT ID_pedido, ID_producto, cantidad, precio_unidad 
FROM jardineria.detalle_pedido;

INSERT INTO stg_pago 
SELECT ID_cliente, forma_pago, id_transaccion, fecha_pago, total 
FROM jardineria.pago;

DROP DATABASE IF EXISTS datamart_jardineria;
CREATE DATABASE datamart_jardineria CHARACTER SET utf8mb4;
USE datamart_jardineria;

CREATE TABLE Dim_Producto (
  SK_Producto INT AUTO_INCREMENT PRIMARY KEY,
  ID_Producto VARCHAR(15) NOT NULL,
  Nombre_Producto VARCHAR(70) NOT NULL,
  Categoria VARCHAR(50) NOT NULL,
  Proveedor VARCHAR(50) DEFAULT 'Desconocido',
  Precio_Venta NUMERIC(15,2) NOT NULL
) CHARACTER SET utf8mb4;

CREATE TABLE Dim_Cliente (
  SK_Cliente INT AUTO_INCREMENT PRIMARY KEY,
  ID_Cliente INT NOT NULL,
  Nombre_Cliente VARCHAR(50) NOT NULL,
  Ciudad VARCHAR(50) DEFAULT 'Sin Ciudad',
  Region VARCHAR(50) DEFAULT 'Sin Región',
  Pais VARCHAR(50) DEFAULT 'Sin País'
) CHARACTER SET utf8mb4;

CREATE TABLE Dim_Empleado (
  SK_Empleado INT AUTO_INCREMENT PRIMARY KEY,
  ID_Empleado INT NOT NULL,
  Nombre_Completo VARCHAR(150) NOT NULL,
  Puesto VARCHAR(50) DEFAULT 'Sin Puesto',
  Ciudad_Oficina VARCHAR(30) DEFAULT 'Sin Oficina',
  Pais_Oficina VARCHAR(50) DEFAULT 'Sin País'
) CHARACTER SET utf8mb4;

CREATE TABLE Dim_Tiempo (
  SK_Tiempo INT PRIMARY KEY, -- Formato entero YYYYMMDD
  Fecha DATE NOT NULL,
  Anio INT NOT NULL,
  Mes INT NOT NULL,
  Nombre_Mes VARCHAR(20) NOT NULL,
  Trimestre INT NOT NULL,
  Dia INT NOT NULL,
  Dia_Semana VARCHAR(20) NOT NULL
) CHARACTER SET utf8mb4;

CREATE TABLE Fact_Ventas (
  ID_Fact_Ventas INT AUTO_INCREMENT PRIMARY KEY,
  SK_Producto INT NOT NULL,
  SK_Cliente INT NOT NULL,
  SK_Empleado INT NOT NULL,
  SK_Tiempo INT NOT NULL,
  ID_Pedido INT NOT NULL,
  Cantidad INT NOT NULL,
  Precio_Unidad NUMERIC(15,2) NOT NULL,
  Monto_Total NUMERIC(15,2) NOT NULL,
  Estado_Pedido VARCHAR(15) NOT NULL,
  FOREIGN KEY (SK_Producto) REFERENCES Dim_Producto (SK_Producto),
  FOREIGN KEY (SK_Cliente) REFERENCES Dim_Cliente (SK_Cliente),
  FOREIGN KEY (SK_Empleado) REFERENCES Dim_Empleado (SK_Empleado),
  FOREIGN KEY (SK_Tiempo) REFERENCES Dim_Tiempo (SK_Tiempo)
) CHARACTER SET utf8mb4;

INSERT INTO Dim_Producto (ID_Producto, Nombre_Producto, Categoria, Proveedor, Precio_Venta)
SELECT 
  p.ID_producto,
  p.nombre,
  CASE 
    WHEN p.Categoria IN ('1', 'Herbaceas') THEN 'Herbaceas'
    WHEN p.Categoria IN ('2', 'Herramientas') THEN 'Herramientas'
    WHEN p.Categoria IN ('3', 'Aromáticas', 'Aromaticas') THEN 'Aromáticas'
    WHEN p.Categoria IN ('4', 'Frutales') THEN 'Frutales'
    WHEN p.Categoria IN ('5', 'Ornamentales') THEN 'Ornamentales'
    ELSE COALESCE(c.Desc_Categoria, 'Sin Categoría')
  END AS Categoria,
  COALESCE(p.proveedor, 'Desconocido'),
  p.precio_venta
FROM stg_jardineria.stg_producto p
LEFT JOIN stg_jardineria.stg_categoria_producto c ON p.Categoria = CAST(c.Id_Categoria AS CHAR);

INSERT INTO Dim_Cliente (ID_Cliente, Nombre_Cliente, Ciudad, Region, Pais)
SELECT 
  ID_cliente,
  nombre_cliente,
  COALESCE(ciudad, 'Sin Ciudad'),
  COALESCE(region, 'Sin Región'),
  COALESCE(pais, 'Sin País')
FROM stg_jardineria.stg_cliente;

INSERT INTO Dim_Empleado (ID_Empleado, Nombre_Completo, Puesto, Ciudad_Oficina, Pais_Oficina)
SELECT 
  e.ID_empleado,
  TRIM(CONCAT(e.nombre, ' ', COALESCE(e.apellido1, ''), ' ', COALESCE(e.apellido2, ''))),
  COALESCE(e.puesto, 'Sin Puesto'),
  COALESCE(o.ciudad, 'Sin Oficina'),
  COALESCE(o.pais, 'Sin País')
FROM stg_jardineria.stg_empleado e
LEFT JOIN stg_jardineria.stg_oficina o ON e.ID_oficina = o.ID_oficina;

INSERT IGNORE INTO Dim_Tiempo (SK_Tiempo, Fecha, Anio, Mes, Nombre_Mes, Trimestre, Dia, Dia_Semana)
SELECT DISTINCT
  CAST(DATE_FORMAT(fecha_pedido, '%Y%m%d') AS UNSIGNED) AS SK_Tiempo,
  fecha_pedido AS Fecha,
  YEAR(fecha_pedido) AS Anio,
  MONTH(fecha_pedido) AS Mes,
  ELT(MONTH(fecha_pedido), 'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', 'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre') AS Nombre_Mes,
  QUARTER(fecha_pedido) AS Trimestre,
  DAY(fecha_pedido) AS Dia,
  ELT(WEEKDAY(fecha_pedido) + 1, 'Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo') AS Dia_Semana
FROM stg_jardineria.stg_pedido
WHERE fecha_pedido IS NOT NULL;

INSERT INTO Fact_Ventas (SK_Producto, SK_Cliente, SK_Empleado, SK_Tiempo, ID_Pedido, Cantidad, Precio_Unidad, Monto_Total, Estado_Pedido)
SELECT 
  dp.SK_Producto,
  dc.SK_Cliente,
  COALESCE(de.SK_Empleado, 1) AS SK_Empleado, -- Representante asignado o default
  dt.SK_Tiempo,
  p.ID_pedido,
  dp_stg.cantidad,
  dp_stg.precio_unidad,
  (dp_stg.cantidad * dp_stg.precio_unidad) AS Monto_Total,
  p.estado
FROM stg_jardineria.stg_detalle_pedido dp_stg
JOIN stg_jardineria.stg_pedido p ON dp_stg.ID_pedido = p.ID_pedido
JOIN stg_jardineria.stg_cliente c ON p.ID_cliente = c.ID_cliente
JOIN Dim_Producto dp ON dp_stg.ID_producto = dp.ID_Producto
JOIN Dim_Cliente dc ON c.ID_cliente = dc.ID_Cliente
LEFT JOIN Dim_Empleado de ON c.ID_empleado_rep_ventas = de.ID_Empleado
JOIN Dim_Tiempo dt ON p.fecha_pedido = dt.Fecha;

SET FOREIGN_KEY_CHECKS = 1;

SELECT 'jardineria (OLTP)' AS Capa, 'producto' AS Tabla, COUNT(*) AS Registros FROM jardineria.producto
UNION ALL
SELECT 'stg_jardineria (Staging)', 'stg_producto', COUNT(*) FROM stg_jardineria.stg_producto
UNION ALL
SELECT 'datamart_jardineria (Data Mart)', 'Dim_Producto', COUNT(*) FROM datamart_jardineria.Dim_Producto
UNION ALL
SELECT 'jardineria (OLTP)', 'cliente', COUNT(*) FROM jardineria.cliente
UNION ALL
SELECT 'stg_jardineria (Staging)', 'stg_cliente', COUNT(*) FROM stg_jardineria.stg_cliente
UNION ALL
SELECT 'datamart_jardineria (Data Mart)', 'Dim_Cliente', COUNT(*) FROM datamart_jardineria.Dim_Cliente
UNION ALL
SELECT 'jardineria (OLTP)', 'empleado', COUNT(*) FROM jardineria.empleado
UNION ALL
SELECT 'stg_jardineria (Staging)', 'stg_empleado', COUNT(*) FROM stg_jardineria.stg_empleado
UNION ALL
SELECT 'datamart_jardineria (Data Mart)', 'Dim_Empleado', COUNT(*) FROM datamart_jardineria.Dim_Empleado
UNION ALL
SELECT 'jardineria (OLTP)', 'detalle_pedido', COUNT(*) FROM jardineria.detalle_pedido
UNION ALL
SELECT 'stg_jardineria (Staging)', 'stg_detalle_pedido', COUNT(*) FROM stg_jardineria.stg_detalle_pedido
UNION ALL
SELECT 'datamart_jardineria (Data Mart)', 'Fact_Ventas', COUNT(*) FROM datamart_jardineria.Fact_Ventas;

SELECT 
  dp.Nombre_Producto,
  dp.Categoria,
  SUM(fv.Cantidad) AS Total_Unidades_Vendidas,
  SUM(fv.Monto_Total) AS Monto_Total_Ventas
FROM Fact_Ventas fv
JOIN Dim_Producto dp ON fv.SK_Producto = dp.SK_Producto
GROUP BY dp.SK_Producto, dp.Nombre_Producto, dp.Categoria
ORDER BY Total_Unidades_Vendidas DESC
LIMIT 1;

SELECT 
  Categoria,
  COUNT(*) AS Cantidad_Productos
FROM Dim_Producto
GROUP BY Categoria
ORDER BY Cantidad_Productos DESC;

SELECT 
  dt.Anio,
  SUM(fv.Monto_Total) AS Total_Recaudado
FROM Fact_Ventas fv
JOIN Dim_Tiempo dt ON fv.SK_Tiempo = dt.SK_Tiempo
GROUP BY dt.Anio
ORDER BY Total_Recaudado DESC;

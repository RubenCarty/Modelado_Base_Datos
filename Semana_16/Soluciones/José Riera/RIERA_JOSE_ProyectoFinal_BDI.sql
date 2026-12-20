/* ============================================================================
   PROYECTO FINAL BDI - ByteAndino (Tienda de cómputo y accesorios)
   Alumno : José Riera
   ============================================================================ */
USE ByteAndino;
 
-- Validación inicial (esperado: 15, 45, 50, 8, 90, 217)
SELECT 'CATEGORIA' AS tabla, COUNT(*) AS filas FROM dbo.CATEGORIA UNION ALL
SELECT 'PRODUCTO', COUNT(*) FROM dbo.PRODUCTO UNION ALL
SELECT 'CLIENTE', COUNT(*) FROM dbo.CLIENTE UNION ALL
SELECT 'EMPLEADO', COUNT(*) FROM dbo.EMPLEADO UNION ALL
SELECT 'PEDIDO', COUNT(*) FROM dbo.PEDIDO UNION ALL
SELECT 'DETALLE_PEDIDO', COUNT(*) FROM dbo.DETALLE_PEDIDO;


/* ===========================
   FASE 1 - MODELO Y DDL
   =========================== */

-- 1(a) CHECK: el precio de venta debe ser MAYOR al costo
--      (los datos actuales ya cumplen: no hay productos con precio <= costo)
ALTER TABLE dbo.PRODUCTO
    ADD CONSTRAINT CK_PRODUCTO_PRECIO_MAYOR_COSTO CHECK (precio > costo);


-- 1(b) UNIQUE sobre correo del cliente
--      (el script 01 ya lo creaba; se elimina y se vuelve a crear con ALTER TABLE)
IF EXISTS (SELECT 1 FROM sys.key_constraints
           WHERE name = 'UQ_CLIENTE_CORREO' AND parent_object_id = OBJECT_ID('dbo.CLIENTE'))
    ALTER TABLE dbo.CLIENTE DROP CONSTRAINT UQ_CLIENTE_CORREO;

ALTER TABLE dbo.CLIENTE
    ADD CONSTRAINT UQ_CLIENTE_CORREO UNIQUE (correo);


-- 1(c) Columna nueva para el rubro: meses de garantía del producto
ALTER TABLE dbo.PRODUCTO
    ADD garantiaMeses INT NOT NULL
        CONSTRAINT DF_PRODUCTO_garantia DEFAULT 0;


-- Prueba 1: INSERT que DEBE FALLAR por violar CK_PRODUCTO_PRECIO_MAYOR_COSTO (precio 80 < costo 100)
INSERT INTO dbo.PRODUCTO (idProducto, nombreProducto, idCategoria, costo, precio, stock, estado)
VALUES (9001, N'Producto de prueba (debe fallar)', 1, 100.00, 80.00, 5, 'ACTIVO');


-- Prueba 2: INSERT que DEBE FALLAR por violar UQ_CLIENTE_CORREO (correo ya existe)
INSERT INTO dbo.CLIENTE (idCliente, nombre, apellido, ciudad, correo, fechaRegistro, segmento)
VALUES (9001, N'Prueba', N'Duplicado', N'Lima', N'cliente001@tiendaya.pe', '2026-12-19', 'Regular');


/* ================================
   FASE 2 - DML Y CALIDAD DE DATOS
   ================================*/

-- Categoría nueva con el rubro
INSERT INTO dbo.CATEGORIA (idCategoria, nombreCategoria, descripcion, activo)
VALUES (16, N'Accesorios y Periféricos', N'Mouse, teclados, audífonos, cables y almacenamiento', 1);

-- 5 productos nuevos (todos precio > costo)
INSERT INTO dbo.PRODUCTO (idProducto, nombreProducto, idCategoria, costo, precio, stock, estado) VALUES
(46, N'Mouse Inalámbrico Logitech M170',        16,  28.00,  45.00,  40, 'ACTIVO'),
(47, N'Teclado Mecánico Redragon Kumara',       16, 120.00, 189.90,  15, 'ACTIVO'),
(48, N'Audífonos Gamer HyperX Cloud Stinger',   16, 150.00, 249.00,  10, 'ACTIVO'),
(49, N'Cable HDMI 2.0 de 2 m',                  16,   6.50,  14.90, 100, 'ACTIVO'),
(50, N'Memoria USB Kingston 64 GB',             16,  14.00,  29.90,  60, 'ACTIVO');

-- Garantia (usa la columna nueva de la Fase 1)
UPDATE dbo.PRODUCTO SET garantiaMeses = 12 WHERE idProducto IN (46, 47, 48);
UPDATE dbo.PRODUCTO SET garantiaMeses = 6  WHERE idProducto IN (49, 50);


-- 2(a) Simular una venta: descontar stock de 3 productos
SELECT idProducto, nombreProducto, stock AS stock_ANTES
FROM dbo.PRODUCTO WHERE idProducto IN (46, 47, 48);

UPDATE dbo.PRODUCTO SET stock = stock - 3 WHERE idProducto = 46;
UPDATE dbo.PRODUCTO SET stock = stock - 2 WHERE idProducto = 47;
UPDATE dbo.PRODUCTO SET stock = stock - 4 WHERE idProducto = 48;

SELECT idProducto, nombreProducto, stock AS stock_DESPUES
FROM dbo.PRODUCTO WHERE idProducto IN (46, 47, 48);


-- 2(b) Calidad de datos: espacios de más en nombre/apellido de clientes
--      (LIKE respeta los espacios finales, a diferencia de = )
SELECT idCliente, '[' + nombre + ']' AS nombre, '[' + apellido + ']' AS apellido
FROM dbo.CLIENTE
WHERE nombre LIKE ' %' OR nombre LIKE '% ' OR apellido LIKE ' %' OR apellido LIKE '% ';   -- ANTES

UPDATE dbo.CLIENTE
SET nombre   = LTRIM(RTRIM(nombre)),
    apellido = LTRIM(RTRIM(apellido))
WHERE nombre LIKE ' %' OR nombre LIKE '% ' OR apellido LIKE ' %' OR apellido LIKE '% ';

SELECT idCliente, '[' + nombre + ']' AS nombre, '[' + apellido + ']' AS apellido
FROM dbo.CLIENTE
WHERE idCliente IN (7, 23);                                                                -- DESPUÉS

-- 2(c) DELETE controlado: solo sobre un registro de prueba insertado por mí
INSERT INTO dbo.CLIENTE (idCliente, nombre, apellido, ciudad, correo, fechaRegistro, segmento)
VALUES (9999, N'Prueba', N'Temporal', N'Lima', N'prueba.delete@byteandino.pe', '2026-12-19', 'Nuevo');

SELECT * FROM dbo.CLIENTE WHERE idCliente = 9999;      -- existe

DELETE FROM dbo.CLIENTE WHERE idCliente = 9999;        -- sin pedidos asociados: seguro

SELECT * FROM dbo.CLIENTE WHERE idCliente = 9999;      -- ya no existe (0 filas)


/* ==================================================
   FASE 3 - SELECT AVANZADO (5 consultas de negocio)
   ==================================================*/

-- Q1. Alerta de reposición 
-- Decisión: qué productos activos comprar primero a proveedores.
SELECT idProducto, nombreProducto, stock,
       CASE WHEN stock = 0  THEN 'AGOTADO'
            WHEN stock <= 10 THEN 'REPOSICIÓN URGENTE'
            ELSE 'REPOSICIÓN PROGRAMADA' END AS alertaStock
FROM dbo.PRODUCTO
WHERE estado = 'ACTIVO'
  AND (stock <= 10 OR (idCategoria IN (15, 16) AND stock <= 20))
ORDER BY stock;


-- Q2. Segmento de precio y margen 
-- Cortes: ECONÓMICO < S/ 50 (alta rotación), MEDIO S/ 50-150, PREMIUM > S/ 150 (alto margen en soles)
-- Decisión: qué segmento promocionar y dónde el margen % es más bajo.
SELECT idProducto, nombreProducto, costo, precio,
       ROUND((precio - costo) * 100.0 / costo, 1) AS margenPct,
       CASE WHEN precio < 50                 THEN 'ECONÓMICO'
            WHEN precio BETWEEN 50 AND 150   THEN 'MEDIO'
            ELSE 'PREMIUM' END AS segmentoPrecio
FROM dbo.PRODUCTO
WHERE estado = 'ACTIVO'
ORDER BY margenPct DESC;


-- Q3. Catálogo de periféricos 
-- Decisión: armar combos gamer/oficina con los periféricos disponibles.
SELECT idProducto, nombreProducto, precio, stock, garantiaMeses
FROM dbo.PRODUCTO
WHERE idCategoria IN (15, 16)
  AND (nombreProducto LIKE 'Mouse%' OR nombreProducto LIKE 'Teclado%' OR nombreProducto LIKE N'Audífonos%')
ORDER BY precio;


-- Q4. Pedidos digitales del 2026
-- Decisión: medir el peso de Web y App para decidir inversión en e-commerce.
SELECT idPedido, idCliente, fechaPedido, canal, estado,
       CASE WHEN estado = 'Entregado' THEN 'VENTA CERRADA'
            ELSE 'EN PROCESO' END AS situacion
FROM dbo.PEDIDO
WHERE canal IN ('Web', 'App')
  AND fechaPedido BETWEEN '2026-01-01' AND '2026-12-31'
  AND estado <> 'Cancelado'
ORDER BY fechaPedido DESC;


-- Q5. Clientes objetivo para campaña 
-- Decisión: a quién enviar la campaña de fin de año según segmento y ciudad.
SELECT idCliente, nombre, apellido, ciudad, segmento, fechaRegistro,
       CASE WHEN segmento = 'VIP' THEN 'Descuento fidelidad'
            ELSE 'Cupón de bienvenida' END AS accionCampana
FROM dbo.CLIENTE
WHERE segmento IN ('VIP', 'Nuevo')
  AND ciudad IN (N'Lima', N'Cusco', N'Arequipa')
  AND fechaRegistro BETWEEN '2025-01-01' AND '2026-12-19'
ORDER BY segmento, ciudad;


/* ========================
   FASE 4 - JOIN E ÍNDICES
   ======================== */

-- 4(a) INNER JOIN: ventas por producto y categoría
SELECT ca.nombreCategoria, pr.idProducto, pr.nombreProducto,
       SUM(d.cantidad) AS unidadesVendidas,
       SUM(d.cantidad * d.precioUnitario - d.descuento) AS importeTotal
FROM dbo.DETALLE_PEDIDO d
INNER JOIN dbo.PRODUCTO  pr ON pr.idProducto  = d.idProducto
INNER JOIN dbo.CATEGORIA ca ON ca.idCategoria = pr.idCategoria
GROUP BY ca.nombreCategoria, pr.idProducto, pr.nombreProducto
ORDER BY importeTotal DESC;


-- 4(b) LEFT JOIN: TODOS los clientes, tengan o no pedidos
SELECT c.idCliente, CONCAT(c.nombre, ' ', c.apellido) AS cliente, c.ciudad,
       COUNT(p.idPedido) AS cantidadPedidos
FROM dbo.CLIENTE c
LEFT JOIN dbo.PEDIDO p ON p.idCliente = c.idCliente
GROUP BY c.idCliente, c.nombre, c.apellido, c.ciudad
ORDER BY cantidadPedidos, c.idCliente;


-- 4(c) LEFT JOIN: TODAS las categorías, incluidas las que no tienen productos
--      (Cómputo, id 15, no tiene productos: oportunidad de ampliar el catálogo)
SELECT ca.idCategoria, ca.nombreCategoria, COUNT(pr.idProducto) AS cantidadProductos
FROM dbo.CATEGORIA ca
LEFT JOIN dbo.PRODUCTO pr ON pr.idCategoria = ca.idCategoria
GROUP BY ca.idCategoria, ca.nombreCategoria
ORDER BY cantidadProductos, ca.idCategoria;

-- 4(d) MINILAB DE RENDIMIENTO
--      Activar plan de ejecución real: Ctrl+M  (guardar captura ANTES y DESPUÉS)
SET STATISTICS IO ON;
SET STATISTICS TIME ON;


-- ANTES (sin índice sobre idProducto): anotar "lecturas lógicas" de DETALLE_PEDIDO
SELECT idPedido, cantidad, precioUnitario, descuento
FROM dbo.DETALLE_PEDIDO
WHERE idProducto = 17;


IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_DETALLE_idProducto'
           AND object_id = OBJECT_ID('dbo.DETALLE_PEDIDO'))
    DROP INDEX IX_DETALLE_idProducto ON dbo.DETALLE_PEDIDO;


CREATE NONCLUSTERED INDEX IX_DETALLE_idProducto
    ON dbo.DETALLE_PEDIDO (idProducto)
    INCLUDE (idPedido, cantidad, precioUnitario, descuento);


-- DESPUÉS (MISMA consulta): comparar lecturas lógicas y operador (Table Scan -> Index Seek)
SELECT idPedido, cantidad, precioUnitario, descuento
FROM dbo.DETALLE_PEDIDO
WHERE idProducto = 17;


SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;


/* ==================================
   FASE 5 - SUBCONSULTAS Y FUNCIONES
   ==================================*/

-- 5(a) EXISTS: clientes con al menos un pedido ENTREGADO
SELECT c.idCliente, c.nombre, c.apellido, c.ciudad
FROM dbo.CLIENTE c
WHERE EXISTS (SELECT 1 FROM dbo.PEDIDO p
              WHERE p.idCliente = c.idCliente AND p.estado = 'Entregado');


-- 5(b) NOT EXISTS: productos sin ninguna venta (no cancelada) en los últimos 90 días
SELECT pr.idProducto, pr.nombreProducto, pr.stock, pr.estado
FROM dbo.PRODUCTO pr
WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.DETALLE_PEDIDO d
        INNER JOIN dbo.PEDIDO p ON p.idPedido = d.idPedido
        WHERE d.idProducto = pr.idProducto
          AND p.estado <> 'Cancelado'
          AND p.fechaPedido >= DATEADD(DAY, -90, CAST(GETDATE() AS DATE)))
ORDER BY pr.stock DESC;


-- 5(c) Nombre completo normalizado: CONCAT + UPPER + LTRIM/RTRIM
SELECT idCliente,
       CONCAT(UPPER(LTRIM(RTRIM(nombre))), ' ', UPPER(LTRIM(RTRIM(apellido)))) AS nombreCompleto
FROM dbo.CLIENTE
ORDER BY idCliente;


-- 5(d) Fecha en formato DD/MM/AAAA (estilo 103)
SELECT idPedido, fechaPedido, CONVERT(VARCHAR(10), fechaPedido, 103) AS fechaDDMMAAAA
FROM dbo.PEDIDO
ORDER BY fechaPedido;


/* =========================================
   FASE 6 - VISTA CONSOLIDADA PARA POWER BI
   ========================================= */
CREATE OR ALTER VIEW dbo.vw_TiendaYa360
AS
SELECT d.idDetalle,
       p.idPedido,
       p.fechaPedido,
       p.estado,
       p.canal,
       c.idCliente,
       CONCAT(LTRIM(RTRIM(c.nombre)), ' ', LTRIM(RTRIM(c.apellido))) AS nombreCompleto,
       c.ciudad,
       c.segmento,
       pr.idProducto,
       pr.nombreProducto,
       ca.nombreCategoria AS categoria,
       d.cantidad,
       d.precioUnitario,
       d.descuento,
       CAST(d.cantidad * d.precioUnitario - d.descuento AS DECIMAL(14,2)) AS importe
FROM dbo.DETALLE_PEDIDO d
INNER JOIN dbo.PEDIDO    p  ON p.idPedido     = d.idPedido
INNER JOIN dbo.CLIENTE   c  ON c.idCliente    = p.idCliente
INNER JOIN dbo.PRODUCTO  pr ON pr.idProducto  = d.idProducto
INNER JOIN dbo.CATEGORIA ca ON ca.idCategoria = pr.idCategoria;


SELECT TOP 20 * FROM dbo.vw_TiendaYa360 ORDER BY idDetalle;



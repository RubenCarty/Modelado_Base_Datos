CREATE DATABASE BD_NEXOMARKET_S12;
USE BD_NEXOMARKET_S12;

-- 1
SELECT nombre, categoria, estado, stock
FROM productos_nexomarket_50000
WHERE estado = 'ACTIVO' AND stock > 0;

SELECT nombre, categoria, estado, stock
FROM productos_nexomarket_50000
WHERE estado = 'ACTIVO' OR stock > 0;

-- CHECKPOINT
SELECT COUNT(*) AS totalRegistros FROM productos_nexomarket_50000;
SELECT TOP 10 * FROM productos_nexomarket_50000;

--  RETO 1
SELECT nombre, categoria, estado, stock
FROM productos_nexomarket_50000
WHERE estado = 'ACTIVO' AND stock > 0;

SELECT nombre, categoria, estado, stock
FROM productos_nexomarket_50000
WHERE

-- RETO 2
SELECT DISTINCT categoria
FROM productos_nexomarket_50000
ORDER BY categoria;

SELECT idOferta, nombre, categoria, marca, precio, stock
FROM productos_nexomarket_50000
WHERE categoria IN ('Laptops', 'Tablets', 'Smartphones');

-- Ordenado de mayor a menor precio
SELECT idOferta, nombre, categoria, marca, precio, stock
FROM productos_nexomarket_50000
WHERE categoria IN ('Laptops', 'Tablets', 'Smartphones')
ORDER BY precio DESC;


-- RETO 3
SELECT idOferta, nombre, categoria, precio 
FROM productos_nexomarket_50000
WHERE precio BETWEEN 1500 AND 3000
ORDER BY precio;
SELECT COUNT(*) AS entre FROM productos_nexomarket_50000 WHERE precio BETWEEN 1500 AND 3000;
SELECT COUNT(*) AS extremos FROM productos_nexomarket_50000 WHERE precio IN (1500, 3000);

-- RETO 4
SELECT nombre FROM productos_nexomarket_50000 WHERE nombre LIKE 'Pro%';
SELECT nombre FROM productos_nexomarket_50000 WHERE nombre LIKE '%Pro';
SELECT nombre FROM productos_nexomarket_50000 WHERE nombre LIKE '%Pro%';
SELECT COUNT(*) AS inicio    FROM productos_nexomarket_50000 WHERE nombre LIKE 'Pro%';
SELECT COUNT(*) AS final     FROM productos_nexomarket_50000 WHERE nombre LIKE '%Pro';
SELECT COUNT(*) AS contenido FROM productos_nexomarket_50000 WHERE nombre LIKE '%Pro%';

-- RETO 5
SELECT nombre, proveedor FROM productos_nexomarket_50000 WHERE proveedor = NULL;
SELECT nombre, proveedor FROM productos_nexomarket_50000 WHERE proveedor IS NULL;
SELECT COUNT(*) AS conIgual  FROM productos_nexomarket_50000 WHERE proveedor = NULL;
SELECT COUNT(*) AS conIsNull FROM productos_nexomarket_50000 WHERE proveedor IS NULL;

-- RETO 6
SELECT DISTINCT marca
FROM productos_nexomarket_50000
ORDER BY marca;
SELECT COUNT(DISTINCT marca) AS marcas FROM PRODUCTO;

-- RETO 7
SELECT TOP 10 idOferta, nombre, categoria, precio, stock
FROM productos_nexomarket_50000
WHERE stock > 0
ORDER BY precio DESC;

-- RETO 8
SELECT idOferta, nombre, precio, stock,
       CASE
           WHEN precio < 1500  THEN 'ECONÓMICO'
           WHEN precio < 3000 THEN 'MEDIO'
           ELSE 'PREMIUM'
       END AS segmentoPrecio,
       CASE
           WHEN stock = 0   THEN 'AGOTADO'
           WHEN stock <= 10 THEN 'CRÍTICO'
           WHEN stock <= 30 THEN 'NORMAL'
           ELSE 'ALTO'
       END AS estadoStock
FROM productos_nexomarket_50000;


-- bonuns level
SELECT TOP 10
    idOferta,
    nombre,
    categoria,
    marca,
    proveedor,
    precio,
    stock,
    CASE 
        WHEN precio < 1500 THEN 'ECONÓMICO'
        WHEN precio <= 3000 THEN 'MEDIO'
        ELSE 'PREMIUM'
    END AS segmentoPrecio
FROM productos_nexomarket_50000
WHERE categoria IN ('Laptops', 'Tablets')
  AND precio BETWEEN 1500 AND 9000
  AND stock > 0
  AND proveedor IS NOT NULL
  AND nombre LIKE '%Pro%'
  AND estado = 'ACTIVO'
ORDER BY precio DESC;


--  
CREATE VIEW vw_DecisionRoom AS
SELECT 
    idOferta,nombre,categoria,marca,precio,costo,stock,ventas30dias,rating,ciudad,
    CASE 
        WHEN precio < 1500 THEN 'ECONÓMICO'
        WHEN precio < 3000 THEN 'MEDIO'
        ELSE 'PREMIUM'
    END AS segmentoPrecio,
    CASE 
        WHEN stock = 0 THEN 'AGOTADO'
        WHEN stock BETWEEN 1 AND 10 THEN 'CRÍTICO'
        WHEN stock BETWEEN 11 AND 30 THEN 'NORMAL'
        ELSE 'ALTO'
    END AS estadoStock,
    precio * stock AS valorInventario
FROM productos_nexomarket_50000
WHERE estado <> 'DESCONTINUADO' ;
GO

SELECT TOP 20 *
FROM vw_DecisionRoom
ORDER BY ventas30dias DESC;

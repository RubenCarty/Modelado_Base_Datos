--Creación de la base de datos
CREATE DATABASE BD_NEXOMARKET_S12;

--validación de los registros
SELECT count(*) AS TotalRegistros FROM PRODUCTO;

-- Seleccion de los 10 primeros registros
SELECT TOP 10* FROM PRODUCTO;

-- SQL Challenge 8 retos
-- Reto 1: AND / OR
-- Muestra con AND
SELECT idOferta,nombre,categoria,marca,precio,stock,estado
FROM PRODUCTO
WHERE estado = 'ACTIVO' AND stock >0;

-- Muestra con OR
SELECT idOferta,nombre,categoria,marca,precio,stock,estado
FROM PRODUCTO
WHERE estado= 'ACTIVO' OR stock >0;

--Reto 2: IN
--mostrar Laptop, Tablet o Smartphone.
SELECT idOferta,nombre,categoria,marca,precio,stock
FROM PRODUCTO
WHERE categoria IN ('Laptops','Tablets','Smartphones');

--Saber exactamente cuantas Laptops, Tablets, Smartphones hay
SELECT
    categoria,
    COUNT(*) AS cantidad_modelos,
    SUM(stock) AS total_unidades
FROM PRODUCTO
WHERE categoria IN ('Laptops', 'Tablets', 'Smartphones')
GROUP BY categoria;

--Reto 3: BETWEEN
--Mostrar productos entre S/1500 y S/3000
SELECT idOferta,nombre,categoria,marca,precio,stock
FROM PRODUCTO
WHERE precio BETWEEN 1500.00 AND 3000.00
ORDER BY precio DESC;

--Verificacion de Extremos
SELECT
    MIN(precio) AS MinimoEncontrado,
    MAX(precio) AS MAximoEncontrado,
    COUNT(*) AS totalEnRango
FROM PRODUCTO
WHERE precio BETWEEN 1500.00 AND 3000.00;

--Reto 4: LIKE
--Buscar nombres que contengan "Pro"
--inico con el nombre "Pro"
SELECT idOferta,nombre,categoria,precio
FROM PRODUCTO
WHERE nombre LIKE 'Pro%'
ORDER BY nombre;

--termina con el nombre "Pro"
SELECT idOferta,nombre,categoria,precio
FROM PRODUCTO
WHERE nombre LIKE '%Pro'
ORDER BY nombre;

--Nombres que contiene 'Pro' en cualquier posición
SELECT idOferta,nombre,categoria,precio
FROM PRODUCTO
WHERE nombre LIKE '%Pro%'
ORDER BY nombre;

--Reto 5: IS NULL
SELECT idOferta,nombre,categoria, marca,stock,proveedor
FROM PRODUCTO
WHERE proveedor IS NULL ;

--Reto 6: DISTINCT
SELECT DISTINCT marca
FROM PRODUCTO
ORDER BY marca ASC;

--Reto 7: TOP + ORDER BY
SELECT TOP 10
    idOferta,nombre,categoria,marca,precio,stock
FROM PRODUCTO
WHERE stock >0
ORDER BY precio DESC;

--Reto 8: CASE
SELECT idOferta,
       nombre,
       categoria,
       precio,
       stock,
       CASE
           WHEN precio < 1000.00 THEN 'ECONÓMICO'
           WHEN precio BETWEEN 1000.00 AND 2500.00 THEN 'MEDIO'
           ELSE 'PREMIUM'
        END AS segmentoPrecio,
    CASE
        WHEN stock = 0 THEN 'AGOTADO'
        WHEN stock BETWEEN 1 AND 10 THEN 'CRITICO'
        WHEN stock BETWEEN 11 AND 30 THEN 'ADECUADO'
        ELSE 'SOBRESTOCK'
    END AS estadoStock
FROM PRODUCTO

--Boss level
SELECT TOP 10
    idOferta,
    nombre,
    categoria,
    marca,
    precio,
    costo,
    stock,
    ventas30dias,
    proveedor,
    estado,
    CASE
        WHEN precio < 1800.00 THEN 'ECONÓMICO'
        WHEN precio BETWEEN 1800.00 AND 2400.00 THEN 'MEDIO'
        ELSE 'PREMIUM'
    END AS segmentoPrecio
FROM dbo.PRODUCTO
WHERE categoria IN ('Laptops', 'Tablets')
  AND precio BETWEEN 1500.00 AND 3000.00
  AND stock > 0
  AND proveedor IS NOT NULL
  AND nombre LIKE '%Pro%'
  AND estado <> 'DESCONTINUADO'
ORDER BY precio DESC;

--Decision room . VIEW
CREATE  OR ALTER VIEW dbo.vw_DecisionRoom
AS
SELECT
    idOferta,
    nombre,
    categoria,
    marca,
    precio,
    costo,
    (precio - costo) AS margenUnitario,
    ROUND(((precio - costo)/NULLIF(precio,0))*100.0,2) AS margenPorcentaje,
    stock,
    ventas30dias,
    rating,
    proveedor,
    ciudad,
    estado,
    (precio * stock) AS valorInventario,
    CASE
        WHEN precio < 1000.00 THEN 'ECONOMICO'
        WHEN precio BETWEEN 1000.00 AND 2500.00 THEN 'MEDIO'
        ELSE 'PREMIUM'
    END AS segmentoPrecio,
    CASE
        WHEN stock = 0 THEN 'AGOTADO'
        WHEN stock BETWEEN 1 AND 10 THEN 'CRITICO'
        WHEN stock BETWEEN 11 AND 30 THEN 'ADECUADO'
        ELSE 'SOBRESTOCK'
    END AS estadoStock
FROM  PRODUCTO
WHERE estado <> 'DESCONTINUADO';

--Consulta de verificación solicitada
SELECT TOP 20 *
FROM dbo.vw_DecisionRoom
ORDER BY ventas30dias DESC;

--aprendizaje autonommo
--Reto A
--Encuentra los 15 productos ACTIVOS con stock entre 1 y 10, proveedor informado y mayor cantidad de ventas en los últimos 30 días.

SELECT  TOP 15 idOferta,nombre,categoria,marca,proveedor,ciudad,stock,ventas30dias,precio,costo
FROM PRODUCTO
WHERE estado= 'ACTIVO'
AND stock BETWEEN 1 AND 10
AND proveedor IS NOT NULL
ORDER BY ventas30dias DESC , stock ASC;

--RETO b
-- PRODUCTOS PREMIUN ACTIVOS CON STOCK > 30 Y VENTAS30DIAS BAJAS
SELECT TOP 20 idOferta,nombre,categoria,marca,precio,costo,(precio - costo) AS margeUnitario, stock,ventas30dias,valorInventario,ciudad,segmentoPrecio
FROM  vw_DecisionRoom
WHERE segmentoPrecio= 'PREMIUM'
AND stock > 30
AND ventas30dias <=10
ORDER BY valorInventario DESC , ventas30dias ASC;

--RETO C
--IDENTIFICAR REGISTROS CON PORVEEDOR NULL O RATING NULL
SELECT
    COUNT(*) AS totalRegistros,
    SUM(CASE  WHEN  proveedor IS NULL OR rating IS NULL THEN  1 ELSE  0 END ) AS totalConAlgunNull,
    SUM(CASE  WHEN proveedor IS NULL THEN  1 ELSE 0 END ) AS sinProveedor,
    SUM(CASE  WHEN  rating IS NULL  THEN  1 ELSE  0 END ) AS sinRating
FROM PRODUCTO;

SELECT TOP 50  idOferta,nombre,categoria,marca,proveedor, rating,stock,ventas30dias,estado
FROM PRODUCTO
WHERE proveedor IS NULL
OR rating IS NULL;

--RETO D
--TRES CONSULTAS INCORRECTAS
--CONSULTA 01
SELECT  idOferta,nombre,proveedor
FROM PRODUCTO
WHERE  proveedor = NULL;

-- CONSULTA 02
SELECT  idOferta,nombre,categoria,estado,stock
FROM  PRODUCTO
WHERE  categoria = 'laptops' OR categoria ='tablets'
AND estado = ' ACTIVO' AND stock > 0;

-- CONSULTA 3
SELECT  TOP  10 idOferta, nombre,ventas30dias
FROM  PRODUCTO;

--RETO E
SELECT nombre,ventas30dias,
       CASE
           WHEN ventas30dias = 0 THEN 'SIN VENTA'
           WHEN ventas30dias BETWEEN 1 AND 10 THEN 'BAJA'
            WHEN ventas30dias BETWEEN 11 AND 40 THEN 'MEDIO'
            ELSE 'ALTA'
        END AS rotacion
FROM  PRODUCTO;

--RETO F

CREATE OR ALTER VIEW vw_AlertaReposicion
AS
SELECT idOferta, nombre, categoria, marca, stock, ventas30dias, proveedor
FROM PRODUCTO
WHERE estado = 'ACTIVO'
  AND stock BETWEEN 1 AND 10
  AND ventas30dias > 0;

--RETO G
SELECT TOP 5 nombre, categoria, precio, rating
FROM PRODUCTO
WHERE estado <> 'DESCONTINUADO'
  AND stock > 0
  AND rating IS NOT NULL
  AND categoria IN ('Groceries','Kitchen Accessories','Sports Accessories')
ORDER BY precio ASC;


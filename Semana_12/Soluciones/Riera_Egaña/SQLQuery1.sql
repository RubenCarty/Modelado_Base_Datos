CREATE DATABASE MBD_RIERA_12

USE MBD_RIERA_12

SELECT * FROM [dbo].[productos_nexomarket_50000]

SELECT COUNT(*) AS totalRegistros FROM PRODUCTO;
SELECT TOP 10 * FROM PRODUCTO;


--Mostrar productos ACTIVOS con stock. Después prueba una versión con OR y explica la diferencia.

SELECT idoferta, nombre, categoria, marca, stock, estado
FROM productos_nexomarket_50000
WHERE estado = 'Activo' AND stock > 0;

--LOS DOS SI O SI DEBEN CUMPLIR 
SELECT COUNT(*) AS conAND FROM productos_nexomarket_50000 WHERE estado = 'Activo' AND stock > 0;
--RESULTADO 37,335 FILAS


--BASTA QUE CON UNO SE CUMPLA 
SELECT COUNT(*) AS conOR FROM productos_nexomarket_50000 WHERE estado = 'Activo' OR stock > 0;
--RESULTADO 49,370 FILAS





--RETO 2 IN  
SELECT DISTINCT categoria FROM productos_nexomarket_50000 ORDER BY categoria; 


SELECT idoferta, nombre, categoria, marca, precio, stock
FROM productos_nexomarket_50000
WHERE categoria IN ('laptops', 'tablets', 'Smartphones');
--RESULTADO: 6,142 FILAS 


--RETO 3

SELECT idoferta, nombre, categoria, marca, precio, stock
FROM productos_nexomarket_50000
WHERE precio BETWEEN 1500 and 3000
ORDER BY precio;
--RESULTADO: 1,782 FILAS 



--RETO 4 
|
SELECT idoferta, nombre, categoria, marca, precio, stock
FROM productos_nexomarket_50000
WHERE nombre LIKE '%pro%';
--RESUNTADO: 1,536 FILAS

SELECT idoferta, nombre, categoria, marca, precio, stock
FROM productos_nexomarket_50000
WHERE nombre LIKE 'pro%';
--RESULTADO QUE COMIENZAN CON PRO: 256 FILAS

SELECT idoferta, nombre, categoria, marca, precio, stock
FROM productos_nexomarket_50000
WHERE nombre LIKE '%pro';
--RESULTADO QUE TERMINEN CON PRO: 505 FILAS


--RETO 5 
SELECT idoferta, nombre, proveedor
FROM productos_nexomarket_50000
WHERE proveedor is NULL;
--RESULTADO: 3,567 FILAS

--RETO 6 

SELECT  DISTINCT marca
FROM productos_nexomarket_50000
--RESULTADO: 64 SIN REPETIR 

--RETO 7 

SELECT TOP 10 idoferta, nombre, categoria, marca, precio, stock
FROM productos_nexomarket_50000
WHERE estado = 'activo' AND stock > 0
ORDER BY precio DESC;
--RESULTADO: 10 FILAS 

--RETO 8 

SELECT idoferta, nombre, categoria, precio, stock,
	CASE
		WHEN precio < 1500 THEN 'ECONOMICO'
		WHEN precio > 3000 THEN 'MEDIO'
		ELSE 'PREMIUM'
	END AS segmentoPrecio,
	CASE 
		WHEN stock = 0 THEN 'AGOTADO'
		WHEN stock BETWEEN 1 AND 10 THEN 'CRITICO'
		WHEN stock BETWEEN 11 AND 30 THEN 'BAJO'
		ELSE 'DISPONIBLE'
	END AS estadoStock
FROM productos_nexomarket_50000;

--RESULTADO: 50,000 FILAS




USE MBD_RIERA_12
GO

CREATE VIEW vw_DecisionRoom AS
SELECT
    idoferta, nombre,categoria, marca, precio, costo,stock,ventas30dias,rating,ciudad,
    CASE
        WHEN precio < 1500  THEN 'ECONOMICO'
        WHEN precio <= 3000 THEN 'MEDIO'
        ELSE 'PREMIUM'
    END AS segmentoPrecio,
    CASE
        WHEN stock = 0 THEN 'AGOTADO'
        WHEN stock BETWEEN 1 AND 10 THEN 'CRITICO'
        WHEN stock BETWEEN 11 AND 30 THEN 'BAJO'
        ELSE 'DISPONIBLE'
    END AS estadoStock,
    precio * stock AS valorInventario
FROM productos_nexomarket_50000
WHERE estado <> 'DESCONTINUADO';
GO

SELECT TOP 20 *
FROM vw_DecisionRoom
ORDER BY ventas30dias DESC;



SELECT TOP 10
    idoferta, nombre, categoria, marca, precio, stock, proveedor,
    CASE
        WHEN precio < 1500  THEN 'ECONOMICO'
        WHEN precio <= 3000 THEN 'MEDIO'
        ELSE 'PREMIUM'
    END AS segmentoPrecio
FROM productos_nexomarket_50000
WHERE categoria IN ('Laptops', 'Tablets')   
  AND precio BETWEEN 1500 AND 3000            
  AND stock > 0           
  AND nombre LIKE '%pro%'               
  AND proveedor IS NOT NULL                  
ORDER BY precio DESC;                         

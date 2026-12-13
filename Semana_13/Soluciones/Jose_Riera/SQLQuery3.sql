CREATE DATABASE NEXOMARKET;

SELECT 'CATALOGO_ERP'  AS tabla, COUNT(*) AS filas FROM CATALOGO_ERP
UNION ALL SELECT 'CATALOGO_WEB',  COUNT(*) FROM CATALOGO_WEB
UNION ALL SELECT 'CATEGORIA',     COUNT(*) FROM CATEGORIA
UNION ALL SELECT 'CLIENTE',       COUNT(*) FROM CLIENTE
UNION ALL SELECT 'DETALLE_PEDIDO',COUNT(*) FROM DETALLE_PEDIDO
UNION ALL SELECT 'MARCA',         COUNT(*) FROM MARCA
UNION ALL SELECT 'PEDIDO',        COUNT(*) FROM PEDIDO
UNION ALL SELECT 'PRECIO_TIENDA', COUNT(*) FROM PRECIO_TIENDA
UNION ALL SELECT 'PRODUCTO',      COUNT(*) FROM PRODUCTO
UNION ALL SELECT 'TIENDA',        COUNT(*) FROM TIENDA;


SELECT * FROM [dbo].[CATALOGO_ERP]
SELECT * FROM PEDIDO

--TIKET 1
--con duplicados 
SELECT TOP 20 p.NombreProducto, m.NombreMarca,
       c.NombreCategoria, t.NombreTienda, pt.Precio
FROM PRODUCTO AS p
INNER JOIN MARCA AS m          ON p.IDMarca = m.IDMarca
INNER JOIN CATEGORIA AS c      ON p.IDCategoria = c.IDCategoria
INNER JOIN PRECIO_TIENDA AS pt ON p.IDProducto = pt.IDProducto
INNER JOIN TIENDA AS t         ON pt.IDTienda = t.IDTienda
ORDER BY p.IDProducto, t.IDTienda;


--sin duplicados 
SELECT TOP 20 p.NombreProducto, m.NombreMarca,
       c.NombreCategoria, t.NombreTienda, pt.Precio
FROM PRODUCTO p
INNER JOIN MARCA m         ON p.IDMarca = m.IDMarca
INNER JOIN CATEGORIA c     ON p.IDCategoria = c.IDCategoria
INNER JOIN PRECIO_TIENDA pt ON p.IDProducto = pt.IDProducto
INNER JOIN TIENDA t        ON pt.IDTienda = t.IDTienda;

--TIKECT 2
-- InvestigaciOn A: categorías sin productos
SELECT c.IDCategoria, c.NombreCategoria
FROM CATEGORIA c
LEFT JOIN PRODUCTO p ON c.IDCategoria = p.IDCategoria
WHERE p.IDProducto IS NULL;

-- InvestigaciOn B: tiendas sin precios
SELECT t.IDTienda, t.NombreTienda
FROM TIENDA t
LEFT JOIN PRECIO_TIENDA pt ON t.IDTienda = pt.IDTienda
WHERE pt.IDPrecioTienda IS NULL;

--TIKECT 3 
-- Investigación A: conservar todas las tiendas
SELECT t.IDTienda, t.NombreTienda, pt.Precio
FROM PRECIO_TIENDA pt
RIGHT JOIN TIENDA t ON pt.IDTienda = t.IDTienda;

-- Reescritura invirtiendo las tablas
SELECT t.IDTienda, t.NombreTienda, pt.Precio
FROM TIENDA t
LEFT JOIN PRECIO_TIENDA pt ON t.IDTienda = pt.IDTienda;

-- Investigación B: conciliar y clasificar los catálogos
SELECT COALESCE(w.Codigo, e.Codigo) AS Codigo,
       w.Descripcion AS DescripcionWeb,
       e.Descripcion AS DescripcionERP,
       CASE
           WHEN w.Codigo IS NULL THEN 'SOLO ERP'
           WHEN e.Codigo IS NULL THEN 'SOLO WEB'
           ELSE 'EN AMBOS'
       END AS Clasificacion
FROM CATALOGO_WEB w
FULL OUTER JOIN CATALOGO_ERP e ON w.Codigo = e.Codigo
ORDER BY Codigo;


--TIKECT 4 
SELECT c.IDCliente, p.IDPedido
FROM CLIENTE c
LEFT JOIN PEDIDO p ON p.IDCliente = c.IDCliente
WHERE p.Estado = 'Entregado';


-- Propuesta corregida: el filtro va en el ON
SELECT c.IDCliente, p.IDPedido
FROM CLIENTE c
LEFT JOIN PEDIDO p
    ON p.IDCliente = c.IDCliente
   AND p.Estado = 'Entregado'
ORDER BY c.IDCliente;


--TIKECT 5 
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

-- 1) Medición inicial (activa Ctrl+M)
SELECT COUNT(*) AS TotalCoincidencias
FROM DETALLE_PEDIDO
WHERE IDProducto BETWEEN 101 AND 250;

-- 2) Mejora propuesta
CREATE NONCLUSTERED INDEX IX_DETALLE_PEDIDO_IDProducto
ON dbo.DETALLE_PEDIDO (IDProducto);

-- 3) Repite la misma consulta
SELECT COUNT(*) AS TotalCoincidencias
FROM DETALLE_PEDIDO
WHERE IDProducto BETWEEN 101 AND 250;

DROP INDEX IF EXISTS IX_DETALLE_PEDIDO_IDProducto ON dbo.DETALLE_PEDIDO;

--EXPERIMENTO 1 · Laboratorio presencial — rendimiento
--RETO A 
SELECT p.NombreProducto, c.NombreCategoria, m.NombreMarca, p.PrecioLista
FROM PRODUCTO p
INNER JOIN CATEGORIA c ON p.IDCategoria = c.IDCategoria
INNER JOIN MARCA m ON p.IDMarca = m.IDMarca
WHERE p.PrecioLista > 500
ORDER BY p.PrecioLista DESC;

--RETO B 
SELECT c.IDCliente, c.Nombre, c.Apellido
FROM CLIENTE c
LEFT JOIN PEDIDO p ON c.IDCliente = p.IDCliente
WHERE p.IDPedido IS NULL;

--RETO C 
-- CATEGORIA a la derecha
SELECT c.IDCategoria, c.NombreCategoria, p.IDProducto
FROM PRODUCTO p
RIGHT JOIN CATEGORIA c ON p.IDCategoria = c.IDCategoria;

-- Orden invertido
SELECT c.IDCategoria, c.NombreCategoria, p.IDProducto
FROM CATEGORIA c
LEFT JOIN PRODUCTO p ON c.IDCategoria = p.IDCategoria;

--RETO D 
SELECT COALESCE(w.Codigo, e.Codigo) AS Codigo,
       CASE WHEN w.Codigo IS NULL THEN 'SOLO ERP'
            WHEN e.Codigo IS NULL THEN 'SOLO WEB'
            ELSE 'EN AMBOS' END AS Procedencia
FROM CATALOGO_WEB w
FULL OUTER JOIN CATALOGO_ERP e ON w.Codigo = e.Codigo
ORDER BY Codigo;

--RETO E 

EXEC sp_helpindex 'dbo.PEDIDO';

SET STATISTICS IO ON;
SET STATISTICS TIME ON;
SELECT COUNT(*) AS TotalPedidos
FROM PEDIDO
WHERE IDCliente BETWEEN 5000 AND 5200;


CREATE NONCLUSTERED INDEX IX_PEDIDO_IDCliente ON dbo.PEDIDO (IDCliente);


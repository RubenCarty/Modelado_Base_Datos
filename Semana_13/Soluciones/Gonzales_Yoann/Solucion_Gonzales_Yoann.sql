
--VALIDACION DE BD
SELECT 'CATEGORIA' AS Tabla, COUNT(*) AS Filas FROM  CATEGORIA
UNION ALL SELECT 'MARCA', COUNT(*) FROM MARCA
UNION ALL SELECT 'TIENDA', COUNT(*) FROM TIENDA
UNION ALL SELECT 'CLIENTE', COUNT(*) FROM CLIENTE
UNION ALL SELECT 'PRODUCTO', COUNT(*) FROM PRODUCTO
UNION ALL SELECT  'PEDIDO', COUNT(*) FROM  PEDIDO
UNION ALL SELECT  'PRECIO_TIENDA', COUNT(*) FROM PRECIO_TIENDA
UNION ALL SELECT  'DETALLE_PEDIDO', COUNT(*) FROM DETALLE_PEDIDO
UNION ALL SELECT  'CATALOGO_WEB', COUNT(*) FROM CATALOGO_WEB
UNION ALL SELECT  'CATALOGO_ERP', COUNT(*) FROM CATALOGO_ERP

--TICKET 01
SELECT TOP (20)
    NombreProducto,NombreMarca,NombreCategoria,NombreTienda,Precio
FROM PRODUCTO AS P
INNER JOIN MARCA AS m   ON P.IDMarca = m.IDMarca
INNER JOIN CATEGORIA AS c   ON P.IDCategoria = c.IDCategoria
INNER JOIN PRECIO_TIENDA AS pt  ON P.IDProducto = pt.IDProducto
INNER JOIN TIENDA AS t  ON pt.IDTienda = t.IDTienda
ORDER BY p.IDProducto,t.IDTienda;

--TICKET 02
--CONSULTA 01

SELECT c.IDCategoria, c.NombreCategoria
FROM CATEGORIA AS c
LEFT JOIN PRODUCTO AS p ON c.IDCategoria = p.IDCategoria
WHERE p.IDProducto IS NULL
ORDER BY c.IDCategoria;

--CONSULTA 02

SELECT t.IDTienda, t.NombreTienda
FROM TIENDA AS t
LEFT JOIN PRECIO_TIENDA AS pt ON t.IDTienda = pt.IDTienda
WHERE pt.IDPrecioTienda IS NULL
ORDER BY t.IDTienda;

--TICKET 03
--INVESTIGACION 01
SELECT t.IDTienda,t.NombreTienda, pt.Precio
FROM PRECIO_TIENDA AS pt
RIGHT JOIN TIENDA AS t ON pt.IDTienda = t.IDTienda
ORDER BY t.IDTienda;

--REESCRIBIENDO CON LEFT JOIN
SELECT t.IDTienda, t.NombreTienda, pt.Precio
FROM TIENDA AS t
LEFT JOIN PRECIO_TIENDA AS pt ON t.IDTienda = pt.IDTienda
ORDER BY t.IDTienda;

--INVESTIGACION 02
SELECT
    COALESCE(w.Codigo,e.Codigo) AS codigo,
    w.Descripcion AS DescripcionWeb,
    e.Descripcion AS DescipcionERP,
    CASE
        WHEN w.Codigo IS NOT NULL AND e.Codigo IS NOT NULL THEN 'EN AMBOS SISTEMAS'
        WHEN w.Codigo IS NOT NULL THEN 'SOLO WEB'
        ELSE 'SOLO ERP'
    END AS EstadoConciliacion
FROM CATALOGO_WEB AS w
FULL OUTER JOIN CATALOGO_ERP AS e ON w.Codigo = e.Codigo
ORDER BY EstadoConciliacion, Codigo;

--TICKET 04
--consulta original

SELECT c.IDCliente, p.IDPedido
FROM CLIENTE c
LEFT JOIN PEDIDO p ON p.IDCliente = c.IDCliente
WHERE p.Estado = 'Entregado';

--PROPUESTA DE CORREGIDA
SELECT c.IDCliente, c.Nombre, c.Apellido, p.IDPedido, p.Estado
FROM dbo.CLIENTE AS c
LEFT JOIN dbo.PEDIDO AS p
    ON c.IDCliente = p.IDCliente AND p.Estado = 'Entregado'
ORDER BY c.IDCliente;

--TICKET 05
--Consulta real
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT COUNT(*) AS TotalCoincidencias
FROM dbo.DETALLE_PEDIDO
WHERE IDProducto BETWEEN 101 AND 250;

--indice correcto creado
CREATE NONCLUSTERED INDEX IX_DETALLE_PEDIDO_IDProducto
ON dbo.DETALLE_PEDIDO (IDProducto);

--eliminar indice
DROP INDEX IX_DETALLE_PEDIDO_IDProducto ON dbo.DETALLE_PEDIDO;

--MISION EXPRESS
--CREACION DE VIEW
CREATE OR ALTER VIEW dbo.vw_Marketplace360
AS
SELECT
    p.IDProducto, p.NombreProducto, p.PrecioLista, p.StockGeneral,
    m.NombreMarca,
    c.IDCategoria, c.NombreCategoria,
    t.IDTienda, t.NombreTienda, t.Ciudad,
    pt.Precio AS PrecioTienda, pt.StockTienda
FROM dbo.PRODUCTO AS p
INNER JOIN dbo.MARCA AS m     ON p.IDMarca = m.IDMarca
INNER JOIN dbo.CATEGORIA AS c ON p.IDCategoria = c.IDCategoria
LEFT JOIN dbo.PRECIO_TIENDA AS pt ON p.IDProducto = pt.IDProducto
LEFT JOIN dbo.TIENDA AS t         ON pt.IDTienda = t.IDTienda;
GO

--trabajo autonomo
--reto A
SELECT p.NombreProducto, c.NombreCategoria, m.NombreMarca, p.PrecioLista
FROM PRODUCTO AS p
INNER JOIN CATEGORIA AS c ON P.IDCategoria = C.IDCategoria
INNER JOIN  MARCA AS m ON p.IDMarca = m.IDMarca
WHERE  p.PrecioLista > 500
ORDER BY p.PrecioLista DESC;

--RETO B
SELECT c.IDCliente, c.Nombre, c.Apellido
FROM dbo.CLIENTE AS c
LEFT JOIN dbo.PEDIDO AS p ON c.IDCliente = p.IDCliente
WHERE p.IDPedido IS NULL;

--RETO C
SELECT c.IDCategoria, c.NombreCategoria
FROM dbo.PRODUCTO AS p
RIGHT JOIN dbo.CATEGORIA AS c ON p.IDCategoria = c.IDCategoria
WHERE p.IDProducto IS NULL
ORDER BY c.IDCategoria;

SELECT c.IDCategoria, c.NombreCategoria
FROM dbo.CATEGORIA AS c
LEFT JOIN dbo.PRODUCTO AS p ON c.IDCategoria = p.IDCategoria
WHERE p.IDProducto IS NULL
ORDER BY c.IDCategoria;

--RETO D
SELECT
    COALESCE(w.Codigo, e.Codigo) AS Codigo,
    w.Descripcion AS DescripcionWeb,
    e.Descripcion AS DescripcionERP,
    CASE
        WHEN w.Codigo IS NOT NULL AND e.Codigo IS NOT NULL THEN 'EN AMBOS SISTEMAS'
        WHEN w.Codigo IS NOT NULL THEN 'SOLO WEB'
        ELSE 'SOLO ERP'
    END AS EstadoConciliacion
FROM dbo.CATALOGO_WEB AS w
FULL OUTER JOIN dbo.CATALOGO_ERP AS e ON w.Codigo = e.Codigo
ORDER BY EstadoConciliacion, Codigo;

--RETO E
EXEC sp_helpindex 'dbo.PEDIDO';

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT COUNT(*) AS TotalPedidos
FROM dbo.PEDIDO
WHERE IDCliente BETWEEN 5000 AND 5200;

CREATE NONCLUSTERED INDEX IX_PEDIDO_IDCliente
ON dbo.PEDIDO (IDCliente);

SELECT COUNT(*) AS TotalPedidos
FROM dbo.PEDIDO
WHERE IDCliente BETWEEN 5000 AND 5200;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

DROP INDEX IX_PEDIDO_IDCliente ON dbo.PEDIDO;

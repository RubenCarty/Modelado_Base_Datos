---ticket 1------
SELECT TOP 20 p.NombreProducto, m.NombreMarca,
       c.NombreCategoria, t.NombreTienda, pt.Precio
FROM PRODUCTO p
INNER JOIN MARCA m ON m.IDMarca = p.IDMarca
INNER JOIN CATEGORIA c ON c.IDCategoria = p.IDCategoria
INNER JOIN PRECIO_TIENDA pt ON pt.IDProducto = p.IDProducto
INNER JOIN TIENDA t ON t.IDTienda = pt.IDTienda;

---ticket2-----
-- Investigación A: categorías sin productos
SELECT c.IDCategoria, c.NombreCategoria
FROM CATEGORIA c
LEFT JOIN PRODUCTO p ON p.IDCategoria = c.IDCategoria
WHERE p.IDProducto IS NULL;

-- Investigación B: tiendas sin precios
SELECT t.IDTienda, t.NombreTienda
FROM TIENDA t
LEFT JOIN PRECIO_TIENDA pt ON pt.IDTienda = t.IDTienda
WHERE pt.IDTienda IS NULL;

---ticket3-----
-- Investigación A: conservar todas las tiendas
SELECT t.IDTienda, t.NombreTienda, pt.Precio
FROM PRECIO_TIENDA pt
RIGHT JOIN TIENDA t ON t.IDTienda = pt.IDTienda;

-- Reescritura invirtiendo las tablas (mismo resultado)
SELECT t.IDTienda, t.NombreTienda, pt.Precio
FROM TIENDA t
LEFT JOIN PRECIO_TIENDA pt ON pt.IDTienda = t.IDTienda;

-- Investigación B: conciliar dos catálogos
SELECT COALESCE(w.Codigo, e.Codigo) AS Codigo,
       w.Descripcion AS DescripcionWeb,
       e.Descripcion AS DescripcionERP,
       CASE
           WHEN w.Codigo IS NOT NULL AND e.Codigo IS NOT NULL THEN 'En los dos sistemas'
           WHEN w.Codigo IS NOT NULL THEN 'Solo en WEB'
           ELSE 'Solo en ERP'
       END AS Situacion
FROM CATALOGO_WEB w
FULL OUTER JOIN CATALOGO_ERP e ON e.Codigo = w.Codigo;

---ticket4----
-- Consulta original (con error)
SELECT c.IDCliente, p.IDPedido
FROM CLIENTE c
LEFT JOIN PEDIDO p ON p.IDCliente = c.IDCliente
WHERE p.Estado = 'Entregado';

-- Propuesta corregida
SELECT c.IDCliente, p.IDPedido
FROM CLIENTE c
LEFT JOIN PEDIDO p ON p.IDCliente = c.IDCliente
                   AND p.Estado = 'Entregado';


---ticket5----
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT COUNT(*) AS TotalCoincidencias
FROM DETALLE_PEDIDO
WHERE IDProducto BETWEEN 101 AND 250;

-- Índice propuesto
CREATE NONCLUSTERED INDEX IX_Detalle_PorProducto
ON dbo.DETALLE_PEDIDO(IDProducto);

-- Repito la MISMA consulta
SELECT COUNT(*) AS TotalCoincidencias
FROM DETALLE_PEDIDO
WHERE IDProducto BETWEEN 101 AND 250;

-- Para deshacer la prueba
DROP INDEX IX_Detalle_PorProducto ON dbo.DETALLE_PEDIDO;


---mision expres----
-- Productos por categoría y precio medio de tienda
SELECT NombreCategoria,
       COUNT(DISTINCT IDProducto) AS Productos,
       CAST(AVG(PrecioTienda) AS DECIMAL(12,2)) AS PrecioPromedioTienda
FROM dbo.vw_Marketplace360
GROUP BY NombreCategoria
ORDER BY Productos DESC;

-- Comprobar que el conteo no se infla
SELECT COUNT(*) AS FilasDeLaVista,
       COUNT(DISTINCT IDProducto) AS ProductosUnicos
FROM dbo.vw_Marketplace360;


--- reto A---
SELECT p.NombreProducto, p.PrecioLista, c.NombreCategoria, m.NombreMarca
FROM PRODUCTO p
INNER JOIN CATEGORIA c ON c.IDCategoria = p.IDCategoria
INNER JOIN MARCA m ON m.IDMarca = p.IDMarca
WHERE p.PrecioLista > 500
ORDER BY p.PrecioLista DESC;

---RETO B--
SELECT c.IDCliente, c.NombreCliente
FROM CLIENTE c
LEFT JOIN PEDIDO p ON p.IDCliente = c.IDCliente
WHERE p.IDPedido IS NULL;

---RETO C---
-- Con CATEGORIA a la derecha
SELECT c.IDCategoria, c.NombreCategoria, COUNT(p.IDProducto) AS Productos
FROM PRODUCTO p
RIGHT JOIN CATEGORIA c ON c.IDCategoria = p.IDCategoria
GROUP BY c.IDCategoria, c.NombreCategoria;

-- Invirtiendo el orden de las tablas
SELECT c.IDCategoria, c.NombreCategoria, COUNT(p.IDProducto) AS Productos
FROM CATEGORIA c
LEFT JOIN PRODUCTO p ON p.IDCategoria = c.IDCategoria
GROUP BY c.IDCategoria, c.NombreCategoria;

--RETO D----
SELECT COALESCE(w.Codigo, e.Codigo) AS Codigo,
       w.Descripcion AS DescripcionWeb,
       e.Descripcion AS DescripcionERP,
       CASE
           WHEN w.Codigo IS NOT NULL AND e.Codigo IS NOT NULL THEN 'Coincide en WEB y ERP'
           WHEN w.Codigo IS NOT NULL THEN 'Solo en WEB'
           ELSE 'Solo en ERP'
       END AS Procedencia
FROM CATALOGO_WEB w
FULL OUTER JOIN CATALOGO_ERP e ON e.Codigo = w.Codigo
ORDER BY Procedencia, Codigo;


---- RETO E ---
-- 1. Ver los índices que ya existen en PEDIDO
EXEC sp_helpindex 'dbo.PEDIDO';

-- 2. Consulta evaluada (pedidos por intervalo de clientes)
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT IDCliente, COUNT(*) AS Pedidos
FROM PEDIDO
WHERE IDCliente BETWEEN 20 AND 80
GROUP BY IDCliente;

-- 3. Índice propuesto (solo si no existe uno igual sobre IDCliente)
CREATE NONCLUSTERED INDEX IX_Pedido_ClienteRango
ON dbo.PEDIDO(IDCliente);

-- 4. Repito la misma consulta y comparo

-- Para deshacer la prueba
DROP INDEX IX_Pedido_ClienteRango ON dbo.PEDIDO;




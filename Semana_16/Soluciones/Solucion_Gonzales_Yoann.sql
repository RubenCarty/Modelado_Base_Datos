--rubro escogido: farmacia
--Nombre de la empleza FarmaTotal

--Verificar insercion de datos
USE TiendaYa360

SELECT 'CATEGORIA'      AS Tabla, COUNT(*) AS TotalRegistros FROM dbo.CATEGORIA
UNION ALL
SELECT 'PRODUCTO'       AS Tabla, COUNT(*) AS TotalRegistros FROM dbo.PRODUCTO
UNION ALL
SELECT 'CLIENTE'        AS Tabla, COUNT(*) AS TotalRegistros FROM dbo.CLIENTE
UNION ALL
SELECT 'EMPLEADO'       AS Tabla, COUNT(*) AS TotalRegistros FROM dbo.EMPLEADO
UNION ALL
SELECT 'PEDIDO'         AS Tabla, COUNT(*) AS TotalRegistros FROM dbo.PEDIDO
UNION ALL
SELECT 'DETALLE_PEDIDO' AS Tabla, COUNT(*) AS TotalRegistros FROM dbo.DETALLE_PEDIDO;


--Fase 01
    -- (a) Restricción CHECK que impide precio de venta menor o igual al costo

ALTER TABLE dbo.PRODUCTO
ADD CONSTRAINT CK_PRODUCTO_PRECIO_COSTO CHECK (precio >= costo);

-- (b) Restricción UNIQUE sobre el correo del cliente

ALTER TABLE dbo.CLIENTE
ADD CONSTRAINT UQ_CLIENTE_CORREO UNIQUE (correo);


--(c) Columna nueva propia del rubro Farmacia: fechaVencimiento

ALTER TABLE dbo.PRODUCTO
    ADD fechaVencimiento DATE NULL;

--Pruebas de fallo
--Prueba 01: Viola CHECK

INSERT INTO PRODUCTO (idProducto, nombreProducto, idCategoria, costo, precio, stock, estado)
    VALUES (991, N'Jarabe Prueba Error Precio', 10, 45.00, 30.00, 10, 'ACTIVO');

--Prueba 02:Violacion de UNIQUE

INSERT INTO dbo.CLIENTE (idCliente, nombre, apellido, ciudad, correo, fechaRegistro, segmento)
    VALUES (991, N'Prueba', N'Duplicado', N'Lima', N'cliente001@tiendaya.pe', '2026-12-19', 'Regular');



--Fase 02
-- Inserción de 1 categoría nueva y 5 productos nuevos del rubro Farmacia

INSERT INTO dbo.CATEGORIA (idCategoria, nombreCategoria, descripcion, activo)
VALUES (16, N'Suplementos y Vitaminas', N'Línea de vitaminas, minerales y suplementos nutricionales', 1);

INSERT INTO dbo.PRODUCTO (idProducto, nombreProducto, idCategoria, costo, precio, stock, estado, fechaVencimiento)
VALUES (46, N'Paracetamol 500mg Caja x 100', 10, 12.50, 22.00, 80, 'ACTIVO', '2028-06-30');

INSERT INTO dbo.PRODUCTO (idProducto, nombreProducto, idCategoria, costo, precio, stock, estado, fechaVencimiento)
VALUES (47, N'Amoxicilina 500mg Blíster x 10', 10, 8.40, 16.50, 45, 'ACTIVO', '2027-11-15');


INSERT INTO dbo.PRODUCTO (idProducto, nombreProducto, idCategoria, costo, precio, stock, estado, fechaVencimiento)
VALUES (48, N'Vitamina C + Zinc Efervescente x 20', 16, 18.00, 34.90, 60, 'ACTIVO', '2028-03-20');

INSERT INTO dbo.PRODUCTO (idProducto, nombreProducto, idCategoria, costo, precio, stock, estado, fechaVencimiento)
VALUES (49, N'Colágeno Hidrolizado Pote 300g', 16, 48.00, 89.00, 25, 'ACTIVO', '2027-09-10');

INSERT INTO dbo.PRODUCTO (idProducto, nombreProducto, idCategoria, costo, precio, stock, estado, fechaVencimiento)
VALUES (50, N'Multivitamínico Adulto Mayor x 60', 16, 35.00, 64.50, 18, 'ACTIVO', '2027-05-01');



--(a) Actualizar el stock de 3 productos simulando una venta

UPDATE dbo.PRODUCTO
SET stock = stock - CASE idProducto
    WHEN 46 THEN 5
    WHEN 47 THEN 3
    WHEN 48 THEN 4
END
WHERE idProducto IN (46, 47, 48)
  AND stock >= CASE idProducto
      WHEN 46 THEN 5
      WHEN 47 THEN 3
      WHEN 48 THEN 4
  END;

SELECT idProducto, nombreProducto, stock AS StockDespues
FROM dbo.PRODUCTO
WHERE idProducto IN (46, 47, 48)
ORDER BY idProducto;
GO

-- 2(b) Identificar y corregir cliente(s) con espacios de más en nombre/apellido

UPDATE dbo.CLIENTE
SET
    nombre = LTRIM(RTRIM(nombre)),
    apellido = LTRIM(RTRIM(apellido))
WHERE nombre LIKE ' %' OR nombre LIKE '% '
   OR apellido LIKE ' %' OR apellido LIKE '% ';

SELECT
    idCliente,
    CONCAT('[', nombre, ']') AS NombreDespues,
    CONCAT('[', apellido, ']') AS ApellidoDespues,
    DATALENGTH(nombre) AS BytesNombreDespues,
    DATALENGTH(apellido) AS BytesApellidoDespues
FROM dbo.CLIENTE
WHERE idCliente IN (7, 23);

--(c) DELETE controlado sobre un registro de prueba insertado por nosotros

INSERT INTO dbo.PRODUCTO (idProducto, nombreProducto, idCategoria, costo, precio, stock, estado, fechaVencimiento)
    VALUES (999, N'Producto Prueba Temporal FarmaSalud', 16, 10.00, 20.00, 1, 'ACTIVO', '2027-12-31');

DELETE FROM dbo.PRODUCTO
WHERE idProducto = 999;


--Fase 03
--Consulta 1
-- Permite al químico farmacéutico o jefe de compras generar órdenes de
-- reposición urgente para medicamentos/suplementos con stock <= 15 y retirar de vitrina los descontinuados

SELECT
    P.idProducto,
    P.nombreProducto,
    C.nombreCategoria,
    P.stock,
    P.estado,
    P.fechaVencimiento
FROM dbo.PRODUCTO P
INNER JOIN dbo.CATEGORIA C ON P.idCategoria = C.idCategoria
WHERE (P.idCategoria IN (10, 2, 16) AND P.stock <= 15)
   OR P.estado = 'DESCONTINUADO'
ORDER BY P.estado DESC, P.stock ASC;

--Consulta 2
-- Decisión de negocio: Identifica los medicamentos y suplementos de ticket accesible con mayor
-- margen porcentual para priorizarlos en campañas de venta sugerida en mostrador.

SELECT
    P.idProducto,
    P.nombreProducto,
    C.nombreCategoria,
    P.costo,
    P.precio,
    (P.precio - P.costo) AS MargenUnitario,
    CAST(((P.precio - P.costo) * 100.0) / P.precio AS DECIMAL(5,2)) AS PorcentajeMargen
FROM dbo.PRODUCTO P
INNER JOIN dbo.CATEGORIA C ON P.idCategoria = C.idCategoria
WHERE P.idCategoria IN (10, 2, 16)
  AND P.precio BETWEEN 15.00 AND 180.00
  AND P.estado = 'ACTIVO'
ORDER BY PorcentajeMargen DESC;

--Consulta 3
-- Decisión de negocio: Facilita a los vendedores y área de almacén ubicar líneas terapéuticas
-- específicas (tabletas 500mg, vitaminas, línea Farm) y revisar su vigencia y stock disponible

SELECT
    P.idProducto,
    P.nombreProducto,
    C.nombreCategoria,
    P.precio,
    P.stock,
    P.fechaVencimiento
FROM dbo.PRODUCTO P
INNER JOIN dbo.CATEGORIA C ON P.idCategoria = C.idCategoria
WHERE P.nombreProducto LIKE N'%500mg%'
   OR P.nombreProducto LIKE N'%Vitamina%'
   OR P.nombreProducto LIKE N'%Colágeno%'
   OR P.nombreProducto LIKE N'%Farm%'
ORDER BY P.fechaVencimiento ASC, P.nombreProducto ASC;

--Consulta 4
-- Cortes justificados para botica peruana: < S/ 30 (ECONÓMICO: genéricos y toma rápida),
-- S/ 30 a S/ 120 (MEDIO: vitaminas y cuidado personal), > S/ 120 (PREMIUM: tratamientos especializados).
-- Decisión de negocio: Permite diseñar descuentos por volumen en productos económicos y promociones
-- de fidelización o cuotas/paquetes en líneas premium.

SELECT
    P.idProducto,
    P.nombreProducto,
    C.nombreCategoria,
    P.precio,
    CASE
        WHEN P.precio < 30.00 THEN 'ECONÓMICO'
        WHEN P.precio BETWEEN 30.00 AND 120.00 THEN 'MEDIO'
        ELSE 'PREMIUM'
    END AS segmentoPrecio,
    P.stock,
    CASE
        WHEN P.stock = 0 THEN 'AGOTADO'
        WHEN P.stock <= 15 THEN 'STOCK CRÍTICO'
        ELSE 'STOCK ÓPTIMO'
    END AS nivelStock
FROM dbo.PRODUCTO P
INNER JOIN dbo.CATEGORIA C ON P.idCategoria = C.idCategoria
WHERE P.idCategoria IN (10, 2, 16)
  AND P.estado = 'ACTIVO'
ORDER BY P.precio DESC;

--Consulta 5
-- Evalúa la adopción de pedidos por App y Web durante Q4 2026 en entregas
-- completadas o en ruta, para asignar mayor capacidad de motorizados de delivery en ciudades clave.

SELECT
    PE.idPedido,
    CONCAT(LTRIM(RTRIM(CL.nombre)), ' ', LTRIM(RTRIM(CL.apellido))) AS Cliente,
    CL.ciudad,
    PE.fechaPedido,
    PE.canal,
    PE.estado,
    CASE PE.canal
        WHEN 'App' THEN 'Canal Móvil Prioritario'
        WHEN 'Web' THEN 'E-Commerce Web'
        ELSE 'Otro Canal'
    END AS TipoCanalDigital
FROM dbo.PEDIDO PE
INNER JOIN dbo.CLIENTE CL ON PE.idCliente = CL.idCliente
WHERE PE.fechaPedido BETWEEN '2026-10-01' AND '2026-12-19'
  AND PE.canal IN ('App', 'Web')
  AND PE.estado IN ('Enviado', 'Entregado')
ORDER BY PE.fechaPedido DESC, PE.idPedido DESC;

--Fase 04
--(a) Reporte con INNER JOIN combinando PRODUCTO, CATEGORIA y DETALLE_PEDIDO

SELECT
    CA.nombreCategoria,
    P.idProducto,
    P.nombreProducto,
    COUNT(D.idDetalle) AS LineasDetalle,
    SUM(D.cantidad) AS UnidadesVendidas,
    CAST(SUM((D.cantidad * D.precioUnitario) - D.descuento) AS DECIMAL(12,2)) AS ImporteNetoTotal
FROM dbo.DETALLE_PEDIDO D
INNER JOIN dbo.PRODUCTO P   ON D.idProducto = P.idProducto
INNER JOIN dbo.CATEGORIA CA ON P.idCategoria = CA.idCategoria
GROUP BY CA.nombreCategoria, P.idProducto, P.nombreProducto
ORDER BY ImporteNetoTotal DESC;

--(b) Consulta con LEFT JOIN que muestre TODOS los clientes, tengan o no pedidos

SELECT
    C.idCliente,
    CONCAT(LTRIM(RTRIM(C.nombre)), ' ', LTRIM(RTRIM(C.apellido))) AS NombreCliente,
    C.ciudad,
    C.segmento,
    COUNT(PE.idPedido) AS TotalPedidos,
    MAX(PE.fechaPedido) AS FechaUltimoPedido
FROM dbo.CLIENTE C
LEFT JOIN dbo.PEDIDO PE ON C.idCliente = PE.idCliente
GROUP BY C.idCliente, C.nombre, C.apellido, C.ciudad, C.segmento
ORDER BY TotalPedidos ASC, C.idCliente ASC;

--(c) Consulta con LEFT JOIN que muestre TODAS las categorías, incluidas las sin productos
SELECT
    CA.idCategoria,
    CA.nombreCategoria,
    CA.activo,
    COUNT(P.idProducto) AS CantidadProductos
FROM dbo.CATEGORIA CA
LEFT JOIN dbo.PRODUCTO P ON CA.idCategoria = P.idCategoria
GROUP BY CA.idCategoria, CA.nombreCategoria, CA.activo
ORDER BY CantidadProductos ASC, CA.idCategoria ASC;

--Fase 05
--Consulta 1

SELECT
    C.idCliente,
    CONCAT(C.nombre, ' ', C.apellido) AS Cliente,
    C.ciudad,
    C.segmento
FROM dbo.CLIENTE C
WHERE EXISTS (
    SELECT 1
    FROM dbo.PEDIDO P
    WHERE P.idCliente = C.idCliente
      AND P.estado = 'Entregado'
)
ORDER BY C.idCliente;

--Consulta 2
SELECT
    P.idProducto,
    P.nombreProducto,
    C.nombreCategoria,
    P.stock,
    P.estado,
    P.fechaVencimiento
FROM dbo.PRODUCTO P
INNER JOIN dbo.CATEGORIA C ON P.idCategoria = C.idCategoria
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.DETALLE_PEDIDO D
    INNER JOIN dbo.PEDIDO PE ON D.idPedido = PE.idPedido
    WHERE D.idProducto = P.idProducto
      AND PE.fechaPedido >= DATEADD(DAY, -90, CAST(GETDATE() AS DATE))
)
ORDER BY P.idProducto;

--Consulta 3
SELECT
    idCliente,
    CONCAT(nombre, ' ', apellido) AS NombreActual,
    UPPER(CONCAT(LTRIM(RTRIM(nombre)), ' ', LTRIM(RTRIM(apellido)))) AS NombreNormalizado,
    LOWER(LTRIM(RTRIM(correo))) AS CorreoNormalizado,
    ciudad
FROM dbo.CLIENTE
ORDER BY idCliente;
GO

--Consulta 4
    SELECT
        idPedido,
        idCliente,
        fechaPedido AS FechaOriginalISO,
        CONVERT(VARCHAR(10), fechaPedido, 103) AS FechaFormatoPeru,
        estado,
        canal
    FROM dbo.PEDIDO
    ORDER BY fechaPedido DESC, idPedido DESC;
    GO

--Fase 06
CREATE OR ALTER VIEW dbo.vw_TiendaYa360
AS
SELECT
    D.idDetalle,
    PE.idPedido,
    C.idCliente,
    P.idProducto,
    CA.idCategoria,
    P.nombreProducto,
    CA.nombreCategoria AS categoria,
    P.fechaVencimiento,
    UPPER(CONCAT(LTRIM(RTRIM(C.nombre)), ' ', LTRIM(RTRIM(C.apellido)))) AS nombreCompletoCliente,
    C.ciudad,
    C.segmento AS segmentoCliente,
    PE.fechaPedido,
    PE.estado,
    PE.canal,
    D.cantidad,
    D.precioUnitario,
    D.descuento,
    CAST((D.cantidad * D.precioUnitario) - D.descuento AS DECIMAL(12,2)) AS importe
FROM dbo.DETALLE_PEDIDO D
INNER JOIN dbo.PEDIDO PE    ON D.idPedido = PE.idPedido
INNER JOIN dbo.CLIENTE C    ON PE.idCliente = C.idCliente
INNER JOIN dbo.PRODUCTO P   ON D.idProducto = P.idProducto
INNER JOIN dbo.CATEGORIA CA ON P.idCategoria = CA.idCategoria;


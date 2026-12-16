--Verificar importacion de los datos
SELECT
    (SELECT COUNT(*)FROM Cliente) AS Cliente,
    (SELECT COUNT(*)FROM DetallePedido) AS DetallePedido,
    (SELECT COUNT(*)FROM Empleado) AS Empleado,
    (SELECT COUNT(*)FROM Pedido) AS Pedido,
    (SELECT COUNT(*)FROM Producto) AS Producto;
GO

--Sección 1
--Cliente con pedido usando IN
SELECT  idCliente,nombre FROM Cliente
WHERE idCliente IN (SELECT idCliente FROM Pedido);

--Cliente con pedido usando EXISTS
SELECT  idCliente, nombre
FROM Cliente C
WHERE EXISTS(SELECT 1 FROM Pedido P WHERE P.idCliente = C.idCliente);

--Modificacion de Filtro
SELECT  idCliente,nombre,ciudad
FROM Cliente C
WHERE ciudad = 'Lima'
AND EXISTS(SELECT 1 FROM Pedido P WHERE P.idPedido = C.idCliente);

--Seccion 2
--Consulta de referencia
SELECT idPedido,fechaPedido,
       DAY(fechaPedido) AS Dia,
       MONTH(fechaPedido) AS Mes,
       YEAR(fechaPedido) AS Anio
FROM Pedido
WHERE YEAR(fechaPedido) = 2026;

--Modificacion de filtro
SELECT idPedido,
       fechaPedido,
       DAY(fechaPedido) AS Dia,
       MONTH(fechaPedido) AS Mes,
       YEAR(fechaPedido) AS Anio
FROM Pedido
WHERE YEAR(fechaPedido)=2026
AND MONTH(fechaPedido)=10;

--Seccion 3
--Consulta de referencia
SELECT idCliente,
       nombre,
       fechaRegistro,
       GETDATE() AS FechaActual,
       DATEADD(DAY ,30,fechaRegistro) AS FechaSeguimiento,
       DATEDIFF(DAY ,fechaRegistro,GETDATE()) AS DiasRegistrado
from Cliente;

--Modificacion
SELECT idCliente,
       nombre,fechaRegistro,
       DATEADD(DAY,30,fechaRegistro) AS FechaSeguimietno,
       DATEDIFF(DAY ,fechaRegistro,GETDATE()) AS DiasRegistado
FROM Cliente
WHERE DATEDIFF(DAY , fechaRegistro,GETDATE()) <=30;

--Seccion 4
--Consulta de referencia
SELECT idCliente,
       CONCAT(nombre, ' ', apellido) AS nombreCompleto,
       LEN(nombre) AS longitudNombre,
       SUBSTRING(nombre,1,3) AS Prefijo
FROM  Cliente;

--Modificación
SELECT idCliente,
       CONCAT(nombre, ' ',apellido) AS NombreCompleto,
       LEN(nombre) AS longitudNombre,
       SUBSTRING(nombre,1,3) AS Prefijo
FROM  Cliente
WHERE LEN(TRIM(nombre)) <=3;

--Seccion 5
--Consulta de referencia
SELECT idCliente,
    UPPER(LTRIM(RTRIM(nombre))) AS NombreNomalizado,
    LOWER(LTRIM(RTRIM(correo))) AS CorreoNormalizado,
    LTRIM(RTRIM(ciudad)) AS CiudadLimpia
from Cliente;

--Modificacion
SELECT idCliente,
       nombre AS NombreOriginal,
       UPPER(TRIM(nombre)) AS NombreNormalizado,
       ciudad AS  CiudadOriginal,
       TRIM(ciudad) AS CiudadLimpia
FROM Cliente
WHERE nombre <> TRIM(nombre) OR DATALENGTH(nombre) <> DATALENGTH(RTRIM(nombre))
OR ciudad <> TRIM(ciudad) OR DATALENGTH(ciudad) <> DATALENGTH(RTRIM(ciudad));

--Seccion 6
--Consulta de referencia
SELECT idProducto,
       nombreProducto,
       CAST(precio AS DECIMAL(12,2)) AS PrecioDecimal,
       CONVERT(VARCHAR(20), precio) AS PrecioTexto
FROM Producto

SELECT idPedido,
       CONVERT(VARCHAR(10),fechaPedido, 103) AS FechaDDMMYYYY
FROM Pedido;

--Modificacion
SELECT idProducto,
       nombreProducto,
       CAST(precio AS DECIMAL(12,2)) AS PrecioDecimal,
       CONVERT(VARCHAR(20), precio) AS PrecioTexto
FROM Producto
WHERE  precio >1000;

SELECT idPedido,
       estado,
       CONVERT(VARCHAR(10),fechaPedido, 103) AS FechaDDMMYYYY
FROM Pedido
WHERE estado = 'Pendiente';

--seccion 7
--Consulta de referencia
SELECT C.idCliente,
       UPPER(CONCAT(LTRIM(RTRIM(C.nombre)), ' ', LTRIM(RTRIM(C.apellido)))) AS Cliente,
       CONVERT(VARCHAR(10), C.fechaRegistro, 103)                           AS Registro,
       DATEDIFF(DAY, C.fechaRegistro, GETDATE())                            AS DiasRegistrado
FROM dbo.Cliente C
WHERE EXISTS (SELECT 1
              FROM dbo.Pedido P
              WHERE P.idCliente = C.idCliente
                AND P.fechaPedido >= DATEADD(DAY, -365, GETDATE()));

--Modificacion
SELECT C.idCliente,
       UPPER(CONCAT(LTRIM(RTRIM(C.nombre)), ' ', LTRIM(RTRIM(C.apellido)))) AS Cliente,
       CONVERT(VARCHAR(10), C.fechaRegistro, 103)                           AS Registro,
       DATEDIFF(DAY, C.fechaRegistro, GETDATE())                            AS DiasRegistrado
FROM dbo.Cliente C
WHERE NOT EXISTS (SELECT 1
                  FROM dbo.Pedido P
                  WHERE P.idCliente = C.idCliente
                    AND P.fechaPedido >= DATEADD(DAY, -365, GETDATE()));

--Trabajo Automo
--Replica 1
SELECT  Pr.idProducto,
        UPPER(Pr.nombreProducto) AS NombreProducto
FROM Producto Pr
WHERE Pr.idProducto IN (SELECT DP.idProducto
                        FROM DetallePedido DP
                        INNER JOIN dbo.Pedido Pe on Pe.idPedido = DP.idPedido
                        WHERE YEAR(Pe.fechaPedido) = 2026)
ORDER BY Pr.idProducto;

--Replica 2
SELECT C.idCliente,
       CONCAT(LTRIM(RTRIM(C.nombre)), ' ', LTRIM(RTRIM(C.apellido))) AS NombreCompleto,
       DATEDIFF(DAY, C.fechaRegistro, GETDATE()) AS DiasDesdeRegistro
FROM dbo.Cliente C
WHERE NOT EXISTS (SELECT 1
                  FROM dbo.Pedido P
                  WHERE P.idCliente = C.idCliente)
ORDER BY C.idCliente;

--Reto 01
SELECT Pr.idProducto,
       Pr.categoria,
       UPPER(Pr.nombreProducto)        AS NombreProducto,
       CONVERT(VARCHAR(20), Pr.precio) AS PrecioTexto
FROM dbo.Producto Pr
WHERE NOT EXISTS (SELECT 1
                  FROM dbo.DetallePedido DP
                           INNER JOIN dbo.Pedido Pe ON Pe.idPedido = DP.idPedido
                  WHERE DP.idProducto = Pr.idProducto
                    AND Pe.fechaPedido >= DATEADD(DAY, -90, GETDATE()))
ORDER BY Pr.idProducto;

--Reto 02
SELECT C.idCliente,
       UPPER(CONCAT(LTRIM(RTRIM(C.nombre)), ' ', LTRIM(RTRIM(C.apellido)))) AS NombreCompleto,
       LEN(CONCAT(LTRIM(RTRIM(C.nombre)), ' ', LTRIM(RTRIM(C.apellido))))   AS LongitudNombre,
       SUBSTRING(LTRIM(RTRIM(C.ciudad)), 1, 3)                              AS PrefijoCiudad,
       YEAR(C.fechaRegistro)                                                AS AnioRegistro,
       MONTH(C.fechaRegistro)                                               AS MesRegistro,
       DATEADD(DAY, 30, C.fechaRegistro)                                    AS FechaSeguimiento,
       CONVERT(VARCHAR(10), C.fechaRegistro, 103)                           AS FechaDDMMYYYY
FROM dbo.Cliente C
WHERE EXISTS (SELECT 1
              FROM dbo.Pedido P
              WHERE P.idCliente = C.idCliente)
ORDER BY C.idCliente;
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



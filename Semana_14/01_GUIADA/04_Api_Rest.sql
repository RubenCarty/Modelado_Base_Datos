

USE IntegraMarket_S12;
GO

-- Mostrar 5 clientes
SELECT TOP 5
    idCliente,
    nombre,
    apellido,
    ciudad
FROM dbo.Cliente
ORDER BY idCliente;

-- Convertir resultados SQL a JSON
SELECT TOP 5
    idCliente,
    nombre,
    apellido,
    ciudad
FROM dbo.Cliente
ORDER BY idCliente
FOR JSON PATH;
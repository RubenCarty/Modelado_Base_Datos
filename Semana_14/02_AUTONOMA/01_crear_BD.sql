IF DB_ID(N'IntegraMarket_S12_Autonomo') IS NULL CREATE DATABASE [IntegraMarket_S12_Autonomo];
GO
USE [IntegraMarket_S12_Autonomo];
GO
IF OBJECT_ID('dbo.DetallePedido','U') IS NOT NULL DROP TABLE dbo.DetallePedido;
IF OBJECT_ID('dbo.Pedido','U') IS NOT NULL DROP TABLE dbo.Pedido;
IF OBJECT_ID('dbo.Producto','U') IS NOT NULL DROP TABLE dbo.Producto;
IF OBJECT_ID('dbo.Cliente','U') IS NOT NULL DROP TABLE dbo.Cliente;
IF OBJECT_ID('dbo.Empleado','U') IS NOT NULL DROP TABLE dbo.Empleado;
GO
CREATE TABLE dbo.Cliente(idCliente INT PRIMARY KEY,nombre NVARCHAR(60),apellido NVARCHAR(60),ciudad NVARCHAR(50),correo NVARCHAR(120),fechaRegistro DATE);
CREATE TABLE dbo.Producto(idProducto INT PRIMARY KEY,nombreProducto NVARCHAR(100),categoria NVARCHAR(50),precio DECIMAL(12,2),stock INT);
CREATE TABLE dbo.Pedido(idPedido INT PRIMARY KEY,idCliente INT NOT NULL REFERENCES dbo.Cliente(idCliente),fechaPedido DATE NOT NULL,estado NVARCHAR(30));
CREATE TABLE dbo.DetallePedido(idDetalle INT PRIMARY KEY,idPedido INT NOT NULL REFERENCES dbo.Pedido(idPedido),idProducto INT NOT NULL REFERENCES dbo.Producto(idProducto),cantidad INT NOT NULL,precioUnitario DECIMAL(12,2));
CREATE TABLE dbo.Empleado(idEmpleado INT PRIMARY KEY,nombre NVARCHAR(60),apellido NVARCHAR(60),fechaIngreso DATE,sueldo DECIMAL(12,2),idDepartamento INT);
GO

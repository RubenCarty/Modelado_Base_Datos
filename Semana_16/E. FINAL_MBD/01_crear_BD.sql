IF DB_ID(N'TiendaYa360') IS NULL CREATE DATABASE [TiendaYa360];
GO
USE [TiendaYa360];
GO
IF OBJECT_ID('dbo.DETALLE_PEDIDO','U') IS NOT NULL DROP TABLE dbo.DETALLE_PEDIDO;
IF OBJECT_ID('dbo.PEDIDO','U') IS NOT NULL DROP TABLE dbo.PEDIDO;
IF OBJECT_ID('dbo.PRODUCTO','U') IS NOT NULL DROP TABLE dbo.PRODUCTO;
IF OBJECT_ID('dbo.CLIENTE','U') IS NOT NULL DROP TABLE dbo.CLIENTE;
IF OBJECT_ID('dbo.EMPLEADO','U') IS NOT NULL DROP TABLE dbo.EMPLEADO;
IF OBJECT_ID('dbo.CATEGORIA','U') IS NOT NULL DROP TABLE dbo.CATEGORIA;
GO

CREATE TABLE dbo.CATEGORIA (
    idCategoria     INT PRIMARY KEY,
    nombreCategoria NVARCHAR(60) NOT NULL,
    descripcion     NVARCHAR(150) NULL,
    activo          BIT NOT NULL DEFAULT 1
);

CREATE TABLE dbo.PRODUCTO (
    idProducto     INT PRIMARY KEY,
    nombreProducto NVARCHAR(120) NOT NULL,
    idCategoria    INT NOT NULL REFERENCES dbo.CATEGORIA(idCategoria),
    costo          DECIMAL(12,2) NOT NULL,
    precio         DECIMAL(12,2) NOT NULL,
    stock          INT NOT NULL,
    estado         VARCHAR(20) NOT NULL DEFAULT 'ACTIVO',
    CONSTRAINT CK_PRODUCTO_PRECIO CHECK (precio > 0),
    CONSTRAINT CK_PRODUCTO_STOCK  CHECK (stock >= 0),
    CONSTRAINT CK_PRODUCTO_ESTADO CHECK (estado IN ('ACTIVO','DESCONTINUADO'))
);

CREATE TABLE dbo.CLIENTE (
    idCliente     INT PRIMARY KEY,
    nombre        NVARCHAR(60) NOT NULL,
    apellido      NVARCHAR(60) NOT NULL,
    ciudad        NVARCHAR(50) NULL,
    correo        NVARCHAR(120) NOT NULL,
    fechaRegistro DATE NOT NULL,
    segmento      VARCHAR(20) NOT NULL DEFAULT 'Regular',
    CONSTRAINT UQ_CLIENTE_CORREO UNIQUE (correo)
);

CREATE TABLE dbo.EMPLEADO (
    idEmpleado   INT PRIMARY KEY,
    nombre       NVARCHAR(60) NOT NULL,
    apellido     NVARCHAR(60) NOT NULL,
    cargo        VARCHAR(30) NOT NULL,
    fechaIngreso DATE NOT NULL,
    sueldo       DECIMAL(12,2) NOT NULL
);

CREATE TABLE dbo.PEDIDO (
    idPedido    INT PRIMARY KEY,
    idCliente   INT NOT NULL REFERENCES dbo.CLIENTE(idCliente),
    idEmpleado  INT NOT NULL REFERENCES dbo.EMPLEADO(idEmpleado),
    fechaPedido DATE NOT NULL,
    estado      VARCHAR(20) NOT NULL DEFAULT 'Pendiente',
    canal       VARCHAR(20) NOT NULL,
    CONSTRAINT CK_PEDIDO_ESTADO CHECK (estado IN ('Pendiente','Enviado','Entregado','Cancelado'))
);

CREATE TABLE dbo.DETALLE_PEDIDO (
    idDetalle      INT PRIMARY KEY,
    idPedido       INT NOT NULL REFERENCES dbo.PEDIDO(idPedido),
    idProducto     INT NOT NULL REFERENCES dbo.PRODUCTO(idProducto),
    cantidad       INT NOT NULL,
    precioUnitario DECIMAL(12,2) NOT NULL,
    descuento      DECIMAL(12,2) NOT NULL DEFAULT 0,
    CONSTRAINT CK_DETALLE_CANTIDAD CHECK (cantidad > 0)
);
GO

PRINT 'Base TiendaYa360 creada. Ejecuta ahora 02_cargar_datos_TiendaYa360.sql';

USE master;
GO
IF DB_ID('BD_MARKETPLACE') IS NULL CREATE DATABASE BD_MARKETPLACE;
GO
USE BD_MARKETPLACE;
GO

IF OBJECT_ID('dbo.DETALLE_PEDIDO') IS NOT NULL DROP TABLE dbo.DETALLE_PEDIDO;
IF OBJECT_ID('dbo.PRECIO_TIENDA')  IS NOT NULL DROP TABLE dbo.PRECIO_TIENDA;
IF OBJECT_ID('dbo.PEDIDO')         IS NOT NULL DROP TABLE dbo.PEDIDO;
IF OBJECT_ID('dbo.PRODUCTO')       IS NOT NULL DROP TABLE dbo.PRODUCTO;
IF OBJECT_ID('dbo.CLIENTE')        IS NOT NULL DROP TABLE dbo.CLIENTE;
IF OBJECT_ID('dbo.TIENDA')         IS NOT NULL DROP TABLE dbo.TIENDA;
IF OBJECT_ID('dbo.MARCA')          IS NOT NULL DROP TABLE dbo.MARCA;
IF OBJECT_ID('dbo.CATEGORIA')      IS NOT NULL DROP TABLE dbo.CATEGORIA;
IF OBJECT_ID('dbo.CATALOGO_WEB')   IS NOT NULL DROP TABLE dbo.CATALOGO_WEB;
IF OBJECT_ID('dbo.CATALOGO_ERP')   IS NOT NULL DROP TABLE dbo.CATALOGO_ERP;
GO

CREATE TABLE dbo.CATEGORIA (
    IDCategoria     INT PRIMARY KEY,
    NombreCategoria NVARCHAR(100) NOT NULL,
    Descripcion     NVARCHAR(200) NULL,
    Activo          BIT NOT NULL
);

CREATE TABLE dbo.MARCA (
    IDMarca     INT PRIMARY KEY,
    NombreMarca NVARCHAR(100) NOT NULL,
    PaisOrigen  NVARCHAR(60)  NULL,
    Activo      BIT NOT NULL
);

CREATE TABLE dbo.TIENDA (
    IDTienda    INT PRIMARY KEY,
    NombreTienda NVARCHAR(100) NOT NULL,
    Ciudad      NVARCHAR(60)  NOT NULL,
    Distrito    NVARCHAR(60)  NULL,
    Direccion   NVARCHAR(150) NULL,
    TipoTienda  NVARCHAR(60)  NULL,
    Activo      BIT NOT NULL
);

CREATE TABLE dbo.CLIENTE (
    IDCliente      INT PRIMARY KEY,
    Nombre         NVARCHAR(60)  NOT NULL,
    Apellido       NVARCHAR(60)  NOT NULL,
    Correo         NVARCHAR(120) NULL,
    Telefono       NVARCHAR(20)  NULL,
    Ciudad         NVARCHAR(60)  NULL,
    Distrito       NVARCHAR(60)  NULL,
    FechaRegistro  DATE NULL,
    Segmento       NVARCHAR(30)  NULL
);

CREATE TABLE dbo.PRODUCTO (
    IDProducto    INT PRIMARY KEY,
    NombreProducto NVARCHAR(150) NOT NULL,
    IDCategoria   INT NOT NULL REFERENCES dbo.CATEGORIA(IDCategoria),
    IDMarca       INT NOT NULL REFERENCES dbo.MARCA(IDMarca),
    Descripcion   NVARCHAR(250) NULL,
    SKU           NVARCHAR(30)  NULL,
    Color         NVARCHAR(40)  NULL,
    Costo         DECIMAL(12,2) NOT NULL,
    PrecioLista   DECIMAL(12,2) NOT NULL,
    StockGeneral  INT NOT NULL,
    FechaAlta     DATE NULL,
    Activo        BIT NOT NULL
);

CREATE TABLE dbo.PEDIDO (
    IDPedido      INT PRIMARY KEY,
    IDCliente     INT NOT NULL REFERENCES dbo.CLIENTE(IDCliente),
    IDTienda      INT NOT NULL REFERENCES dbo.TIENDA(IDTienda),
    FechaPedido   DATE NOT NULL,
    Estado        NVARCHAR(30) NOT NULL,
    MetodoPago    NVARCHAR(30) NULL,
    CanalVenta    NVARCHAR(30) NULL,
    CiudadEntrega NVARCHAR(60) NULL
);

CREATE TABLE dbo.PRECIO_TIENDA (
    IDPrecioTienda     INT PRIMARY KEY,
    IDProducto         INT NOT NULL REFERENCES dbo.PRODUCTO(IDProducto),
    IDTienda           INT NOT NULL REFERENCES dbo.TIENDA(IDTienda),
    Precio             DECIMAL(12,2) NOT NULL,
    StockTienda        INT NOT NULL,
    FechaActualizacion DATE NULL,
    TipoPrecio         NVARCHAR(30) NULL,
    CONSTRAINT UQ_PRECIO_TIENDA UNIQUE (IDProducto, IDTienda)
);

CREATE TABLE dbo.DETALLE_PEDIDO (
    IDDetallePedido INT PRIMARY KEY,
    IDPedido        INT NOT NULL REFERENCES dbo.PEDIDO(IDPedido),
    IDProducto      INT NOT NULL REFERENCES dbo.PRODUCTO(IDProducto),
    Cantidad        INT NOT NULL,
    PrecioUnitario  DECIMAL(12,2) NOT NULL,
    Descuento       DECIMAL(12,2) NOT NULL,
    Subtotal        DECIMAL(12,2) NOT NULL
);

CREATE TABLE dbo.CATALOGO_WEB (
    Codigo           VARCHAR(15) PRIMARY KEY,
    Descripcion      NVARCHAR(150) NULL,
    EstadoWeb        NVARCHAR(30)  NULL,
    PrecioWeb        DECIMAL(12,2) NULL,
    FechaPublicacion DATE NULL
);

CREATE TABLE dbo.CATALOGO_ERP (
    Codigo        VARCHAR(15) PRIMARY KEY,
    Descripcion   NVARCHAR(150) NULL,
    EstadoERP     NVARCHAR(30) NULL,
    StockERP      INT NULL,
    FechaRegistro DATE NULL
);
GO

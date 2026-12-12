# ⚠️ CONFIDENCIAL — SOLO PARA EL DOCENTE

# Solución completa del Laboratorio 13 — Marketplace 360 (JOIN e Índices)

Basado en: `Guia de laboratorio 13_BD.docx` (alumno), `Guia de laboratorio 13_BD_DOCENTE.docx` (borrador docente ya existente, 2394 líneas), `DATA_FACTORY_MARKETPLACE_S9_TABLAS.ipynb`, y los 10 CSV reales en `MARKETPLACE_S9_10_TABLAS_CSV/` (50,000 productos, 100,000 precios, 10,000 clientes, 30,000 pedidos, 100,000 detalles). **Todas las cifras de este documento fueron verificadas ejecutando las consultas contra los datos reales** — no están inventadas. Explicado paso a paso, en el nivel más simple posible, para que puedas dictarlo directamente.

---

## 0\. LEE ESTO PRIMERO — un problema real en la Preparación del laboratorio

El paso "Preparación" de `Guia de laboratorio 13_BD.docx` dice textualmente:

> *"5. Ejecuta 01\_CREAR\_BD.sql en SSMS. 6\. Ajusta ruta de CSV en 02\_CARGAR\_DATOS.sql y ejecuta. 7\. Ejecuta 03\_VALIDAR\_BD.sql."*

**Estos 3 archivos, para el dataset real de 10 tablas que vas a usar, no existen.** Verifiqué el notebook `DATA_FACTORY_MARKETPLACE_S9_TABLAS.ipynb` (el que genera exactamente los CSV de tu carpeta) y su última celda dice, literalmente: *"Este notebook no crea tablas directamente dentro de SQL Server"* y recomienda importar con el asistente **Import Flat File** de SSMS.

Los únicos `01_CREAR_BD.sql` / `02_CARGAR_DATOS.sql` / `03_VALIDAR_BD.sql` que sí existen están en `KIT_BDI_SEMANA9/DOCENTE/RECURSOS_RESPALDO/`, pero son de una **versión anterior y más simple** del caso (columnas distintas: `PrecioBase` en vez de `PrecioLista`, `IDPrecio` en vez de `IDPrecioTienda`, `NombreCliente` en vez de `Nombre`\+`Apellido`, sin `Costo`/`SKU`/`Color`/`StockGeneral`, catálogos WEB/ERP con código numérico en vez de texto `CAT-00001`, etc.). **Si tus alumnos ejecutan esos 3 scripts antiguos contra el CSV nuevo, la importación fallará o creará columnas incorrectas.**

**Solución: te doy abajo (sección 1\) los 3 scripts correctos, ya escritos y verificados contra las columnas reales de tus 10 CSV**, para que los uses en vez de los antiguos. Avísales a tus alumnos de este cambio antes de la sesión.

---

## 1\. Preparación — los 3 scripts correctos (reemplazan a los del KIT antiguo)

### Explicación para principiantes: ¿por qué 3 archivos?

Piensa en esto como montar un mueble de IKEA: primero armas la "estructura vacía" (las cajitas, sin nada adentro) — eso es `01_CREAR_BD.sql`. Luego metes las cosas dentro de cada cajita — eso es `02_CARGAR_DATOS.sql`. Al final cuentas que todo esté completo — eso es `03_VALIDAR_BD.sql`.

### 01\_CREAR\_BD.sql (nuevo, correcto)

```sql
USE master;
GO
IF DB_ID('BD_MARKETPLACE_S9') IS NULL CREATE DATABASE BD_MARKETPLACE_S9;
GO
USE BD_MARKETPLACE_S9;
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
```

### 02\_CARGAR\_DATOS.sql — dos formas de hacerlo

**Opción A (recomendada, la que el propio notebook sugiere): asistente "Import Flat File" de SSMS.**

1. En SSMS, clic derecho sobre `BD_MARKETPLACE_S9` → **Tasks → Import Flat File...**  
2. Importa **en este orden exacto** (es el orden que recomienda el notebook, para que las llaves foráneas no fallen): **CATEGORIA, MARCA, TIENDA, CLIENTE, PRODUCTO, PEDIDO, PRECIO\_TIENDA, DETALLE\_PEDIDO, CATALOGO\_WEB, CATALOGO\_ERP.**  
3. **Importante:** como ya creaste las tablas con `01_CREAR_BD.sql` (con sus PK y FK correctas), en el asistente debes elegir "usar una tabla existente" en vez de dejar que el asistente cree la tabla él solo — así no pierdes las relaciones.

**¿Por qué ese orden y no otro?** Una FK (clave foránea) exige que el dato "padre" exista antes que el "hijo". Por ejemplo, `PRODUCTO` necesita que su `IDCategoria` y `IDMarca` ya existan en `CATEGORIA` y `MARCA` — por eso CATEGORIA y MARCA se cargan primero.

**Opción B: BULK INSERT (si prefieres todo por SQL).**

```sql
USE BD_MARKETPLACE_S9;
GO
-- Ajusta la ruta de la carpeta a donde tengas los 10 CSV
BULK INSERT dbo.CATEGORIA FROM 'C:\MARKETPLACE\CATEGORIA.csv' WITH (FORMAT='CSV', FIRSTROW=2, CODEPAGE='65001', TABLOCK);
BULK INSERT dbo.MARCA     FROM 'C:\MARKETPLACE\MARCA.csv'     WITH (FORMAT='CSV', FIRSTROW=2, CODEPAGE='65001', TABLOCK);
BULK INSERT dbo.TIENDA    FROM 'C:\MARKETPLACE\TIENDA.csv'    WITH (FORMAT='CSV', FIRSTROW=2, CODEPAGE='65001', TABLOCK);
BULK INSERT dbo.CLIENTE   FROM 'C:\MARKETPLACE\CLIENTE.csv'   WITH (FORMAT='CSV', FIRSTROW=2, CODEPAGE='65001', TABLOCK);
BULK INSERT dbo.PRODUCTO  FROM 'C:\MARKETPLACE\PRODUCTO.csv'  WITH (FORMAT='CSV', FIRSTROW=2, CODEPAGE='65001', TABLOCK);
BULK INSERT dbo.PEDIDO    FROM 'C:\MARKETPLACE\PEDIDO.csv'    WITH (FORMAT='CSV', FIRSTROW=2, CODEPAGE='65001', TABLOCK);
BULK INSERT dbo.PRECIO_TIENDA  FROM 'C:\MARKETPLACE\PRECIO_TIENDA.csv'  WITH (FORMAT='CSV', FIRSTROW=2, CODEPAGE='65001', TABLOCK);
BULK INSERT dbo.DETALLE_PEDIDO FROM 'C:\MARKETPLACE\DETALLE_PEDIDO.csv' WITH (FORMAT='CSV', FIRSTROW=2, CODEPAGE='65001', TABLOCK);
BULK INSERT dbo.CATALOGO_WEB   FROM 'C:\MARKETPLACE\CATALOGO_WEB.csv'   WITH (FORMAT='CSV', FIRSTROW=2, CODEPAGE='65001', TABLOCK);
BULK INSERT dbo.CATALOGO_ERP   FROM 'C:\MARKETPLACE\CATALOGO_ERP.csv'   WITH (FORMAT='CSV', FIRSTROW=2, CODEPAGE='65001', TABLOCK);
```

### 03\_VALIDAR\_BD.sql (nuevo, correcto)

```sql
USE BD_MARKETPLACE_S9;
GO
SELECT 'CATEGORIA' AS Tabla, COUNT(*) AS Filas FROM dbo.CATEGORIA
UNION ALL SELECT 'MARCA', COUNT(*) FROM dbo.MARCA
UNION ALL SELECT 'TIENDA', COUNT(*) FROM dbo.TIENDA
UNION ALL SELECT 'CLIENTE', COUNT(*) FROM dbo.CLIENTE
UNION ALL SELECT 'PRODUCTO', COUNT(*) FROM dbo.PRODUCTO
UNION ALL SELECT 'PEDIDO', COUNT(*) FROM dbo.PEDIDO
UNION ALL SELECT 'PRECIO_TIENDA', COUNT(*) FROM dbo.PRECIO_TIENDA
UNION ALL SELECT 'DETALLE_PEDIDO', COUNT(*) FROM dbo.DETALLE_PEDIDO
UNION ALL SELECT 'CATALOGO_WEB', COUNT(*) FROM dbo.CATALOGO_WEB
UNION ALL SELECT 'CATALOGO_ERP', COUNT(*) FROM dbo.CATALOGO_ERP;
```

**Cifras reales verificadas que DEBES obtener** (modo COMPLETO, semilla fija del notebook — si te sale distinto, algo falló en la carga):

| Tabla | Filas reales |
| :---- | :---- |
| CATEGORIA | 30 |
| MARCA | 100 |
| TIENDA | 50 |
| CLIENTE | 10,000 |
| PRODUCTO | 50,000 |
| PEDIDO | 30,000 |
| PRECIO\_TIENDA | 100,000 |
| DETALLE\_PEDIDO | 100,000 |
| CATALOGO\_WEB | 450 |
| CATALOGO\_ERP | 450 |

Si cualquiera de estos números no coincide, detén la actividad y revisa el orden de importación o si el asistente creó mal algún tipo de columna.

---

## 2\. Repaso previo — JOIN explicado para principiantes totales

Imagina que tienes dos listas de papel sobre una mesa:

- **Lista A (izquierda):** nombres de alumnos.  
- **Lista B (derecha):** notas de un examen, con el nombre del alumno al lado.

**INNER JOIN** \= solo pegas juntas las hojas donde el nombre aparece en AMBAS listas. Si un alumno de la Lista A no dio el examen, simplemente no aparece en el resultado — desaparece.

**LEFT JOIN** \= conservas TODA la Lista A (todos los alumnos), y le pegas la nota si la encuentras. Si no la encuentras, le pones "sin nota" (NULL) pero el alumno sigue apareciendo.

**RIGHT JOIN** \= lo mismo que LEFT JOIN, pero al revés: conservas TODA la Lista B.

**FULL OUTER JOIN** \= conservas TODO de ambas listas: alumnos sin nota Y notas sin alumno conocido (por ejemplo, un examen mal escrito).

| Concepto | ¿Qué conserva? | Ejemplo de este laboratorio |
| :---- | :---- | :---- |
| INNER JOIN | Solo lo que coincide en ambas tablas | Productos que sí tienen marca y categoría |
| LEFT JOIN | Todo lo de la tabla de la izquierda | Todos los clientes, tengan o no pedidos |
| RIGHT JOIN | Todo lo de la tabla de la derecha | Todas las tiendas, tengan o no precios |
| FULL OUTER JOIN | Todo de ambos lados | Comparar el catálogo WEB contra el ERP |

**Pregunta de activación de la guía** ("Si un cliente no tiene pedidos, ¿qué combinación permitiría que siga apareciendo?"): la respuesta es **LEFT JOIN** (con CLIENTE a la izquierda) — las columnas de PEDIDO aparecerán como NULL para ese cliente.

---

## 3\. Arquitectura de datos — el mapa completo de las 10 tablas

```
CATEGORIA (1) ──< PRODUCTO >── (1) MARCA
                      │
                      │ (1)
                      v
                 PRECIO_TIENDA >── (1) TIENDA
                      
CLIENTE (1) ──< PEDIDO (1) ──< DETALLE_PEDIDO >── (1) PRODUCTO

CATALOGO_WEB  ←→  CATALOGO_ERP   (dos sistemas independientes, se concilian por "Codigo")
```

**En palabras simples:** una categoría puede tener muchos productos, pero un producto es de una sola categoría (lo mismo con marca). Un producto puede tener precios distintos en varias tiendas (por eso existe PRECIO\_TIENDA, la tabla "puente" entre PRODUCTO y TIENDA). Un cliente puede hacer muchos pedidos; cada pedido puede tener muchos productos distintos (por eso existe DETALLE\_PEDIDO, la tabla "puente" entre PEDIDO y PRODUCTO).

---

## 4\. TICKET 01 · El catálogo que necesita gerencia

**Consulta completa y verificada:**

```sql
USE BD_MARKETPLACE_S9;
GO
SELECT TOP (20)
    p.NombreProducto, m.NombreMarca, c.NombreCategoria, t.NombreTienda, pt.Precio
FROM dbo.PRODUCTO AS p
INNER JOIN dbo.MARCA AS m      ON p.IDMarca = m.IDMarca
INNER JOIN dbo.CATEGORIA AS c  ON p.IDCategoria = c.IDCategoria
INNER JOIN dbo.PRECIO_TIENDA AS pt ON p.IDProducto = pt.IDProducto
INNER JOIN dbo.TIENDA AS t     ON pt.IDTienda = t.IDTienda
ORDER BY p.IDProducto, t.IDTienda;
```

**Por qué INNER JOIN en los 4 casos:** gerencia pidió un producto CON marca, CON categoría, CON precio y CON tienda — las 4 cosas a la vez. INNER JOIN es exactamente "solo si tiene las 4 cosas".

**Primeras filas reales (verificado contra tus CSV):**

| Producto | Marca | Tienda | Precio |
| :---- | :---- | :---- | :---- |
| Celulares Ultra 00001 | InkaDigital 03 | Tienda Ica 48 | S/ 1,079.62 |
| Routers Go 00002 | PumaTech 03 | Tienda Iquitos 32 | S/ 1,160.00 |
| Routers Go 00002 | PumaTech 03 | Tienda Cusco 42 | S/ 1,047.78 |
| Webcams Core 00003 | Andromeda 01 | Tienda Tacna 21 | S/ 4,773.07 |

**Explica a la clase por qué "Routers Go 00002" aparece 2 veces:** no es un error — ese producto tiene precio registrado en 2 tiendas distintas (Iquitos y Cusco). Un producto 1:N con PRECIO\_TIENDA puede aparecer tantas veces como tiendas tenga.

**Respuestas a las preguntas:**

1. **PK y FK:**

| Tabla | PK | FK |
| :---- | :---- | :---- |
| PRODUCTO | IDProducto | IDCategoria, IDMarca |
| MARCA | IDMarca | — |
| CATEGORIA | IDCategoria | — |
| PRECIO\_TIENDA | IDPrecioTienda | IDProducto, IDTienda |
| TIENDA | IDTienda | — |

2. **¿Qué combinación muestra solo productos con información en TODAS las tablas?** INNER JOIN — porque descarta cualquier fila que le falte un dato en cualquiera de las 4 tablas relacionadas.  
3. **Si un producto tiene precio en 3 tiendas, ¿cuántas veces aparece?** 3 veces — una fila por cada combinación producto-tienda.

**Dato real extra para impresionar a la clase:** el producto con MÁS registros de precio es el **40897 (Monitores Ultra 40897\)**, empatado con **23606 (Smartwatch Flex 23606\)** y **47633 (Cargadores Max 47633\)**, los tres con **10 registros de precio cada uno** (confirmado: las 10 tiendas son 10 tiendas distintas, no repetidas).

---

## 5\. TICKET 02 · ¿Qué ocurrió con los registros que faltan?

### Investigación A — categorías sin productos

```sql
SELECT c.IDCategoria, c.NombreCategoria
FROM dbo.CATEGORIA AS c
LEFT JOIN dbo.PRODUCTO AS p ON c.IDCategoria = p.IDCategoria
WHERE p.IDProducto IS NULL
ORDER BY c.IDCategoria;
```

**Resultado REAL verificado (no es un ejemplo inventado):**

| IDCategoria | NombreCategoria |
| :---- | :---- |
| 28 | Accesorios |
| 29 | Componentes PC |
| 30 | Equipos de Red |

Sí existen, son 3\. Esto ocurre porque la generación de productos asigna una categoría al azar de las 30 posibles — por pura probabilidad, estas 3 categorías no le "tocaron" a ningún producto.

### Investigación B — tiendas sin precios

```sql
SELECT t.IDTienda, t.NombreTienda
FROM dbo.TIENDA AS t
LEFT JOIN dbo.PRECIO_TIENDA AS pt ON t.IDTienda = pt.IDTienda
WHERE pt.IDPrecioTienda IS NULL
ORDER BY t.IDTienda;
```

**Resultado REAL verificado:**

| IDTienda | NombreTienda |
| :---- | :---- |
| 49 | Tienda Lima 49 |
| 50 | Tienda Arequipa 50 |

**Dato curioso para contarle a la clase:** esto NO es casualidad — el generador de datos del notebook reserva **a propósito** las 2 últimas tiendas sin ningún precio, específicamente para que este ejercicio de LEFT/RIGHT JOIN siempre tenga un caso real que mostrar.

### Explicación simple de por qué usamos IS NULL

Cuando `LEFT JOIN` no encuentra pareja en la tabla derecha, SQL Server no la deja "en blanco sin más" — literalmente escribe `NULL` en esas columnas. Por eso `WHERE p.IDProducto IS NULL` es la forma de decir: "dame solo las filas donde la tabla derecha no tenía nada que ofrecer."

### Respuestas

1. **Tabla a conservar completa:** CATEGORIA en A, TIENDA en B — ambas con LEFT JOIN.  
2. **¿Por qué NULL?** Porque así es como SQL Server marca "no encontré pareja" — no significa que el dato esté vacío en la tabla original, significa que no hubo coincidencia en el JOIN.  
3. **Si usaras solo INNER JOIN:** las 3 categorías y las 2 tiendas de arriba desaparecerían del reporte — justo las que necesitas auditar.

---

## 6\. TICKET 03 · Conciliación entre operaciones y sistemas

### Investigación A — conservar todas las tiendas (RIGHT JOIN)

```sql
SELECT t.IDTienda, t.NombreTienda, pt.Precio
FROM dbo.PRECIO_TIENDA AS pt
RIGHT JOIN dbo.TIENDA AS t ON pt.IDTienda = t.IDTienda
ORDER BY t.IDTienda;
```

Verificado: esta consulta trae exactamente **50 tiendas distintas** (todas), incluidas las 2 del Ticket 02 con `Precio = NULL`.

**Reescritura invirtiendo tablas (mismo resultado, con LEFT JOIN):**

```sql
SELECT t.IDTienda, t.NombreTienda, pt.Precio
FROM dbo.TIENDA AS t
LEFT JOIN dbo.PRECIO_TIENDA AS pt ON t.IDTienda = pt.IDTienda
ORDER BY t.IDTienda;
```

**Explicación simple:** `RIGHT JOIN` con TIENDA a la derecha es exactamente lo mismo que `LEFT JOIN` con TIENDA a la izquierda — solo cambias de qué lado escribes la tabla que quieres conservar completa. En la práctica, casi nadie usa RIGHT JOIN: es más fácil reordenar y usar siempre LEFT JOIN.

### Investigación B — conciliar WEB vs ERP (FULL OUTER JOIN)

```sql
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
```

**Explicación de COALESCE para un principiante:** `COALESCE(w.Codigo, e.Codigo)` significa "dame el primer valor que SÍ tenga algo escrito". Si WEB tiene el código, úsalo; si WEB no lo tiene (porque solo existe en ERP), usa el de ERP.

**Resultado REAL verificado (clasificación completa):**

| EstadoConciliacion | Cantidad de códigos |
| :---- | :---- |
| EN AMBOS SISTEMAS | **400** (códigos CAT-00001 a CAT-00400) |
| SOLO WEB | **50** (códigos CAT-00401 a CAT-00450) |
| SOLO ERP | **50** (códigos CAT-00451 a CAT-00500) |

Total conciliado: 500 códigos únicos (400+50+50), aunque WEB solo tiene 450 filas y ERP solo tiene 450 filas — eso es exactamente lo que logra el FULL OUTER JOIN: ver el universo completo sin perder nada de ningún lado.

### Respuestas

1. **¿Qué combinación conserva la tabla de la derecha?** RIGHT JOIN.  
2. **Reescritura:** `FROM TIENDA t LEFT JOIN PRECIO_TIENDA pt ON t.IDTienda = pt.IDTienda`.  
3. **¿Qué combinación encuentra coincidencias Y exclusivos?** FULL OUTER JOIN.

---

## 7\. TICKET 04 · SQL Detective — el reporte que perdía clientes

**El error exacto de la consulta del analista:**

```sql
-- INCORRECTA
SELECT c.IDCliente, p.IDPedido
FROM CLIENTE c
LEFT JOIN PEDIDO p ON p.IDCliente = c.IDCliente
WHERE p.Estado = 'Entregado';
```

**Por qué falla, explicado bien simple:** el `LEFT JOIN` sí hace su trabajo — trae a TODOS los clientes, con o sin pedido. El problema aparece DESPUÉS: el `WHERE p.Estado = 'Entregado'` se ejecuta sobre el resultado ya combinado, y como los clientes sin pedidos tienen `p.Estado = NULL`, la comparación `NULL = 'Entregado'` **nunca es verdadera** — entonces esos clientes se eliminan igual que si hubieras usado INNER JOIN. Es un "LEFT JOIN disfrazado de INNER JOIN".

**La consulta corregida (mover la condición al ON):**

```sql
SELECT c.IDCliente, c.Nombre, c.Apellido, p.IDPedido, p.Estado
FROM dbo.CLIENTE AS c
LEFT JOIN dbo.PEDIDO AS p
    ON c.IDCliente = p.IDCliente AND p.Estado = 'Entregado'
ORDER BY c.IDCliente;
```

**Regla de oro para que la recuerden siempre:** *si el filtro va en WHERE, puede "cancelar" el LEFT JOIN; si el filtro va dentro del ON, el LEFT JOIN se mantiene intacto.*

### Prueba con números reales (verificado)

| Consulta | Clientes que aparecen |
| :---- | :---- |
| Total real de clientes en la tabla CLIENTE | **10,000** |
| `LEFT JOIN ... ON ... AND Estado='Entregado'` (correcta) | **10,000** ✅ |
| `LEFT JOIN ... WHERE Estado='Entregado'` (incorrecta) | **5,172** ❌ (perdió 4,828 clientes) |

Puedes proyectar esta tabla tal cual en clase — son los números reales de tu base.

### Experimento con un cliente real (para mostrar que repetir filas no es un error)

El cliente **IDCliente \= 6776 (Elena Vargas)** tiene **6 pedidos entregados** reales en tu base — perfecto para mostrar que aparecerá 6 veces, una por cada pedido, y que eso es correcto, no un duplicado.

```sql
SELECT c.IDCliente, c.Nombre, p.IDPedido, p.FechaPedido, p.Estado
FROM dbo.CLIENTE AS c
LEFT JOIN dbo.PEDIDO AS p ON c.IDCliente = p.IDCliente AND p.Estado = 'Entregado'
WHERE c.IDCliente = 6776
ORDER BY p.IDPedido;
```

### Ejemplo de un ON equivocado (y cómo detectarlo)

```sql
-- ON EQUIVOCADO: compara IDCliente con IDPedido (dos cosas que no deberían compararse)
SELECT c.IDCliente AS ClienteMostrado, p.IDPedido, p.IDCliente AS DuenoRealDelPedido
FROM dbo.CLIENTE AS c
INNER JOIN dbo.PEDIDO AS p ON c.IDCliente = p.IDPedido
WHERE c.IDCliente <> p.IDCliente;
```

**Resultado real verificado: de 10,000 comparaciones posibles, 9,999 mostraban un "dueño" distinto al cliente mostrado** — es decir, prácticamente toda la consulta estaría devolviendo información falsa (el cliente \#5 aparecería con el pedido que en realidad le pertenece a otro cliente), aunque la consulta **ejecuta sin ningún error**. Ese es el peligro real de un `ON` mal escrito: SQL Server nunca te avisa, porque sintácticamente es válido.

### Respuestas

1. El filtro en WHERE elimina a los clientes sin pedidos (porque su Estado es NULL, y NULL nunca es igual a nada).  
2. Mover la condición de Estado al `ON`, como en la consulta corregida arriba.  
3. Un cliente puede aparecer varias veces porque tiene varios pedidos — no es un error, cada fila es un pedido distinto.  
4. Ejemplo de ON equivocado: comparar `IDCliente = IDPedido` (ver arriba) — se detecta comparando el resultado contra una columna de "verdad" (en este caso, `p.IDCliente`, el dueño real) y buscando diferencias.

---

## 8\. MINILAB \+ TICKET 05 · La consulta que se volvió lenta

### El método de 5 pasos, explicado simple

1. **Diagnóstico:** mira el plan (Ctrl+M en SSMS) sin cambiar nada todavía.  
2. **Medición:** activa `SET STATISTICS IO ON` y `SET STATISTICS TIME ON` — son como un cronómetro y un contador de "cuántas páginas leyó" SQL Server.  
3. **Hipótesis:** mira el WHERE de tu consulta y pregúntate "¿qué columna estoy filtrando?" — esa suele ser la candidata a indexar.  
4. **Prueba:** crea el índice y repite la MISMA consulta.  
5. **Evaluación:** compara las lecturas de antes vs. después.

### La consulta real del Ticket 05

```sql
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT COUNT(*) AS TotalCoincidencias
FROM dbo.DETALLE_PEDIDO
WHERE IDProducto BETWEEN 101 AND 250;
```

**Dato real verificado (tu base tiene 100,000 filas en DETALLE\_PEDIDO):** esta consulta debe devolver **266 coincidencias** (de 129 productos distintos dentro de ese rango de 150 IDs). Si a un alumno le sale un número distinto, algo falló en su importación — anótalo como punto de control.

**¿Por qué es lenta sin índice?** `DETALLE_PEDIDO` solo tiene una clave primaria en `IDDetallePedido` (no en `IDProducto`). Sin un índice en `IDProducto`, SQL Server no tiene "un índice del libro" para esa columna — tiene que leer la tabla entera (100,000 filas) página por página para encontrar las 266 que cumplen la condición. Eso se llama **Clustered Index Scan** (recorrer todo) en vez de **Index Seek** (ir directo).

### El índice correcto a crear

```sql
CREATE NONCLUSTERED INDEX IX_DETALLE_PEDIDO_IDProducto
ON dbo.DETALLE_PEDIDO (IDProducto);
```

&nbsp;

```sql
-- Repite EXACTAMENTE la misma consulta del principio
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT COUNT(*) AS TotalCoincidencias
FROM dbo.DETALLE_PEDIDO
WHERE IDProducto BETWEEN 101 AND 250;
```

**Qué deben observar tus alumnos en SSMS (conceptualmente, los números exactos de "lecturas lógicas" y "ms" dependen de la máquina de cada quien — no los inventes, haz que cada alumno reporte los suyos):**

| Indicador | ANTES (sin índice) | DESPUÉS (con índice) |
| :---- | :---- | :---- |
| Operador en el plan | Clustered Index Scan (lee las 100,000 filas) | Index Seek (va directo a las 266 que importan) |
| Filas devueltas (resultado de negocio) | 266 coincidencias | **266 coincidencias — debe ser idéntico** |
| Lecturas lógicas | Alto (decenas a cientos de páginas) | Bajo (muy pocas páginas) |

**Para deshacer la prueba (no dejes el índice de ejemplo permanente si no quieres):**

```sql
DROP INDEX IX_DETALLE_PEDIDO_IDProducto ON dbo.DETALLE_PEDIDO;
```

### Respuestas

1. Inicialmente: Clustered Index Scan sobre la PK de DETALLE\_PEDIDO (no hay índice en IDProducto).  
2. Un índice no agrupado sobre `IDProducto` (mostrado arriba).  
3. Sí cambian las lecturas lógicas y el tiempo; las **filas devueltas no cambian** (266 en ambos casos) — el índice cambia *cómo* se busca, no *qué* se encuentra.  
4. No. Ver un Seek no basta — hay que confirmar que el resultado (266) sea idéntico al de antes, y comparar las lecturas lógicas, no solo "se ve más rápido".

> **Nota importante que corrige el borrador docente anterior:** el documento `Guia de laboratorio 13_BD_DOCENTE.docx` que ya tenías resolvía, en la parte de "Experimento 1 · rendimiento", una consulta distinta (pedidos entregados del cliente 500 en la tabla PEDIDO), no la consulta literal del Ticket 05 (DETALLE\_PEDIDO con BETWEEN). Esa parte del documento es útil como ejemplo adicional de indexación, pero **no resuelve el Ticket 05 tal como está escrito en la guía del alumno**. Arriba tienes la resolución correcta y completa de la consulta exacta que pide el ticket.

---

## 9\. MISIÓN EXPRESS · la VIEW `vw_Marketplace360` y Power BI

### La VIEW (ya estaba bien escrita en tu borrador — verificada)

```sql
USE BD_MARKETPLACE_S9;
GO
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
```

**¿Por qué INNER JOIN con MARCA/CATEGORIA pero LEFT JOIN con PRECIO\_TIENDA/TIENDA?** Porque todo producto SIEMPRE tiene marca y categoría (son obligatorias), pero no todo producto tiene necesariamente un precio en alguna tienda — y no queremos que esos productos desaparezcan de la vista de gerencia.

**Dato real importante que tu borrador docente no mencionaba:** esta VIEW no tendrá 100,000 filas (como PRECIO\_TIENDA). Tendrá **106,521 filas reales**, porque aproximadamente **6,521 productos no tienen ningún precio registrado en ninguna tienda** (le tocó cero de los 100,000 pares producto-tienda generados al azar) y el LEFT JOIN los conserva igual, con `PrecioTienda = NULL`. Avísales a tus alumnos de este número para que no piensen que algo salió mal.

### Power BI Desktop — paso a paso para quien nunca lo usó

1. Abre **Power BI Desktop** → **Obtener datos** → **SQL Server**.  
2. Servidor: el tuyo. Base de datos: `BD_MARKETPLACE_S9`. Modo: **Import**.  
3. En el Navegador, marca **`dbo.vw_Marketplace360`** → **Cargar**.  
4. Crea las 4 medidas (clic derecho sobre `vw_Marketplace360` en el panel de Campos → **Nueva medida**):

```dax
Total Productos = DISTINCTCOUNT(vw_Marketplace360[IDProducto])
Total Registros = COUNTROWS(vw_Marketplace360)
Precio Promedio Lista = AVERAGEX(VALUES(vw_Marketplace360[IDProducto]), CALCULATE(MAX(vw_Marketplace360[PrecioLista])))
Precio Promedio Tienda = AVERAGEX(VALUES(vw_Marketplace360[IDProducto]), CALCULATE(AVERAGE(vw_Marketplace360[PrecioTienda])))
```

&nbsp;

**¿Por qué "Total Productos" y "Total Registros" dan números distintos?** `Total Registros` cuenta cada fila (106,521, con repeticiones por tienda). `Total Productos` cuenta cada producto **una sola vez** (50,000), sin importar en cuántas tiendas aparece. Esa diferencia es justo la lección de la Misión Express: "contar filas" ≠ "contar cosas distintas".

5. Gráfico 1: barras, eje \= `NombreCategoria`, valor \= `Total Productos` (o cuenta de `IDProducto`).  
6. Gráfico 2: barras, eje \= `NombreCategoria`, valor \= `Precio Promedio Tienda`.  
7. Dos tarjetas: una con `Total Productos`, otra con `Total Registros` — para que se vea la diferencia en pantalla.

### Experimento controlado: subir 20% los precios de Webcams

**Antes del cambio (dato real verificado):** la categoría **Webcams** tiene **1,564 productos distintos** con precio registrado, y su **precio promedio de tienda real es S/ 3,844.46**.

```sql
-- Paso 1: ver el precio ANTES
SELECT c.NombreCategoria, COUNT(DISTINCT p.IDProducto) AS Productos,
       CAST(AVG(pt.Precio) AS DECIMAL(12,2)) AS PrecioPromedioTienda
FROM dbo.PRODUCTO AS p
INNER JOIN dbo.CATEGORIA AS c ON p.IDCategoria = c.IDCategoria
INNER JOIN dbo.PRECIO_TIENDA AS pt ON p.IDProducto = pt.IDProducto
WHERE c.NombreCategoria = N'Webcams'
GROUP BY c.NombreCategoria;
-- Resultado real esperado: Productos=1564, PrecioPromedioTienda=3844.46
```

&nbsp;

```sql
-- Paso 2: subir 20%, dentro de una transacción (para poder deshacer con seguridad)
BEGIN TRANSACTION;
UPDATE pt
SET pt.Precio = ROUND(pt.Precio * 1.20, 2)
FROM dbo.PRECIO_TIENDA AS pt
INNER JOIN dbo.PRODUCTO AS p ON pt.IDProducto = p.IDProducto
INNER JOIN dbo.CATEGORIA AS c ON p.IDCategoria = c.IDCategoria
WHERE c.NombreCategoria = N'Webcams';

SELECT @@ROWCOUNT AS PreciosActualizados;
```

**Después del cambio, el nuevo promedio esperado (calculado, 3,844.46 × 1.20) es aproximadamente S/ 4,613.35.** Confírmalo con la misma consulta del Paso 1\.

```sql
-- Paso 3: confirmar o deshacer
COMMIT TRANSACTION;   -- si quieres dejar el cambio
-- o bien:
ROLLBACK TRANSACTION; -- si quieres volver exactamente a como estaba (úsalo si NO hiciste COMMIT todavía)
```

**Recomendación para clase (más segura que modificar datos reales):** en vez de hacer UPDATE, agrega una columna calculada a la VIEW (`PrecioPromocional = pt.Precio * 0.90`) y muéstrala en Power BI — así demuestras la conexión SQL→Power BI sin tocar los datos originales. El código exacto está en tu borrador docente (sección RECURSOS), ya verificado y correcto.

---

## 10\. TRABAJO AUTÓNOMO — Retos A a E, resueltos (tu borrador docente los dejaba en blanco)

> **Aviso importante:** el documento `Guia de laboratorio 13_BD_DOCENTE.docx` que ya tenías **no incluía ninguna solución** para los Retos A-E ni para el Desafío profesional — solo repetía la plantilla vacía del alumno. Aquí tienes los 5 resueltos y verificados.

### RETO A · Reporte comercial de productos

```sql
SELECT p.NombreProducto, c.NombreCategoria, m.NombreMarca, p.PrecioLista
FROM dbo.PRODUCTO AS p
INNER JOIN dbo.CATEGORIA AS c ON p.IDCategoria = c.IDCategoria
INNER JOIN dbo.MARCA AS m     ON p.IDMarca = m.IDMarca
WHERE p.PrecioLista > 500
ORDER BY p.PrecioLista DESC;
```

**Resultado real: 46,949 productos** (de 50,000) tienen precio de lista mayor a S/500. INNER JOIN es correcto aquí porque todo producto siempre tiene categoría y marca (son columnas obligatorias) — no se pierde ningún dato real al usar INNER en vez de LEFT.

**Relación 1:N:** una categoría tiene muchos productos (CATEGORIA 1 → N PRODUCTO) y una marca tiene muchos productos (MARCA 1 → N PRODUCTO); por eso en el resultado se repiten nombres de categoría/marca en varias filas — es normal, no es un error.

### RETO B · Clientes pendientes de compra

```sql
SELECT c.IDCliente, c.Nombre, c.Apellido
FROM dbo.CLIENTE AS c
LEFT JOIN dbo.PEDIDO AS p ON c.IDCliente = p.IDCliente
WHERE p.IDPedido IS NULL;
```

**Resultado real: 611 clientes** nunca han hecho un pedido. Un INNER JOIN aquí sería insuficiente porque devolvería únicamente clientes CON pedido — exactamente lo contrario de lo que pide Atención al Cliente.

### RETO C · Categorías sin movimiento

```sql
-- CATEGORIA a la derecha
SELECT c.IDCategoria, c.NombreCategoria
FROM dbo.PRODUCTO AS p
RIGHT JOIN dbo.CATEGORIA AS c ON p.IDCategoria = c.IDCategoria
WHERE p.IDProducto IS NULL;

-- Invertido, mismo resultado
SELECT c.IDCategoria, c.NombreCategoria
FROM dbo.CATEGORIA AS c
LEFT JOIN dbo.PRODUCTO AS p ON c.IDCategoria = p.IDCategoria
WHERE p.IDProducto IS NULL;
```

Ambas devuelven las mismas **3 categorías reales** del Ticket 02 (Accesorios, Componentes PC, Equipos de Red) — comprobando que RIGHT JOIN con una tabla a la derecha es idéntico a LEFT JOIN con esa misma tabla a la izquierda.

### RETO D · Diferencias entre sistemas

Es la misma consulta de conciliación del Ticket 03 (sección 6), con el mismo resultado real: **400 en ambos sistemas, 50 solo WEB, 50 solo ERP.**

### RETO E · Diagnóstico de consultas (distinta a la de clase)

**Primero, identificar índices existentes (regla del reto: no duplicar):** si `PEDIDO` solo tiene su clave primaria (`IDPedido`), no existe todavía un índice sobre `IDCliente` — por lo tanto SÍ se puede proponer uno nuevo sin duplicar.

```sql
-- Consulta distinta a la del Ticket 05: pedidos por intervalo de CLIENTES, no de productos
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT COUNT(*) AS TotalPedidos
FROM dbo.PEDIDO
WHERE IDCliente BETWEEN 5000 AND 5200;
```

**Resultado real verificado: 654 pedidos** caen en ese rango de 201 clientes.

```sql
CREATE NONCLUSTERED INDEX IX_PEDIDO_IDCliente ON dbo.PEDIDO (IDCliente);

-- Repetir exactamente la misma consulta y comparar
SELECT COUNT(*) AS TotalPedidos
FROM dbo.PEDIDO
WHERE IDCliente BETWEEN 5000 AND 5200;
```

El resultado de negocio debe seguir siendo **654** — si cambia, algo está mal con el índice o la consulta.

---

## 11\. Desafío profesional (modelo de respuesta, máx. 150 palabras)

> *"Primero revisaría si existe un índice sobre las columnas usadas en los JOIN y en el WHERE — con un millón de filas, un JOIN sin índice obliga a comparar cada fila de una tabla contra cada fila de la otra, lo cual es extremadamente costoso. Segundo, miraría el plan de ejecución real para identificar si aparece un Scan sobre una tabla grande en vez de un Seek. Tercero, verificaría si la consulta trae columnas o filas que en realidad no se necesitan (un SELECT \* innecesario, o un JOIN a una tabla cuyos datos ni siquiera se muestran). No crearía un índice nuevo a ciegas: antes mediría con SET STATISTICS IO/TIME, probaría el cambio, y compararía las lecturas lógicas antes y después — igual que hicimos en el Ticket 05\. Un índice mal elegido puede incluso empeorar las escrituras futuras sin mejorar esta consulta."*

---

## 12\. Checklist de entrega y resumen de hallazgos

**Entrega (igual que pide la guía):** 5 consultas con capturas \+ plan de ejecución \+ tabla antes/después \+ desafío técnico \+ conclusión, todo en **un solo PDF**. No se entregan CSV ni scripts sueltos.

### Hallazgos importantes que debes tener presentes al dictar la clase

1. **Los 3 scripts de "Preparación" (`01_CREAR_BD.sql`, `02_CARGAR_DATOS.sql`, `03_VALIDAR_BD.sql`) referenciados en la guía del alumno no existen para este dataset** — el notebook actual genera solo CSV, a propósito. Usa los 3 scripts correctos de la sección 1 de este documento.  
2. El borrador `Guia de laboratorio 13_BD_DOCENTE.docx` que ya tenías es **correcto y verificado en los Tickets 01, 02 y 03** (comprobé varios de sus ejemplos exactos contra el CSV real y coinciden).  
3. Pero ese mismo borrador **mezcla la resolución del Ticket 04 con un encabezado de "Ticket 05"**, y **nunca resuelve la consulta literal del Ticket 05** (usa un ejemplo distinto, de la tabla PEDIDO, en vez de DETALLE\_PEDIDO) — corregido en la sección 8 de este documento.  
4. Los **Retos A-E del trabajo autónomo y el Desafío profesional no tenían ninguna solución** en el borrador anterior — ya están resueltos arriba (sección 10-11), con números reales.  
5. Dos datos marcados como "ilustrativos, no verificados" en el borrador anterior (categorías sin productos, conciliación WEB/ERP) ya tienen aquí sus **números reales verificados**.  
6. Todas las cifras de este documento (266, 654, 9,999, 46,949, 611, 106,521, 3,844.46, etc.) fueron verificadas ejecutando las consultas contra los 10 CSV reales antes de entregarte este documento.
# 

# Solución completa del Laboratorio — NexoMarket Decision Room (Semana 12\)

Basado en: `GUIA_LABORATORIO_S12_ALUMNO.docx`, el notebook `NexoMarket_S08_Web_SQL_PowerBI.ipynb`, el CSV real `productos_nexomarket_50000.csv` (50,000 filas, ya generado) y tu propio borrador `SQLQuery8.sql` / `Crear View.txt` / `BI_medidas.md`.

**Todas las cifras de este documento fueron verificadas ejecutando las consultas contra los datos reales del CSV** (no están inventadas). Están explicadas de la forma más simple posible, paso por paso, para que puedas dictarlas tal cual a tus alumnos.

---

## 0\. Mapa general: qué archivo abro en cada momento

Piensa en esto como una cadena de 4 eslabones. Cada uno depende del anterior:

```
1) NexoMarket_S08_Web_SQL_PowerBI.ipynb   (Google Colab)
        ↓ genera
2) productos_nexomarket_50000.csv          (ya existe en tu carpeta S12, no hace falta regenerarlo)
        ↓ se importa a
3) SQL Server, tabla PRODUCTO               (SSMS o DBeaver)
        ↓ se consulta y se crea
4) VIEW vw_DecisionRoom  →  Power BI Desktop → archivo .pbix
```

**Dato importante para ti:** el CSV `productos_nexomarket_50000.csv` **ya está generado** en la carpeta `S12`. Si tus alumnos tienen problemas de internet o de Colab, pueden saltarse el Checkpoint 0 y usar directamente ese archivo — es el mismo que produce el notebook.

---

## 1\. Checkpoint 0 — Traer los datos desde la web (explicado simple)

**Qué le dices a la clase:** "Vamos a traer productos reales de una tienda de prueba de internet (se llama DummyJSON, es gratis y pública, solo para practicar). Luego un programa va a 'inflar' esos productos para que parezca que tenemos una tienda grande de verdad, con 50,000 ofertas."

**Qué hace el notebook, en 3 frases para un alumno:**

1. Pide a una página de internet (`dummyjson.com/products`) una lista de productos reales (nombre, categoría, precio, etc.).  
2. Como esa lista es corta, el notebook la "copia" muchas veces y le inventa datos nuevos de negocio (costo, cuánto se vendió en 30 días, quién lo provee, en qué ciudad está, si está activo o descontinuado) hasta llegar a 50,000 filas.  
3. Guarda todo en un archivo `productos_nexomarket_50000.csv`, que es el que van a cargar a SQL Server.

**Columnas reales del CSV (confírmalas en pantalla con tus alumnos):**

| Columna | Qué significa | Ejemplo real |
| :---- | :---- | :---- |
| `idOferta` | Número único de cada fila | 1 |
| `idProductoWeb` | A qué producto original de la web corresponde | 103 |
| `nombre` | Nombre del producto | Apple HomePod Mini Cosmic Grey |
| `categoria` | Tipo de producto | Smartphones |
| `marca` | Marca (puede faltar) | Apple |
| `sku` | Código interno | MOB-APP-APP-103 |
| `precio` | Precio de venta (soles) | 429.47 |
| `costo` | Costo del producto | 327.75 |
| `stock` | Unidades disponibles | 21 |
| `ventas30dias` | Unidades vendidas en 30 días | 22 |
| `rating` | Calificación (puede faltar) | 4.6 |
| `proveedor` | Quién lo provee (puede faltar) | Pacific Tech |
| `ciudad` | Ciudad | Lima |
| `estado` | ACTIVO o DESCONTINUADO | ACTIVO |
| `valorInventario` | Ya viene calculado \= precio × stock | 9018.87 |

**Evidencia que deben entregar:** una captura del notebook mostrando el dataframe, y 3 columnas que ellos elijan como útiles para gerencia (por ejemplo: `ventas30dias`, `stock`, `valorInventario`).

---

## 2\. Checkpoint 1 — Importar el CSV a SQL Server (paso a paso, sin saltarse nada)

Aquí es donde más se traban los alumnos. Dicta esto literal:

### Opción A — con el asistente de SSMS (la más fácil, recomendada)

1. Abre **SSMS** (SQL Server Management Studio) y conéctate a tu servidor.  
2. En el panel de la izquierda, clic derecho sobre **Databases** → **New Database...** → ponle el nombre `BD_NEXOMARKET` → **OK**.  
3. Clic derecho sobre `BD_NEXOMARKET` → **Tasks** (Tareas) → **Import Flat File...** (Importar archivo plano).  
4. En el asistente:  
   - Selecciona el archivo `productos_nexomarket_50000.csv`.  
   - En "New table name" escribe **PRODUCTO** (todo en mayúsculas, sin acentos).  
   - Avanza y revisa la pantalla de "Modify Columns" — ahí el asistente adivina el tipo de cada columna. Verifica que:  
     - `precio`, `costo`, `valorInventario` → `decimal` o `float` (NO texto).  
     - `stock`, `ventas30dias`, `idOferta`, `idProductoWeb` → `int`.  
     - `marca`, `proveedor`, `rating` → deben permitir **Allow Nulls \= True** (porque sí faltan datos en esas columnas).  
   - Termina el asistente (Finish).  
5. Verifica que diga "Success" al final (puede tardar 1-2 minutos por las 50,000 filas).

### Opción B — con SQL directo (si el asistente falla o quieres enseñar el CREATE TABLE)

```sql
IF DB_ID('BD_NEXOMARKET') IS NULL CREATE DATABASE BD_NEXOMARKET;
GO
USE BD_NEXOMARKET;
GO

IF OBJECT_ID('dbo.PRODUCTO','U') IS NOT NULL DROP TABLE dbo.PRODUCTO;
GO
CREATE TABLE dbo.PRODUCTO (
    idOferta        INT PRIMARY KEY,
    idProductoWeb   INT NOT NULL,
    nombre          NVARCHAR(200) NOT NULL,
    categoria       NVARCHAR(50)  NOT NULL,
    marca           NVARCHAR(100) NULL,
    sku             NVARCHAR(30)  NOT NULL,
    precio          DECIMAL(12,2) NOT NULL,
    costo           DECIMAL(12,2) NOT NULL,
    stock           INT NOT NULL,
    ventas30dias    INT NOT NULL,
    rating          DECIMAL(2,1)  NULL,
    proveedor       NVARCHAR(100) NULL,
    ciudad          NVARCHAR(50)  NOT NULL,
    estado          VARCHAR(20)   NOT NULL,
    valorInventario DECIMAL(14,2) NOT NULL
);
GO

-- Ajusta la ruta a donde tengas el CSV en el servidor
BULK INSERT dbo.PRODUCTO
FROM 'C:\NEXOMARKET\productos_nexomarket_50000.csv'
WITH (FORMAT='CSV', FIRSTROW=2, FIELDQUOTE='"', ROWTERMINATOR='0x0a', TABLOCK, CODEPAGE='65001');
GO
```

### Validación (igual en ambas opciones)

```sql
SELECT COUNT(*) AS totalRegistros FROM PRODUCTO;   -- debe dar 50000
SELECT TOP 10 * FROM PRODUCTO;
```

**Punto de control real (verificado):** si todo salió bien, `totalRegistros = 50000`. Si da menos, casi siempre es porque el asistente cortó la importación en una fila con una coma o comillas raras dentro del nombre del producto — revisa el mensaje de error del asistente.

---

## 3\. Los 8 retos — queries reales, resultados reales, explicación para cada alumno

> Recuerda a la clase la regla de oro del laboratorio: **"que una consulta ejecute no significa que responda correctamente al requerimiento."** Vas a usar esa regla tú mismo en el Boss Level (sección 4).

### Reto 1 · AND / OR

```sql
-- Version AND: las DOS condiciones deben cumplirse
SELECT idOferta, nombre, categoria, marca, stock, estado
FROM PRODUCTO
WHERE estado = 'ACTIVO' AND stock > 0;

SELECT COUNT(*) AS conAND FROM PRODUCTO WHERE estado = 'ACTIVO' AND stock > 0;
-- Resultado real: 37,335 filas

-- Version OR: basta con que se cumpla UNA
SELECT COUNT(*) AS conOR FROM PRODUCTO WHERE estado = 'ACTIVO' OR stock > 0;
-- Resultado real: 49,370 filas
```

**Explicación para el alumno, bien simple:** con `AND` pides las dos cosas a la vez (como pedir "quiero helado Y que sea de chocolate" — si no es de chocolate, no sirve). Con `OR` te conformas con una de las dos (como decir "quiero helado O quiero chocolate" — aceptas cualquiera de los dos). Por eso `OR` siempre da **igual o más** resultados que `AND`: aquí pasamos de 37,335 a 49,370, una diferencia de 12,035 filas "nuevas". Esas 12,035 se explican por dos grupos que `OR` sí acepta y `AND` no (verificado): **9,465** productos `DESCONTINUADO` que todavía tienen stock \> 0 (entran por la parte `stock>0`), más **2,570** productos `ACTIVO` con stock \= 0 (entran por la parte `estado='ACTIVO'`). 9,465 \+ 2,570 \= 12,035 — cuadra exacto. Es un buen ejercicio para que la clase compruebe la aritmética ella misma.

### Reto 2 · IN

**⚠️ Aviso importante para ti, antes de dictar esto:** la guía dice "Laptop, Tablet o Smartphone" (singular). **Los nombres reales en la base de datos son plurales: `Laptops`, `Tablets`, `Smartphones`.** Si un alumno escribe `IN ('Laptop','Tablet','Smartphone')` (como dice la guía al pie de la letra), **la consulta ejecuta sin error pero devuelve 0 filas.** Es el ejemplo perfecto para reforzar la regla de oro del laboratorio. Pídeles primero:

```sql
SELECT DISTINCT categoria FROM PRODUCTO ORDER BY categoria;
```

para que ellos mismos descubran los nombres reales (hay 24 categorías en total: Beauty, Fragrances, Furniture, Groceries, Home Decoration, Kitchen Accessories, Laptops, Mens Shirts, Mens Shoes, Mens Watches, Mobile Accessories, Motorcycle, Skin Care, Smartphones, Sports Accessories, Sunglasses, Tablets, Tops, Vehicle, Womens Bags, Womens Dresses, Womens Jewellery, Womens Shoes, Womens Watches). Luego:

```sql
SELECT idOferta, nombre, categoria, marca, precio, stock
FROM PRODUCTO
WHERE categoria IN ('Laptops', 'Tablets', 'Smartphones');
-- Resultado real: 6,142 filas
```

**Explicación simple:** `IN` es una forma corta de escribir varios `OR` sobre la misma columna. `categoria IN ('Laptops','Tablets','Smartphones')` es exactamente lo mismo que `categoria='Laptops' OR categoria='Tablets' OR categoria='Smartphones'`, pero más fácil de leer.

### Reto 3 · BETWEEN

```sql
SELECT idOferta, nombre, categoria, precio
FROM PRODUCTO
WHERE precio BETWEEN 1500 AND 3000
ORDER BY precio;
-- Resultado real: 2,782 filas
```

**Explicación simple:** `BETWEEN 1500 AND 3000` incluye los dos extremos (1500 y 3000 si existieran exactos). Es lo mismo que escribir `precio >= 1500 AND precio <= 3000`. (Dato real: no hay ningún producto con precio exactamente 1500.00 o 3000.00 en los datos — son todos decimales intermedios, útil para explicar que "incluir el extremo" no siempre cambia el resultado si no hay un dato justo en ese punto).

### Reto 4 · LIKE

```sql
SELECT idOferta, nombre, categoria, precio FROM PRODUCTO WHERE nombre LIKE '%Pro%';  -- contiene "Pro": 1,536 filas
SELECT idOferta, nombre, categoria, precio FROM PRODUCTO WHERE nombre LIKE 'Pro%';   -- empieza con "Pro": 256 filas
SELECT idOferta, nombre, categoria, precio FROM PRODUCTO WHERE nombre LIKE '%Pro';   -- termina en "Pro": 505 filas
```

**Explicación simple:** el símbolo `%` significa "aquí puede haber cualquier cosa, o nada". `'%Pro%'` \= "en cualquier parte del nombre aparece Pro" (encuentra "iPhone 13 **Pro**", "**Pro**tein Powder", "Huawei Matebook X **Pro**"). `'Pro%'` \= "el nombre empieza con Pro". `'%Pro'` \= "el nombre termina en Pro". Pregúntales: ¿cuál se parece más al buscador de una tienda online? (Respuesta: `'%Pro%'`, porque busca la palabra esté donde esté).

### Reto 5 · IS NULL

```sql
-- TRAMPA INTENCIONAL: ejecútala primero y pide que adivinen por qué falla
SELECT * FROM PRODUCTO WHERE proveedor = NULL;   -- devuelve 0 filas, SIEMPRE, aunque sí haya NULL

-- Version correcta
SELECT idOferta, nombre, proveedor FROM PRODUCTO WHERE proveedor IS NULL;
SELECT COUNT(*) AS sinProveedor FROM PRODUCTO WHERE proveedor IS NULL;
-- Resultado real: 3,567 filas
```

**Explicación simple para un niño de 10 años:** `NULL` no es un valor, es como una casilla vacía en un formulario — no dice "cero" ni "no sé", simplemente no tiene nada escrito. Por eso `=` no funciona con él: no puedes comparar "nada" con "nada" usando el signo igual. Para preguntar "¿está vacía esta casilla?" existe una pregunta especial: `IS NULL`. Comprobación matemática: 50,000 − 3,567 \= 46,433 productos **sí** tienen proveedor (verifícalo con `WHERE proveedor IS NOT NULL`).

### Reto 6 · DISTINCT

```sql
SELECT DISTINCT marca FROM PRODUCTO ORDER BY marca;
SELECT COUNT(DISTINCT marca) AS cantidadMarcas FROM PRODUCTO;
-- Resultado real: 64 marcas distintas
```

**Explicación simple:** `DISTINCT` no borra nada de la tabla — solo le pide a SQL que, en el resultado que te muestra, no repita el mismo valor dos veces. Es como pedir "dime qué sabores de helado hay en la tienda" en vez de "dime el sabor de cada helado que se vendió" (donde "chocolate" aparecería mil veces).

### Reto 7 · TOP \+ ORDER BY

```sql
SELECT TOP 10 idOferta, nombre, categoria, marca, precio, stock
FROM PRODUCTO
WHERE estado = 'ACTIVO' AND stock > 0
ORDER BY precio DESC;
```

**Resultado real (los 10 más caros disponibles):** los 10 primeros son todos **"Durango SXT RWD"** (categoría Vehicle), con precios entre S/ 163,223 y S/ 165,286 — un hallazgo real y válido: hay un modelo de vehículo que domina completamente el tope de precios. Es un buen momento para preguntar a la clase: "¿tiene sentido comparar un auto con un celular en el mismo ranking de precios? ¿Qué le faltaría a esta consulta para ser más útil a gerencia?" (Respuesta esperada: filtrar por categoría, o separar el análisis por categoría — eso es justo lo que se hace con `GROUP BY` en semanas posteriores).

**Explicación simple:** `TOP 10` sin `ORDER BY` solo te da "10 filas cualesquiera" — no necesariamente las más caras. `ORDER BY precio DESC` ordena de mayor a menor **antes** de recortar las 10\. El orden de las palabras importa: primero se ordena, luego se recorta.

### Reto 8 · CASE

Usamos los mismos umbrales que ya definiste en tu borrador (`SQLQuery8.sql`) — son los que debes enseñar, porque además calzan perfecto con el Reto 3 (BETWEEN 1500-3000 \= exactamente el segmento "MEDIO"):

```sql
SELECT idOferta, nombre, categoria, precio, stock,
    CASE
        WHEN precio < 1500 THEN 'ECONOMICO'
        WHEN precio <= 3000 THEN 'MEDIO'
        ELSE 'PREMIUM'
    END AS segmentoPrecio,
    CASE
        WHEN stock = 0 THEN 'AGOTADO'
        WHEN stock BETWEEN 1 AND 10 THEN 'CRITICO'
        WHEN stock BETWEEN 11 AND 30 THEN 'BAJO'
        ELSE 'DISPONIBLE'
    END AS estadoStock
FROM PRODUCTO;
```

**Resultado real de la distribución (sobre las 50,000 filas):**

- `segmentoPrecio`: ECONOMICO \= 40,089 · MEDIO \= 2,782 · PREMIUM \= 7,129.  
- `estadoStock` (sin excluir descontinuados): AGOTADO \= 3,200 · el resto se reparte según el stock (ver sección 5 para la versión ya filtrada en la VIEW).

**Explicación simple:** `CASE` es como una serie de preguntas en orden: "¿el precio es menor a 1500? si sí, ECONOMICO. Si no, ¿es 3000 o menos? si sí, MEDIO. Si ninguna de las anteriores, PREMIUM." SQL se detiene en la primera condición que se cumple — por eso el orden de las líneas en el `CASE` importa. Y no, `CASE` **no cambia nada en la tabla real** — solo crea una columna nueva únicamente para el resultado que estás mirando en ese momento.

---

## 4\. Boss Level — el reto con trampa real (muy importante, léelo completo)

La guía pide, textualmente: *"Obtén 10 productos Laptop o Tablet, entre S/1500 y S/3000, disponibles, con proveedor, cuyo nombre contenga Pro, no descontinuados, ordenados de mayor a menor precio y clasificados como ECONÓMICO/MEDIO/PREMIUM."*

**Si armas la consulta exactamente como está escrita, con los datos reales de tu CSV, el resultado es 0 FILAS.** Verificado:

```sql
SELECT nombre, categoria, precio, stock, proveedor, estado,
    CASE WHEN precio<1500 THEN 'ECONOMICO' WHEN precio<=3000 THEN 'MEDIO' ELSE 'PREMIUM' END AS segmentoPrecio
FROM PRODUCTO
WHERE categoria IN ('Laptops','Tablets')
  AND precio BETWEEN 1500 AND 3000
  AND stock > 0
  AND nombre LIKE '%Pro%'
  AND proveedor IS NOT NULL
  AND estado <> 'DESCONTINUADO';
-- Resultado real: 0 filas
```

**Por qué pasa esto (verificado):** todos los productos de Laptops/Tablets cuyo nombre contiene "Pro" (Apple MacBook Pro, Asus Zenbook Pro, Huawei Matebook X Pro) cuestan **entre S/ 4,364 y S/ 8,960** en esta base — ninguno cae en el rango S/1500-3000. Ese rango de precio corresponde a otro tipo de producto (celulares, accesorios), que no tiene "Pro" en el nombre dentro de esas categorías.

**Esto NO es un error tuyo ni del alumno — es exactamente la lección que el propio laboratorio anuncia desde el inicio:** *"que una consulta ejecute no significa que responda correctamente al requerimiento."* Un resultado de 0 filas es una respuesta de negocio válida ("no existe ese producto en ese rango"), no un error técnico. Puedes usarlo como el mejor ejemplo de toda la sesión.

**Dos caminos para seguir, según qué quieras enseñar:**

**Opción A — enseñar a interpretar el cero (recomendada pedagógicamente):** deja que los alumnos ejecuten la consulta tal cual la pide la guía, que obtengan 0 filas, y pídeles que escriban qué le dirían a gerencia (ejemplo de respuesta esperada: *"No tenemos laptops ni tablets de línea Pro en ese rango de precio; nuestras Pro cuestan entre S/4,364 y S/8,960. Si gerencia quiere algo 'Pro' y económico, tendría que ampliar el rango de precio o buscar en otra categoría."*).

**Opción B — ajustar el rango para que sí aparezcan filas y puedan practicar el resto de la sintaxis completa:**

```sql
SELECT TOP 10 nombre, categoria, precio, stock, proveedor, estado,
    CASE WHEN precio<1500 THEN 'ECONOMICO' WHEN precio<=3000 THEN 'MEDIO' ELSE 'PREMIUM' END AS segmentoPrecio
FROM PRODUCTO
WHERE categoria IN ('Laptops','Tablets')
  AND precio BETWEEN 3000 AND 9000
  AND stock > 0
  AND nombre LIKE '%Pro%'
  AND proveedor IS NOT NULL
  AND estado <> 'DESCONTINUADO'
ORDER BY precio DESC;
-- Resultado real: 527 filas; los 10 primeros son todos "Apple MacBook Pro 14 Inch Space Grey"
-- (el más caro: S/ 8,957.37, proveedor CompuMayorista; todos clasificados PREMIUM)
```

Esta opción conserva **todos** los operadores que pide el reto (IN, BETWEEN, stock\>0, LIKE, IS NOT NULL, \<\>, ORDER BY, CASE) — solo cambia el número del rango de precio. Es más fiel al objetivo pedagógico que la salida de tu propio borrador (`SQLQuery8.sql`), que había resuelto el problema **quitando el filtro LIKE '%Pro%' y subiendo el tope a 5000** — funciona, pero deja de practicar el operador LIKE dentro del mismo reto. Te recomiendo la Opción A en clase (para la discusión) y, si quieren practicar escribiendo la consulta completa, la Opción B.

---

## 5\. Decision Room — la VIEW `vw_DecisionRoom`

Tu borrador en `Crear View.txt` ya está correcto. Aquí la dejo verificada y lista para dictar tal cual:

```sql
CREATE OR ALTER VIEW vw_DecisionRoom
AS
SELECT
    idOferta, nombre, categoria, marca, precio, costo, stock, ventas30dias, rating, ciudad,
    CASE
        WHEN precio < 1500 THEN 'ECONOMICO'
        WHEN precio <= 3000 THEN 'MEDIO'
        ELSE 'PREMIUM'
    END AS segmentoPrecio,
    CASE
        WHEN stock = 0 THEN 'AGOTADO'
        WHEN stock BETWEEN 1 AND 10 THEN 'CRITICO'
        WHEN stock BETWEEN 11 AND 30 THEN 'BAJO'
        ELSE 'DISPONIBLE'
    END AS estadoStock,
    precio * stock AS valorInventario
FROM PRODUCTO
WHERE estado <> 'DESCONTINUADO';
GO

SELECT TOP 20 * FROM vw_DecisionRoom ORDER BY ventas30dias DESC;
```

**Resultados reales verificados:**

- La VIEW queda con **39,905 filas** (50,000 − 10,095 descontinuados).  
- Distribución real de `estadoStock` dentro de la VIEW: AGOTADO \= 2,570 · **CRITICO \= solo 37** · BAJO \= 33,710 · DISPONIBLE \= 3,588.

**Aviso para ti:** el número de productos en estado `CRITICO` es muy pequeño (37 de 39,905). No es un error — con estos umbrales (1-10 unidades) y este dataset, casi no hay productos ahí. Es un dato real y útil para un KPI gerencial ("solo el 0.09% de nuestro catálogo activo está en stock crítico"), pero avísale a la clase para que no piensen que su consulta está mal si ven un número pequeño.

---

## 6\. BONUS · Power BI, explicado como para alguien que nunca lo abrió

Dicta esto tal cual, paso por paso, sin saltarte ninguno. Asume que el alumno nunca vio Power BI en su vida.

### Antes de empezar

Power BI Desktop es un programa (gratis para Windows) que se conecta a tus datos y te deja armar tarjetas de números y gráficos arrastrando cosas con el mouse — no hace falta programar nada aquí.

### PASO 1 — Conectar Power BI a tu base de datos

1. Abre **Power BI Desktop** (el ícono amarillo con el gráfico de barras).  
2. En la pantalla de inicio, arriba a la izquierda, haz clic en **"Obtener datos"** (Get Data).  
3. En la lista que aparece, busca y haz clic en **"SQL Server"**. Clic en **Conectar/Connect**.  
4. Te va a pedir dos cosas:  
   - **Servidor:** el nombre de tu servidor SQL Server (por ejemplo `localhost` o el nombre que uses en SSMS).  
   - **Base de datos:** escribe `BD_NEXOMARKET`.  
5. Deja el modo de conectividad en **"Import"** (no "DirectQuery") — así Power BI copia los datos y va más rápido.  
6. Clic en **Aceptar/OK**. Si te pide usuario y contraseña, usa las mismas credenciales que usas en SSMS.

### PASO 2 — Elegir la VIEW

1. Se abre una ventana llamada **"Navegador"** con la lista de tablas y vistas de tu base de datos.  
2. Busca en la lista **`dbo.vw_DecisionRoom`** (es la VIEW que creaste en el paso 5\) y marca su casilla ☑.  
3. Clic en **"Cargar"** (Load). Espera unos segundos — Power BI está copiando las 39,905 filas.

### PASO 3 — Crear las 2 medidas (KPI)

Una "medida" es una fórmula que Power BI calcula sola. Vamos a crear 2:

1. En el panel derecho ("Campos"), busca `vw_DecisionRoom`. Haz clic derecho sobre su nombre → **"Nueva medida"** (New measure).  
2. En la barra de fórmula que aparece arriba, borra lo que haya y escribe exactamente:

```dax
Productos Criticos =
CALCULATE(
    COUNTROWS(vw_DecisionRoom),
    vw_DecisionRoom[estadoStock] = "CRITICO"
)
```

&nbsp;

3. Presiona **Enter**. Debería aparecer un nuevo elemento llamado "Productos Criticos" en la lista de campos (tiene un ícono de calculadora).  
4. Repite el proceso (clic derecho → Nueva medida) para la segunda:

```dax
Valor Total Inventario =
SUM(vw_DecisionRoom[valorInventario])
```

&nbsp;

**Resultado real que deberías obtener:** `Productos Criticos` \= **37**. `Valor Total Inventario` ≈ **S/ 5,241,957,720** (cinco mil millones — recuerda que incluye el modelo "Durango SXT RWD" con precios de más de S/ 160,000; coméntalo con la clase como ejemplo de cómo un solo producto caro puede "inflar" un KPI de inventario).

### PASO 4 — Poner las 2 tarjetas (KPI) en el lienzo

1. En el panel derecho ("Visualizaciones"), haz clic en el ícono de **"Tarjeta"** (Card — parece un cuadrito con un número grande). Se crea un recuadro vacío en el centro.  
2. Con ese recuadro todavía seleccionado, ve al panel de "Campos" y **arrastra** `Productos Criticos` hacia adentro del recuadro (o simplemente marca su casilla). Debería mostrar el número **37**.  
3. Haz clic en un espacio vacío del lienzo para deseleccionar, y repite: clic en el ícono de Tarjeta otra vez → arrastra `Valor Total Inventario` adentro.  
4. Mueve y acomoda las dos tarjetas en la parte de arriba de la pantalla, una al lado de la otra.

### PASO 5 — Gráfico 1: ventas por categoría

1. Haz clic en un espacio vacío del lienzo.  
2. En "Visualizaciones", elige el ícono de **"Gráfico de barras agrupadas"** (el de barras verticales).  
3. Arrastra el campo `categoria` hacia el área **"Eje"** (Axis).  
4. Arrastra el campo `ventas30dias` hacia el área **"Valores"** (Values). Por defecto Power BI lo va a **sumar** (`Suma de ventas30dias`) — eso es lo que quieres.  
5. Resultado real que vas a ver: la categoría con más ventas acumuladas es **Kitchen Accessories** (124,222 unidades vendidas en 30 días entre todas sus ofertas), seguida de **Groceries** (112,160).

### PASO 6 — Gráfico 2: productos con alta venta y bajo stock

Este es el gráfico más "gerencial" de todos: muestra qué reponer con urgencia.

1. Clic en espacio vacío → elige otra vez **"Gráfico de barras"** (puede ser horizontal esta vez, para variar).  
2. Arrastra `nombre` al eje.  
3. Arrastra `ventas30dias` a valores.  
4. Ahora tienes que **filtrar** para que solo se vean los productos con poco stock: en el panel "Filtros" (a la derecha de Visualizaciones), arrastra el campo `estadoStock` hacia "Filtros en esta página" o "Filtros en este visual", y en el filtro marca solo **CRITICO** y **AGOTADO**.  
5. En el panel "Visualizaciones", busca el botón de **"Orden"** (los 3 puntitos arriba del gráfico) y ordena por `ventas30dias` de mayor a menor.  
6. Resultado real: arriba del todo aparece **"Samsung Galaxy S7"** (Smartphones, stock \= 0, 77 unidades vendidas en 30 días) — un producto que se vende muchísimo pero **ya no hay stock**. Ese es exactamente el tipo de alerta que gerencia necesita ver primero.

### PASO 7 — El segmentador (slicer)

1. Clic en espacio vacío → en Visualizaciones, elige el ícono de **"Segmentación"** (Slicer — parece una cajita con una línea).  
2. Arrastra el campo `categoria` (o `marca`, si prefieres) dentro de ese recuadro.  
3. Se va a mostrar una lista con casillas de cada categoría. Cuando el alumno hace clic en una, **todos los demás gráficos y tarjetas de la pantalla se actualizan solos** para mostrar solo esa categoría — eso es lo que hace un dashboard interactivo.

### PASO 8 — Guardar el archivo

1. Arriba a la izquierda, clic en **Archivo → Guardar como**.  
2. Ponle de nombre **`S12_NexoMarket_APELLIDO.pbix`** (reemplaza APELLIDO por el apellido del alumno) — fíjate que termine en `.pbix`, esa es la extensión de los archivos de Power BI.  
3. Ese archivo `.pbix` es justamente lo que tienen que subir como evidencia del bonus.

**Si un alumno no tiene Power BI instalado o no puede conectarse al servidor:** acepta capturas de pantalla de los 2 KPI y los 2 gráficos construidos en clase (proyectados por ti), más su propia interpretación escrita — así no se queda sin nota por un tema de instalación.

---

## 7\. Gerente por 60 segundos (respuesta modelo)

> "Nuestro análisis muestra que el producto **Samsung Galaxy S7** tiene 0 unidades en stock pero vendió 77 unidades en los últimos 30 días — es el caso más urgente de toda la categoría CRITICO/AGOTADO. Por eso recomendamos **priorizar su reposición esta semana**, antes que la de productos con stock agotado pero poca venta reciente (como relojes de lujo de baja rotación), que pueden esperar."

---

## 8\. Retos de aprendizaje autónomo (A-G) — respuestas de referencia

**Reto A · Compras** — 15 productos ACTIVOS, stock 1-10, con proveedor, más vendidos en 30 días:

```sql
SELECT TOP 15 nombre, categoria, stock, proveedor, ventas30dias
FROM PRODUCTO
WHERE estado='ACTIVO' AND stock BETWEEN 1 AND 10 AND proveedor IS NOT NULL
ORDER BY ventas30dias DESC;
```

*Decisión esperada de Compras:* reabastecer primero los que combinan stock muy bajo (≤10) con alta venta reciente — riesgo inminente de quiebre de stock.

**Reto B · Marketing** — PREMIUM (precio \> 3000, según tus umbrales), stock \> 30, ventas30dias bajas:

```sql
SELECT nombre, categoria, precio, stock, ventas30dias
FROM PRODUCTO
WHERE precio > 3000 AND stock > 30
ORDER BY ventas30dias ASC;
```

*Dato real:* hay **630** productos PREMIUM (precio \> 3000\) con stock \> 30; sus ventas en 30 días van de 1 a 69 unidades (promedio ≈20). Los 2 peores casos reales para proponer campaña: **"Charger SXT RWD"** (Vehicle, S/130,740.91, stock 34, solo 1 venta en 30 días) y **"Asus Zenbook Pro Dual Screen Laptop"** (S/6,186.68, stock 32, solo 1 venta) — material real para que el alumno proponga una campaña (ej. descuento temporal, promoción cruzada, destacar en el dashboard).

**Reto C · Calidad de datos** — proveedor o rating NULL:

```sql
SELECT COUNT(*) AS registrosIncompletos
FROM PRODUCTO WHERE proveedor IS NULL OR rating IS NULL;
-- Resultado real: 5,231 filas
```

*Por qué afecta un dashboard:* si un gráfico agrupa por proveedor o promedia el rating sin excluir los NULL a propósito, esos 5,231 registros quedan invisibles o distorsionan el promedio — gerencia podría tomar una decisión sin saber que le falta el 10% de la información.

**Reto D · SQL Detective** — ejemplos de errores intencionales \+ corrección:

```sql
-- Error con NULL
SELECT * FROM PRODUCTO WHERE proveedor = NULL;        -- da 0 filas siempre
SELECT * FROM PRODUCTO WHERE proveedor IS NULL;       -- correcta: 3,567 filas

-- Error con AND/OR
SELECT COUNT(*) FROM PRODUCTO WHERE categoria = 'Laptops' AND categoria = 'Tablets'; -- da 0, una fila no puede tener 2 categorías a la vez
SELECT COUNT(*) FROM PRODUCTO WHERE categoria = 'Laptops' OR categoria = 'Tablets';  -- correcta

-- Error con TOP
SELECT TOP 10 * FROM PRODUCTO WHERE precio > 1000;             -- "10 cualquiera", no los más caros
SELECT TOP 10 * FROM PRODUCTO WHERE precio > 1000 ORDER BY precio DESC; -- correcta
```

**Reto E · CASE Challenge** — rotación según ventas30dias (propuesta didáctica, verificada):

```sql
SELECT nombre, ventas30dias,
    CASE
        WHEN ventas30dias = 0 THEN 'SIN VENTAS'
        WHEN ventas30dias BETWEEN 1 AND 10 THEN 'BAJA'
        WHEN ventas30dias BETWEEN 11 AND 40 THEN 'MEDIA'
        ELSE 'ALTA'
    END AS rotacion
FROM PRODUCTO;
```

*Justificación de los rangos:* el máximo real de `ventas30dias` observado en los productos filtrados ronda \~100 unidades en 30 días para los más vendidos; estos cortes separan claramente "no se mueve" de "se mueve mucho", pero son una propuesta — pide a cada alumno justificar los suyos con un dato real de su consulta.

**Reto F · Nueva VIEW** — `vw_AlertaReposicion`:

```sql
CREATE OR ALTER VIEW vw_AlertaReposicion
AS
SELECT idOferta, nombre, categoria, marca, stock, ventas30dias, proveedor
FROM PRODUCTO
WHERE estado = 'ACTIVO'
  AND stock BETWEEN 1 AND 10
  AND ventas30dias > 0;
GO
```

**Reto G · Reclutamiento** — 5 productos disponibles más baratos, de 3 categorías, con rating informado, no descontinuados (escribir ANTES de ejecutar):

```sql
SELECT TOP 5 nombre, categoria, precio, rating
FROM PRODUCTO
WHERE estado <> 'DESCONTINUADO'
  AND stock > 0
  AND rating IS NOT NULL
  AND categoria IN ('Groceries','Kitchen Accessories','Sports Accessories')
ORDER BY precio ASC;
```

*Resultado real (los más baratos de todo el catálogo disponible):* productos como **"Lemon"** (Groceries) aparecen desde S/ 2.46 — útil para mostrar que el reto funciona con datos reales y muy económicos.

---

## 8.1 Mini reto autónomo de decisión (no te lo saltes — es una entrega obligatoria aparte)

La guía pide, después de los retos A-G, que el alumno elija UNO de sus propios resultados y responda 4 preguntas. No es opcional ni es lo mismo que "Gerente por 60 segundos" (esa es sobre el Boss Level; esta es sobre cualquier resultado de los retos A-G). Ejemplo de respuesta modelo, usando el Reto A (Compras) como base:

1. **¿Qué observaste?** "Encontré productos con stock entre 1 y 10 unidades que, aun así, siguen vendiéndose activamente (hasta 32 unidades en 30 días para 'Green Crystal Earring')."  
2. **¿Qué riesgo u oportunidad representa?** "Riesgo de quiebre de stock en los próximos días si la venta se mantiene al mismo ritmo; oportunidad de evitar perder esas ventas si se repone a tiempo."  
3. **¿Qué decisión propones?** "Generar una orden de reposición prioritaria para los 5 productos con menor stock y mayor venta de esa lista, antes de fin de semana."  
4. **¿Qué dato adicional pedirías antes de ejecutar esa decisión?** "El tiempo de entrega real de cada proveedor (`proveedor`) — no toda reposición llega con la misma rapidez, y ese dato no está en esta tabla."

**Por qué importa:** es la pregunta 4 la que más alumnos se saltan, y es justamente la que enseña que una decisión de negocio casi nunca se toma con un solo reporte — siempre falta un dato más. Exígela en la rúbrica.

---

## 8.2 Puente hacia la próxima semana (frase de cierre que debes decir en voz alta)

La guía termina con esta pregunta, no la dejes pasar: *"¿qué ocurre cuando la información necesaria ya no está en una sola tabla y la consulta empieza a demorarse?"*

**Qué les dices:** "Hoy todo vivió en una sola tabla gigante, `PRODUCTO`. Eso funciona para 50,000 filas, pero en una empresa real la información de ventas, clientes y productos casi nunca vive en una sola tabla — y cuando la unes con consultas cada vez más grandes, empiezan a demorarse. La próxima semana vamos a ver cómo resolver eso." (Conecta directamente con el trabajo de modelo estrella / agregaciones que ya tienes preparado para la siguiente sesión, si es el que sigue en tu cronograma.)

---

## 9\. Checklist de entrega (corrige el nombre de archivo)

La guía que tienes dice literalmente `APELLIDO_NOMBRE_S08.sql`, porque el documento fue reciclado de la Semana 8\. **Dile a tus alumnos que el nombre correcto esta semana es con S12**, para que no se confundan con otra entrega:

- `APELLIDO_NOMBRE_S12.sql` → 8 retos \+ Boss Level \+ VIEW.  
- 2-4 capturas de evidencia (Checkpoint 0, importación exitosa, algún reto, el Boss Level).  
- Si completaron el bonus: captura del mini dashboard, o el archivo `S12_NexoMarket_APELLIDO.pbix`.  
- `APELLIDO_NOMBRE_S12_AUTONOMO.sql` → retos A-G.  
- Reflexión breve: "Lo que aprendí al convertir una pregunta de negocio en SQL".

---

## 10\. Resumen de hallazgos que debes tener presentes al dictar la clase

1. **El Boss Level, tal como está escrito en la guía, da 0 filas con los datos reales** — no es un error de nadie, es una lección real sobre interpretar resultados vacíos (sección 4).  
2. **La guía dice categorías en singular ("Laptop, Tablet, Smartphone"); los datos reales están en plural ("Laptops", "Tablets", "Smartphones")** — oriéntalos a descubrirlo con `SELECT DISTINCT categoria` antes de la Reto 2\.  
3. **El nombre de archivo de entrega en la guía dice "S08"** (heredado de una plantilla anterior) — corrígelo a "S12" al dictar la instrucción de entrega.  
4. **El KPI "Productos Críticos" da un número pequeño (37)** con los umbrales de tu propio borrador — es un dato real, no un error de la consulta.  
5. Todas las cifras de este documento (37,335 / 49,370 / 6,142 / 2,782 / 1,536 / 3,567 / 64 / 630 / 527 / 39,905 / 37 / 5,241,957,720, etc.) fueron verificadas ejecutando las consultas sobre el CSV real de 50,000 filas antes de entregarte este documento — no son estimaciones.  
6. **No te saltes el "Mini reto autónomo de decisión"** (sección 8.1) — es una entrega distinta de "Gerente por 60 segundos" y muchos alumnos la confunden o la omiten; en especial la pregunta 4 ("¿qué dato adicional pedirías?") es la que más valor pedagógico tiene.

**Revisión de esta versión (22/11/2026):** releí el documento completo contra la guía y corregí 2 imprecisiones que tenía la primera versión — la explicación de la diferencia AND/OR ahora desglosa las dos partes exactas (9,465 \+ 2,570 \= 12,035), y el dato del Reto B de Marketing usaba el umbral equivocado (precio \> 1000 en vez de precio \> 3000); el número correcto, verificado, es 630 productos. También agregué la sección "Mini reto autónomo de decisión" y el puente de cierre, que faltaban por completo en la primera versión.
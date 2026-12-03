-- Motor utilizado: SQL Server (SSMS)
-- Módulo 5, Pre-entrega: Consultas con JOINs para el proyecto
-- Base de datos: Ventas_Tech_DB
-- Antes de correr este archivo: ventas_tech_db.sql (Módulo 3) y m5_regiones.sql (Módulo 5)
-- Autor: Darío Villar

USE Ventas_Tech_DB;
GO


-- Consulta 1: Vista base del proyecto (INNER JOIN)
-- Propósito: reunir en una sola fila cada venta con los datos del cliente, el producto,
-- la categoría y la región. Es la fuente de datos principal para Power BI.
SELECT
    v.id_venta,
    v.fecha_venta,
    c.id_cliente,
    c.nombre                              AS cliente,
    c.ciudad,
    r.nombre_region                       AS region,
    p.nombre_producto                     AS producto,
    cat.nombre_categoria                  AS categoria,
    v.cantidad,
    v.precio_unitario,
    v.cantidad * v.precio_unitario        AS total_venta
FROM ventas AS v
INNER JOIN clientes   AS c   ON v.id_cliente   = c.id_cliente
INNER JOIN regiones   AS r   ON c.id_region    = r.id_region
INNER JOIN productos  AS p   ON v.id_producto  = p.id_producto
INNER JOIN categorias AS cat ON p.id_categoria = cat.id_categoria
ORDER BY v.fecha_venta, v.id_venta;
-- Hallazgo: la vista devuelve las 10 ventas completas. AMBA y Noroeste, con un solo cliente
-- cada una, concentran el 74% de lo facturado (2.640 y 2.100 de un total de 6.444), mientras
-- que Cuyo aporta solo 510. Cuyo es la región con más margen para crecer.


-- Consulta 2: Clientes sin ventas (LEFT JOIN)
-- Propósito: detectar clientes registrados que nunca compraron, para que CRM los contacte.
SELECT
    c.nombre,
    c.email,
    c.fecha_registro
FROM clientes AS c
LEFT JOIN ventas AS v ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL;
-- Hallazgo: la consulta devuelve 0 filas. Los 5 clientes registrados compraron al menos una
-- vez, así que CRM no tiene clientes inactivos y puede enfocarse en fidelizar y en captar nuevos.


-- Consulta 3: Productos sin ventas (LEFT JOIN)
-- Propósito: identificar artículos del catálogo sin movimiento, para que el área de
-- producto decida si los promociona o los discontinúa.
SELECT
    p.nombre_producto,
    cat.nombre_categoria AS categoria,
    p.precio
FROM productos AS p
INNER JOIN categorias AS cat ON p.id_categoria = cat.id_categoria
LEFT JOIN ventas AS v        ON p.id_producto  = v.id_producto
WHERE v.id_venta IS NULL;
-- Hallazgo: la consulta devuelve 0 filas. Los 6 productos del catálogo tuvieron ventas en
-- marzo, así que el área de producto no necesita discontinuar ni liquidar artículos.


-- Consulta 4: Consolidado por canal (UNION ALL)
-- Propósito: comparar lo facturado por la sucursal de AMBA contra las sucursales del interior.
-- La columna canal no existe en las tablas: se crea como texto fijo en cada SELECT.
SELECT
    canal,
    SUM(total) AS total_canal
FROM (
    SELECT v.fecha_venta, v.cantidad * v.precio_unitario AS total, 'Sucursal AMBA' AS canal
    FROM ventas AS v
    INNER JOIN clientes AS c ON v.id_cliente = c.id_cliente
    WHERE c.id_region = 1
    UNION ALL
    SELECT v.fecha_venta, v.cantidad * v.precio_unitario AS total, 'Sucursales del interior' AS canal
    FROM ventas AS v
    INNER JOIN clientes AS c ON v.id_cliente = c.id_cliente
    WHERE c.id_region <> 1
) AS consolidado
GROUP BY canal
ORDER BY total_canal DESC;
-- Hallazgo: las sucursales del interior facturan 3.804 (59%) y la de AMBA 2.640 (41%). AMBA
-- depende de un solo cliente, así que es el canal con más riesgo si ese cliente deja de comprar.

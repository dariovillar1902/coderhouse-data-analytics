-- Motor utilizado: SQL Server (SSMS)
-- Módulo 5, Pre-entrega: Consultas con JOINs para el proyecto
-- Base de datos: Ventas_Tech_DB (script ventas_tech_db.sql, actualizado con la tabla regiones)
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
-- cada una, concentran el 74% de lo facturado (2.640 y 2.100 de un total de 6.444).


-- Consulta 2: Clientes sin ventas (LEFT JOIN)
-- Propósito: detectar clientes registrados que nunca compraron, para que CRM los contacte.
SELECT
    c.nombre,
    c.email,
    c.fecha_registro
FROM clientes AS c
LEFT JOIN ventas AS v ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL;
-- Hallazgo: la consulta no devuelve filas. Los 5 clientes registrados compraron al menos
-- una vez, así que por ahora CRM no tiene clientes inactivos para recuperar.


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
-- Hallazgo: la consulta no devuelve filas. Los 6 productos del catálogo tuvieron ventas en
-- marzo, así que el área de producto no tiene artículos sin movimiento por ahora.


-- Consulta 4: Consolidado por origen (UNION ALL)
-- Propósito: comparar lo facturado en la primera y en la segunda semana de ventas.
-- La columna origen no existe en las tablas: se crea como texto fijo en cada SELECT.
SELECT
    origen,
    SUM(total) AS total_origen
FROM (
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Semana del 5 al 10 de marzo' AS origen
    FROM ventas
    WHERE fecha_venta BETWEEN '2024-03-05' AND '2024-03-10'
    UNION ALL
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Semana del 11 al 15 de marzo' AS origen
    FROM ventas
    WHERE fecha_venta BETWEEN '2024-03-11' AND '2024-03-15'
) AS consolidado
GROUP BY origen
ORDER BY MIN(fecha_venta);
-- Hallazgo: la primera semana facturó 3.620 (56%) y la segunda 2.824 (44%). La primera
-- incluye la venta más grande del mes, dos Laptop Pro 15 por 2.400 el 5 de marzo.

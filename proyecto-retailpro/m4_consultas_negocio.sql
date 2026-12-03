-- Motor utilizado: SQL Server (SSMS)
-- Módulo 4, Pre-entrega: Consultas SQL de negocio
-- Base de datos: Ventas_Tech_DB (creada en el Módulo 3)
-- Autor: Darío Villar

USE Ventas_Tech_DB;
GO


-- === CONSULTA 1: Resumen ejecutivo mensual ===
-- Total facturado, cantidad de pedidos y ticket promedio por mes

SELECT
    MONTH(fecha_venta)                                       AS mes,
    SUM(cantidad * precio_unitario)                          AS total_facturado,
    COUNT(*)                                                 AS cantidad_pedidos,
    CAST(AVG(cantidad * precio_unitario) AS DECIMAL(10,2))   AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;


-- === CONSULTA 2: Ranking de productos ===
-- Top 5 de productos por total facturado

SELECT TOP 5
    id_producto,
    SUM(cantidad)                   AS unidades_vendidas,
    SUM(cantidad * precio_unitario) AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC;


-- === CONSULTA 3: Clientes recurrentes ===
-- Clientes con más de un pedido

SELECT
    id_cliente,
    COUNT(*)                        AS cantidad_pedidos,
    SUM(cantidad * precio_unitario) AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC;


-- === CONSULTA 4: Productos por encima o por debajo del promedio ===
-- El promedio se calcula sobre los totales por producto, no sobre las filas de ventas

WITH totales_producto AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS total_facturado
    FROM ventas
    GROUP BY id_producto
)
SELECT
    id_producto,
    total_facturado,
    CASE
        WHEN total_facturado > (SELECT AVG(total_facturado) FROM totales_producto)
            THEN 'Por encima'
        ELSE 'Por debajo'
    END AS comparacion_promedio
FROM totales_producto
ORDER BY total_facturado DESC;


-- === HALLAZGOS ===
-- 1. El producto 1 (Laptop Pro 15) genera 3.600 de un total de 6.444, el 56% de la facturación
--    de marzo, y junto con el producto 3 (Monitor 4K 27) llega al 77%. Son los únicos por encima
--    del promedio por producto (1.074). Conviene cuidar su stock: un faltante de estos dos
--    productos afectaría casi toda la facturación.
-- 2. El producto 2 (Mouse Inalámbrico) es el que más unidades vende (13), pero el que menos
--    factura dentro del top 5 (364). Se puede aprovechar su rotación ofreciéndolo en combos
--    con productos de mayor precio.
-- 3. Los 5 clientes hicieron 2 pedidos cada uno, pero los clientes 1 y 5 concentran el 74% de
--    lo facturado (2.640 y 2.100). Conviene darles atención prioritaria y sumar clientes nuevos
--    para depender menos de ellos.

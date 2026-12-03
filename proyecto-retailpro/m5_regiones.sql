-- Motor utilizado: SQL Server (SSMS)
-- Módulo 5: agrega la dimensión regiones a Ventas_Tech_DB
-- La consigna del Módulo 5 pide sumar una dimensión geográfica para agrupar y filtrar en Power BI.
-- Orden de ejecución: ventas_tech_db.sql, después este archivo, después m5_consultas_joins.sql
-- Autor: Darío Villar

USE Ventas_Tech_DB;
GO


-- === SECCIÓN 1: DROP ===
-- Se quita primero la relación con clientes para que el script se pueda correr varias veces

ALTER TABLE clientes DROP CONSTRAINT IF EXISTS fk_clientes_regiones;
ALTER TABLE clientes DROP COLUMN IF EXISTS id_region;
DROP TABLE IF EXISTS regiones;
GO


-- === SECCIÓN 2: CREATE ===

CREATE TABLE regiones (
    id_region     INT         PRIMARY KEY,
    nombre_region VARCHAR(50) NOT NULL
);

ALTER TABLE clientes ADD id_region INT;

ALTER TABLE clientes ADD CONSTRAINT fk_clientes_regiones
    FOREIGN KEY (id_region) REFERENCES regiones (id_region);
GO


-- === SECCIÓN 3: INSERT ===

INSERT INTO regiones (id_region, nombre_region) VALUES
  (1, 'AMBA'),
  (2, 'Centro'),
  (3, 'Cuyo'),
  (4, 'Noroeste');

-- Región de cada cliente según su ciudad
UPDATE clientes SET id_region = 1 WHERE id_cliente = 1;        -- Buenos Aires
UPDATE clientes SET id_region = 2 WHERE id_cliente IN (2, 3);  -- Córdoba y Rosario
UPDATE clientes SET id_region = 3 WHERE id_cliente = 4;        -- Mendoza
UPDATE clientes SET id_region = 4 WHERE id_cliente = 5;        -- Tucumán
GO


-- === SECCIÓN 4: VALIDACIÓN ===

SELECT * FROM regiones;                                      -- esperado: 4 filas
SELECT id_cliente, nombre, ciudad, id_region FROM clientes;  -- esperado: 5 filas, todas con región

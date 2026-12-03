-- Motor utilizado: SQL Server (SSMS)
-- Módulo 3, Checkpoint: Script SQL de Ingeniería de Datos
-- Actualizado en el Módulo 5: se agrega la tabla regiones para segmentar a los clientes
-- Base de datos: Ventas_Tech_DB
-- Autor: Darío Villar

-- Crear la base si no existe y seleccionarla
IF DB_ID('Ventas_Tech_DB') IS NULL
    CREATE DATABASE Ventas_Tech_DB;
GO

USE Ventas_Tech_DB;
GO


-- === SECCIÓN 1: DROP ===
-- Se eliminan en orden inverso a las dependencias para no violar las FK

DROP TABLE IF EXISTS ventas;
DROP TABLE IF EXISTS productos;
DROP TABLE IF EXISTS clientes;
DROP TABLE IF EXISTS regiones;
DROP TABLE IF EXISTS categorias;
GO


-- === SECCIÓN 2: CREATE ===
-- Primero las tablas de dimensión, al final la tabla de hechos

CREATE TABLE categorias (
    id_categoria     INT          PRIMARY KEY,
    nombre_categoria VARCHAR(50)  NOT NULL,
    descripcion      VARCHAR(200)
);

CREATE TABLE regiones (
    id_region     INT         PRIMARY KEY,
    nombre_region VARCHAR(50) NOT NULL
);

CREATE TABLE clientes (
    id_cliente     INT          PRIMARY KEY,
    nombre         VARCHAR(100) NOT NULL,
    email          VARCHAR(100) UNIQUE,
    ciudad         VARCHAR(50),
    fecha_registro DATE         NOT NULL,
    id_region      INT,
    CONSTRAINT fk_clientes_regiones
        FOREIGN KEY (id_region) REFERENCES regiones (id_region)
);

CREATE TABLE productos (
    id_producto     INT           PRIMARY KEY,
    nombre_producto VARCHAR(100)  NOT NULL,
    id_categoria    INT,
    precio          DECIMAL(10,2) NOT NULL,
    stock           INT           DEFAULT 0,
    activo          BIT           DEFAULT 1,
    CONSTRAINT fk_productos_categorias
        FOREIGN KEY (id_categoria) REFERENCES categorias (id_categoria)
);

CREATE TABLE ventas (
    id_venta        INT           PRIMARY KEY,
    id_cliente      INT,
    id_producto     INT,
    cantidad        INT           NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    fecha_venta     DATE          NOT NULL,
    CONSTRAINT fk_ventas_clientes
        FOREIGN KEY (id_cliente) REFERENCES clientes (id_cliente),
    CONSTRAINT fk_ventas_productos
        FOREIGN KEY (id_producto) REFERENCES productos (id_producto)
);
GO


-- === SECCIÓN 3: INSERT ===
-- Se cargan primero las tablas sin dependencias

INSERT INTO categorias (id_categoria, nombre_categoria, descripcion) VALUES
  (1, 'Computación',    'Laptops, PCs y monitores'),
  (2, 'Accesorios',     'Periféricos y complementos'),
  (3, 'Audio',          'Auriculares y parlantes'),
  (4, 'Almacenamiento', 'Discos y memorias');

INSERT INTO regiones (id_region, nombre_region) VALUES
  (1, 'AMBA'),
  (2, 'Centro'),
  (3, 'Cuyo'),
  (4, 'Noroeste');

INSERT INTO clientes (id_cliente, nombre, email, ciudad, fecha_registro) VALUES
  (1, 'María López',  'maria@mail.com',  'Buenos Aires', '2024-01-05'),
  (2, 'Carlos Ruiz',  'carlos@mail.com', 'Córdoba',      '2024-01-10'),
  (3, 'Ana Gómez',    'ana@mail.com',    'Rosario',      '2024-02-01'),
  (4, 'Pedro Sanz',   'pedro@mail.com',  'Mendoza',      '2024-02-15'),
  (5, 'Laura Torres', 'laura@mail.com',  'Tucumán',      '2024-03-01');

-- Región de cada cliente según su ciudad (agregado en el Módulo 5)
UPDATE clientes SET id_region = 1 WHERE id_cliente = 1;        -- Buenos Aires
UPDATE clientes SET id_region = 2 WHERE id_cliente IN (2, 3);  -- Córdoba y Rosario
UPDATE clientes SET id_region = 3 WHERE id_cliente = 4;        -- Mendoza
UPDATE clientes SET id_region = 4 WHERE id_cliente = 5;        -- Tucumán

INSERT INTO productos (id_producto, nombre_producto, id_categoria, precio, stock, activo) VALUES
  (1, 'Laptop Pro 15',      1, 1200.00, 15, 1),
  (2, 'Mouse Inalámbrico',  2,   28.00, 80, 1),
  (3, 'Monitor 4K 27',      1,  450.00, 12, 1),
  (4, 'Auriculares BT Pro', 3,  120.00, 35, 1),
  (5, 'SSD Externo 1TB',    4,  130.00, 18, 1),
  (6, 'Teclado Mecánico',   2,   95.00, 40, 1);

INSERT INTO ventas (id_venta, id_cliente, id_producto, cantidad, precio_unitario, fecha_venta) VALUES
  ( 1, 1, 1, 2, 1200.00, '2024-03-05'),
  ( 2, 2, 2, 5,   28.00, '2024-03-06'),
  ( 3, 3, 3, 1,  450.00, '2024-03-07'),
  ( 4, 1, 4, 2,  120.00, '2024-03-08'),
  ( 5, 4, 5, 3,  130.00, '2024-03-10'),
  ( 6, 2, 6, 4,   95.00, '2024-03-11'),
  ( 7, 5, 1, 1, 1200.00, '2024-03-12'),
  ( 8, 3, 2, 8,   28.00, '2024-03-13'),
  ( 9, 4, 4, 1,  120.00, '2024-03-14'),
  (10, 5, 3, 2,  450.00, '2024-03-15');
GO


-- === SECCIÓN 4: VALIDACIÓN ===

SELECT * FROM categorias;   -- esperado: 4 filas
SELECT * FROM regiones;     -- esperado: 4 filas
SELECT * FROM clientes;     -- esperado: 5 filas
SELECT * FROM productos;    -- esperado: 6 filas
SELECT * FROM ventas;       -- esperado: 10 filas

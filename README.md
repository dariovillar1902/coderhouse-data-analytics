# RetailPro: Análisis de Ventas

Proyecto final del curso de Data Analytics de Coderhouse. El objetivo es construir un sistema de análisis completo para RetailPro, una distribuidora de tecnología, desde la base de datos hasta el dashboard ejecutivo. La pregunta que guía el proyecto es por qué cayó el margen bruto y qué región y categoría de producto lo explican.

## Herramientas utilizadas

- SQL Server y SQL Server Management Studio (SSMS), para la base `Ventas_Tech_DB` y las consultas.
- Power BI Desktop, con Power Query (lenguaje M) para el pipeline ETL y DAX para las medidas.
- Excel, como fuente del dataset del pipeline ETL provisto por el curso.

## Estructura del repositorio

Todos los archivos del proyecto están en la carpeta `proyecto-retailpro`.

| Módulo | Archivo | Contenido |
|---|---|---|
| 3 | `ventas_tech_db.sql` | Creación y carga de la base Ventas_Tech_DB |
| 4 | `m4_consultas_negocio.sql` | Consultas de negocio con agregaciones |
| 5 | `m5_regiones.sql` | Agrega la tabla regiones y la región de cada cliente |
| 5 | `m5_consultas_joins.sql` | Consultas con JOIN y UNION ALL |
| 6 | `m6_pipeline_etl/Pipeline_ETL_Villar_Dario.pbix` | Pipeline ETL en Power BI, con el código M de cada consulta |
| 8 | `m8_modelo_dax/Villar_Dario_Checkpoint2.pbix` | Modelo con relaciones 1:N, Dim_Fechas y medidas DAX (`medidas.dax`) |

## Base de datos

La base `Ventas_Tech_DB` tiene cuatro tablas: `categorias`, `clientes`, `productos` y `ventas`, más la tabla `regiones` que se agrega en el Módulo 5. La tabla `ventas` es la tabla de hechos y se relaciona con las demás mediante claves foráneas.

## Cómo ejecutar los scripts SQL

Los scripts están escritos para SQL Server y se ejecutan en SSMS, en este orden:

1. Abrí `ventas_tech_db.sql` y ejecutalo completo (F5). Crea la base si no existe, borra y vuelve a crear las tablas y carga los datos, así que se puede correr más de una vez.
2. Ejecutá `m4_consultas_negocio.sql` para ver las consultas de negocio.
3. Ejecutá `m5_regiones.sql`, que agrega la tabla regiones. Es necesario antes del paso siguiente.
4. Ejecutá `m5_consultas_joins.sql`.

Si volvés a correr `ventas_tech_db.sql`, después corré de nuevo `m5_regiones.sql`.

## Power BI

Los archivos `.pbix` leen el Excel `Pipeline_ETL_Dataset.xlsx` desde `D:\Users\dario\Downloads`. Si lo abrís en otra computadora, actualizá la ruta en Transformar datos > Configuración de origen de datos.

## Autor

Darío Villar

# RetailPro: Análisis de Ventas

Proyecto final del curso de Data Analytics de Coderhouse. El objetivo es construir un sistema de análisis completo para RetailPro, una distribuidora de tecnología, desde la base de datos hasta el dashboard ejecutivo.

## Herramientas utilizadas

- SQL Server y SQL Server Management Studio (SSMS)
- Power BI Desktop
- Python (pandas) para la exploración inicial de los datos
- Excel

## Estructura del repositorio

```
/sql        Scripts de creación de la base y consultas
/powerbi    Archivos .pbix del pipeline ETL y del modelo
/docs       Documentación del proyecto
```

## Base de datos

La base `Ventas_Tech_DB` tiene cuatro tablas: `categorias`, `clientes`, `productos` y `ventas`. La tabla `ventas` es la tabla de hechos y se relaciona con las demás mediante claves foráneas.

## Cómo ejecutar los scripts SQL

1. Cloná el repositorio:
   ```
   git clone https://github.com/usuario/retailpro.git
   ```
2. Ejecutá el script de creación desde la línea de comandos:
   ```
   sqlcmd -S localhost -i sql/create_database.sql
   ```
3. Ejecutá las consultas de análisis:
   ```
   sqlcmd -S localhost -d Ventas_Tech_DB -i sql/consultas.sql
   ```

## Power BI

Abrí el archivo `.pbix` de la carpeta `/powerbi` con Power BI Desktop. Si cambiaste la ubicación de los datos, actualizá la ruta en Transformar datos > Configuración de origen de datos.

## Autor

Darío Villar

## Licencia

Este proyecto se distribuye bajo la licencia MIT.

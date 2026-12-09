let
    Origen = Excel.Workbook(File.Contents("D:\Users\dario\Downloads\Pipeline_ETL_Dataset.xlsx"), null, true),
    Hoja_Ventas = Origen{[Item="ventas",Kind="Sheet"]}[Data],
    Encabezados_Promovidos = Table.PromoteHeaders(Hoja_Ventas, [PromoteAllScalars=true]),

    // fecha_venta como fecha (no fecha y hora) para poder relacionarla con una tabla
    // calendario en el Módulo 8. Los importes y el descuento quedan como decimal.
    Tipos_Asignados = Table.TransformColumnTypes(Encabezados_Promovidos, {
        {"id_venta", Int64.Type}, {"fecha_venta", type date}, {"id_cliente", Int64.Type},
        {"id_producto", Int64.Type}, {"cantidad", Int64.Type}, {"precio_unitario", type number},
        {"descuento", type number}, {"total_venta", type number}, {"canal", type text}}),

    // La hoja de Excel trae filas vacías al final del rango usado. Se filtran por la clave
    // (id_venta) para que no aparezca una fila con todo nulo que rompería la unicidad de la clave.
    Filas_Vacias_Quitadas = Table.SelectRows(Tipos_Asignados, each [id_venta] <> null),

    // Combinación izquierda con Dim_Productos ya limpia: se conservan las 50 ventas aunque
    // algún producto no existiera en el catálogo, y como Dim_Productos no tiene id repetidos,
    // el Merge no duplica filas.
    Merge_Con_Productos = Table.NestedJoin(Filas_Vacias_Quitadas, {"id_producto"}, Dim_Productos, {"id_producto"}, "Dim_Productos", JoinKind.LeftOuter),

    // Solo se traen nombre_producto y categoria: el resto de los datos del producto ya está
    // en Dim_Productos y repetirlo en la tabla de hechos haría crecer el modelo sin aportar nada.
    Producto_Y_Categoria_Expandidos = Table.ExpandTableColumn(Merge_Con_Productos, "Dim_Productos", {"nombre_producto", "categoria"}, {"nombre_producto", "categoria"}),

    // Las columnas que llegan por el Merge no traen tipo (quedan como "cualquiera").
    // Se tipan como texto para que sirvan como ejes y filtros en los visuales.
    Tipos_Columnas_Combinadas = Table.TransformColumnTypes(Producto_Y_Categoria_Expandidos, {
        {"nombre_producto", type text}, {"categoria", type text}})
in
    Tipos_Columnas_Combinadas

let
    Origen = Excel.Workbook(File.Contents("D:\Users\dario\Downloads\Pipeline_ETL_Dataset.xlsx"), null, true),
    Hoja_Productos = Origen{[Item="productos",Kind="Sheet"]}[Data],
    Encabezados_Promovidos = Table.PromoteHeaders(Hoja_Productos, [PromoteAllScalars=true]),

    // precio y costo como decimal para no perder centavos al multiplicar por cantidad.
    // activo queda como entero (0 o 1) porque así lo pide el estándar del curso.
    Tipos_Asignados = Table.TransformColumnTypes(Encabezados_Promovidos, {
        {"id_producto", Int64.Type}, {"nombre_producto", type text}, {"categoria", type text},
        {"subcategoria", type text}, {"precio", type number}, {"costo", type number},
        {"stock", Int64.Type}, {"activo", Int64.Type}}),

    // La hoja de Excel trae filas vacías al final del rango usado. Se filtran por la clave
    // (id_producto) para que no aparezca una fila con todo nulo que rompería la unicidad de la clave.
    Filas_Vacias_Quitadas = Table.SelectRows(Tipos_Asignados, each [id_producto] <> null),

    // El producto 103 está repetido. Si quedara duplicado, el Merge de Fact_Ventas duplicaría
    // cada venta del Monitor 4K y la facturación quedaría inflada.
    Duplicados_Quitados_Por_Id = Table.Distinct(Filas_Vacias_Quitadas, {"id_producto"}),

    // El producto 109 no tiene precio. No se elimina porque tiene 5 ventas en Fact_Ventas,
    // y en todas el precio_unitario es 130: se toma ese valor como precio de lista.
    Precio_Nulo_Completado = Table.ReplaceValue(Duplicados_Quitados_Por_Id,
        each [precio],
        each if [precio] = null and [id_producto] = 109 then 130 else [precio],
        Replacer.ReplaceValue, {"precio"}),

    // El producto 111 no tiene categoría, pero su subcategoría es Laptops y todas las laptops
    // del catálogo pertenecen a Computación. Se le asigna esa categoría en lugar de
    // "Sin categoría" para que sus ventas no queden fuera del análisis por categoría.
    Categoria_Nula_Completada = Table.ReplaceValue(Precio_Nulo_Completado,
        each [categoria],
        each if [categoria] = null and [subcategoria] = "Laptops" then "Computación" else [categoria],
        Replacer.ReplaceValue, {"categoria"}),

    // Los reemplazos condicionales (con each) dejan las columnas sin tipo, así que se vuelve
    // a fijar precio como decimal y categoria como texto antes de cargar.
    Tipos_Reasignados = Table.TransformColumnTypes(Categoria_Nula_Completada, {
        {"precio", type number}, {"categoria", type text}}),

    // Se trae id_categoria desde Dim_Categorias para poder relacionar las dos tablas por su
    // clave numérica (1:N) en lugar de usar el nombre de la categoría como clave.
    Merge_Con_Categorias = Table.NestedJoin(Tipos_Reasignados, {"categoria"}, Dim_Categorias, {"nombre_categoria"}, "Dim_Categorias", JoinKind.LeftOuter),
    Id_Categoria_Agregado = Table.ExpandTableColumn(Merge_Con_Categorias, "Dim_Categorias", {"id_categoria"}, {"id_categoria"}),
    Tipo_Id_Categoria = Table.TransformColumnTypes(Id_Categoria_Agregado, {{"id_categoria", Int64.Type}})
in
    Tipo_Id_Categoria

let
    Origen = Excel.Workbook(File.Contents("D:\Users\dario\Downloads\Pipeline_ETL_Dataset.xlsx"), null, true),
    Hoja_Categorias = Origen{[Item="categorias",Kind="Sheet"]}[Data],
    Encabezados_Promovidos = Table.PromoteHeaders(Hoja_Categorias, [PromoteAllScalars=true]),
    Tipos_Asignados = Table.TransformColumnTypes(Encabezados_Promovidos, {
        {"id_categoria", Int64.Type}, {"nombre_categoria", type text}, {"descripcion", type text}}),

    // La hoja de Excel trae filas vacías al final del rango usado. Se filtran por la clave
    // (id_categoria) para que no aparezca una fila con todo nulo que rompería la unicidad de la clave.
    Filas_Vacias_Quitadas = Table.SelectRows(Tipos_Asignados, each [id_categoria] <> null)
in
    Filas_Vacias_Quitadas

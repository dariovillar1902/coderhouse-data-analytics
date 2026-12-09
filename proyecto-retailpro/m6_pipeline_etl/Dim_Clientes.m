let
    Origen = Excel.Workbook(File.Contents("D:\Users\dario\Downloads\Pipeline_ETL_Dataset.xlsx"), null, true),
    Hoja_Clientes = Origen{[Item="clientes",Kind="Sheet"]}[Data],
    Encabezados_Promovidos = Table.PromoteHeaders(Hoja_Clientes, [PromoteAllScalars=true]),

    // Excel guarda los ID como números decimales (1.0, 2.0). Se pasan a entero para que la
    // relación con Fact_Ventas[id_cliente] compare valores del mismo tipo.
    Tipos_Asignados = Table.TransformColumnTypes(Encabezados_Promovidos, {
        {"id_cliente", Int64.Type}, {"nombre_cliente", type text}, {"email", type text},
        {"ciudad", type text}, {"pais", type text}, {"segmento", type text},
        {"fecha_registro", type date}}),

    // La hoja de Excel trae filas vacías al final del rango usado. Se filtran por la clave
    // (id_cliente) para que no aparezca una fila con todo nulo que rompería la unicidad de la clave.
    Filas_Vacias_Quitadas = Table.SelectRows(Tipos_Asignados, each [id_cliente] <> null),

    // id_cliente es la clave primaria de la dimensión: si se repite, Power BI no puede crear
    // la relación 1:N con Fact_Ventas. El cliente 1 estaba cargado dos veces con datos idénticos,
    // así que se conserva la primera aparición.
    Duplicados_Quitados_Por_Id = Table.Distinct(Filas_Vacias_Quitadas, {"id_cliente"}),

    // El cliente 9 no tiene email pero tiene ventas registradas: eliminarlo dejaría ventas
    // sin cliente. El email no se usa para agrupar ni calcular, así que se marca como faltante.
    Email_Nulo_Reemplazado = Table.ReplaceValue(Duplicados_Quitados_Por_Id, null, "Sin email", Replacer.ReplaceValue, {"email"}),

    // El cliente 11 no tiene ciudad. Se conserva porque es un cliente registrado (le sirve a CRM)
    // y se usa "Sin dato" para que aparezca como categoría propia en los filtros por ciudad.
    Ciudad_Nula_Reemplazada = Table.ReplaceValue(Email_Nulo_Reemplazado, null, "Sin dato", Replacer.ReplaceValue, {"ciudad"})
in
    Ciudad_Nula_Reemplazada

using System.Data;
using Microsoft.Data.SqlClient;

namespace TallerMoraDesktop.Data;

public sealed class TallerRepository
{
    private readonly Db _db;
    public TallerRepository(Db db) => _db = db;

    private static SqlParameter P(string name, SqlDbType type, object? value, int size = 0)
    {
        var p = size > 0 ? new SqlParameter(name, type, size) : new SqlParameter(name, type);
        p.Value = value ?? DBNull.Value;
        return p;
    }

    public DataTable List(string module, bool includeInactive = false) => module switch
    {
        "Clientes" => _db.ExecuteProcedure("dbo.usp_ListarClientes", P("@IncluirInactivos", SqlDbType.Bit, includeInactive)),
        "Motocicletas" => _db.ExecuteProcedure("dbo.usp_ListarMotocicletas", P("@IncluirInactivas", SqlDbType.Bit, includeInactive)),
        "Repuestos" => _db.ExecuteProcedure("dbo.usp_ListarRepuestos", P("@IncluirInactivos", SqlDbType.Bit, includeInactive)),
        "Insumos" => _db.ExecuteProcedure("dbo.usp_ListarInsumos", P("@IncluirInactivos", SqlDbType.Bit, includeInactive)),
        _ => throw new ArgumentOutOfRangeException(nameof(module))
    };

    public DataTable Search(string module, string term, bool includeInactive = false)
    {
        return module switch
        {
            "Clientes" => _db.ExecuteProcedure("dbo.usp_BuscarCliente", P("@Termino", SqlDbType.VarChar, term, 100)),
            "Repuestos" => _db.ExecuteProcedure(
                "dbo.usp_BuscarRepuesto",
                P("@Termino", SqlDbType.VarChar, term, 100),
                P("@IncluirInactivos", SqlDbType.Bit, includeInactive)),
            "Motocicletas" => _db.ExecuteText(
                @"SELECT M.IdMotocicleta, M.Placa, M.Marca, M.Modelo, M.Anio, M.Color, M.IdCliente,
                         C.Nombres, C.Apellidos, M.EstadoActivo
                  FROM dbo.Motocicleta M INNER JOIN dbo.Cliente C ON C.IdCliente=M.IdCliente
                  WHERE M.Placa LIKE @q OR M.Marca LIKE @q OR M.Modelo LIKE @q
                  ORDER BY M.Placa;",
                P("@q", SqlDbType.VarChar, "%" + term + "%", 100)),
            "Insumos" => _db.ExecuteProcedure("dbo.usp_BuscarInsumo", P("@Nombre", SqlDbType.VarChar, term, 100)),
            _ => throw new ArgumentOutOfRangeException(nameof(module))
        };
    }

    public DataTable ActiveClients() =>
        _db.ExecuteText("SELECT IdCliente, CONCAT(Nombres, ' ', Apellidos) AS Cliente FROM dbo.Cliente WHERE EstadoActivo=1 ORDER BY Apellidos,Nombres;");

    public void Save(string module, int? id, Dictionary<string, string?> v)
    {
        if (module == "Clientes")
        {
            if (id is null)
                _db.ExecuteProcedure("dbo.usp_RegistrarCliente",
                    P("@Nombres", SqlDbType.VarChar, v["Nombres"], 80),
                    P("@Apellidos", SqlDbType.VarChar, v["Apellidos"], 100),
                    P("@DocumentoIdentidad", SqlDbType.VarChar, v["DocumentoIdentidad"], 15),
                    P("@Telefono", SqlDbType.VarChar, v["Telefono"], 20),
                    P("@Direccion", SqlDbType.VarChar, v["Direccion"], 180));
            else
                _db.ExecuteProcedure("dbo.usp_ActualizarCliente",
                    P("@IdCliente", SqlDbType.Int, id),
                    P("@Nombres", SqlDbType.VarChar, v["Nombres"], 80),
                    P("@Apellidos", SqlDbType.VarChar, v["Apellidos"], 100),
                    P("@DocumentoIdentidad", SqlDbType.VarChar, v["DocumentoIdentidad"], 15),
                    P("@Telefono", SqlDbType.VarChar, v["Telefono"], 20),
                    P("@Direccion", SqlDbType.VarChar, v["Direccion"], 180));
        }
        else if (module == "Motocicletas")
        {
            object? year = string.IsNullOrWhiteSpace(v["Anio"]) ? null : short.Parse(v["Anio"]!);
            if (id is null)
                _db.ExecuteProcedure("dbo.usp_RegistrarMotocicleta",
                    P("@Placa", SqlDbType.VarChar, v["Placa"], 15),
                    P("@Marca", SqlDbType.VarChar, v["Marca"], 50),
                    P("@Modelo", SqlDbType.VarChar, v["Modelo"], 60),
                    P("@Anio", SqlDbType.SmallInt, year),
                    P("@Color", SqlDbType.VarChar, v["Color"], 30),
                    P("@IdCliente", SqlDbType.Int, int.Parse(v["IdCliente"]!)));
            else
                _db.ExecuteProcedure("dbo.usp_ActualizarMotocicleta",
                    P("@IdMotocicleta", SqlDbType.Int, id),
                    P("@Placa", SqlDbType.VarChar, v["Placa"], 15),
                    P("@Marca", SqlDbType.VarChar, v["Marca"], 50),
                    P("@Modelo", SqlDbType.VarChar, v["Modelo"], 60),
                    P("@Anio", SqlDbType.SmallInt, year),
                    P("@Color", SqlDbType.VarChar, v["Color"], 30),
                    P("@IdCliente", SqlDbType.Int, int.Parse(v["IdCliente"]!)));
        }
        else if (module == "Repuestos")
        {
            if (id is null)
                _db.ExecuteProcedure("dbo.usp_RegistrarRepuesto",
                    P("@CodigoOriginal", SqlDbType.VarChar, v["CodigoOriginal"], 40),
                    P("@Nombre", SqlDbType.VarChar, v["Nombre"], 100),
                    P("@Descripcion", SqlDbType.VarChar, v["Descripcion"], 250),
                    P("@Precio", SqlDbType.Decimal, decimal.Parse(v["Precio"]!)),
                    P("@Stock", SqlDbType.Decimal, decimal.Parse(v["Stock"]!)));
            else
                _db.ExecuteProcedure("dbo.usp_ActualizarRepuesto",
                    P("@IdRepuesto", SqlDbType.Int, id),
                    P("@CodigoOriginal", SqlDbType.VarChar, v["CodigoOriginal"], 40),
                    P("@Nombre", SqlDbType.VarChar, v["Nombre"], 100),
                    P("@Descripcion", SqlDbType.VarChar, v["Descripcion"], 250),
                    P("@Precio", SqlDbType.Decimal, decimal.Parse(v["Precio"]!)));
        }
        else if (module == "Insumos")
        {
            if (id is null)
                _db.ExecuteProcedure("dbo.usp_RegistrarInsumo",
                    P("@Nombre", SqlDbType.VarChar, v["Nombre"], 100),
                    P("@Descripcion", SqlDbType.VarChar, v["Descripcion"], 250),
                    P("@UnidadMedida", SqlDbType.VarChar, v["UnidadMedida"], 30),
                    P("@Precio", SqlDbType.Decimal, decimal.Parse(v["Precio"]!)),
                    P("@Stock", SqlDbType.Decimal, decimal.Parse(v["Stock"]!)));
            else
                _db.ExecuteProcedure("dbo.usp_ActualizarInsumo",
                    P("@IdInsumo", SqlDbType.Int, id),
                    P("@Nombre", SqlDbType.VarChar, v["Nombre"], 100),
                    P("@Descripcion", SqlDbType.VarChar, v["Descripcion"], 250),
                    P("@UnidadMedida", SqlDbType.VarChar, v["UnidadMedida"], 30),
                    P("@Precio", SqlDbType.Decimal, decimal.Parse(v["Precio"]!)));
        }
    }

    public void SetActive(string module, int id, bool active)
    {
        string procedure = module switch
        {
            "Clientes" => active ? "dbo.usp_ActivarCliente" : "dbo.usp_DesactivarCliente",
            "Motocicletas" => active ? "dbo.usp_ActivarMotocicleta" : "dbo.usp_DesactivarMotocicleta",
            "Repuestos" => active ? "dbo.usp_ActivarRepuesto" : "dbo.usp_DesactivarRepuesto",
            "Insumos" => active ? "dbo.usp_ActivarInsumo" : "dbo.usp_DesactivarInsumo",
            _ => throw new ArgumentOutOfRangeException(nameof(module))
        };
        string parameter = module switch
        {
            "Clientes" => "@IdCliente",
            "Motocicletas" => "@IdMotocicleta",
            "Repuestos" => "@IdRepuesto",
            _ => "@IdInsumo"
        };
        _db.ExecuteProcedure(procedure, P(parameter, SqlDbType.Int, id));
    }
}

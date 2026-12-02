using System.Data;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;

namespace TallerMoraDesktop.Data;

public sealed class Db
{
    private readonly string _connectionString;

    public Db(IConfiguration configuration)
    {
        _connectionString = configuration.GetConnectionString("TallerMora")
            ?? throw new InvalidOperationException("No se encontró ConnectionStrings:TallerMora en appsettings.json.");
    }

    public DataTable ExecuteProcedure(string procedure, params SqlParameter[] parameters)
    {
        using var cn = new SqlConnection(_connectionString);
        using var cmd = new SqlCommand(procedure, cn) { CommandType = CommandType.StoredProcedure };
        if (parameters.Length > 0) cmd.Parameters.AddRange(parameters);
        using var adapter = new SqlDataAdapter(cmd);
        var table = new DataTable();
        adapter.Fill(table);
        return table;
    }

    public void ExecuteNonQuery(string procedure, params SqlParameter[] parameters)
    {
        using var cn = new SqlConnection(_connectionString);
        using var cmd = new SqlCommand(procedure, cn) { CommandType = CommandType.StoredProcedure };
        if (parameters.Length > 0) cmd.Parameters.AddRange(parameters);
        cn.Open();
        cmd.ExecuteNonQuery();
    }

    public DataTable ExecuteText(string sql, params SqlParameter[] parameters)
    {
        using var cn = new SqlConnection(_connectionString);
        using var cmd = new SqlCommand(sql, cn) { CommandType = CommandType.Text };
        if (parameters.Length > 0) cmd.Parameters.AddRange(parameters);
        using var adapter = new SqlDataAdapter(cmd);
        var table = new DataTable();
        adapter.Fill(table);
        return table;
    }

    public void ExecuteTextNonQuery(string sql, params SqlParameter[] parameters)
    {
        using var cn = new SqlConnection(_connectionString);
        using var cmd = new SqlCommand(sql, cn) { CommandType = CommandType.Text };
        if (parameters.Length > 0) cmd.Parameters.AddRange(parameters);
        cn.Open();
        cmd.ExecuteNonQuery();
    }
}

using System.Data;
using TallerMoraDesktop.Data;

namespace TallerMoraDesktop.Forms;

public sealed class RecordDialog : Form
{
    private readonly string _module;
    private readonly Dictionary<string, Control> _inputs = new();
    private readonly DataTable? _clients;
    public Dictionary<string, string?> Values { get; } = new();

    public RecordDialog(string module, DataRow? row, DataTable? clients)
    {
        _module = module;
        _clients = clients;
        Text = row is null ? $"Nuevo registro - {module}" : $"Editar registro - {module}";
        Width = 540; Height = module == "Motocicletas" ? 520 : 570;
        StartPosition = FormStartPosition.CenterParent;
        FormBorderStyle = FormBorderStyle.FixedDialog;
        MaximizeBox = false; MinimizeBox = false;
        BackColor = Color.White;

        var fields = GetFields(module);
        var panel = new TableLayoutPanel { Dock = DockStyle.Fill, Padding = new Padding(24), ColumnCount = 2, RowCount = fields.Length + 1, AutoScroll = true };
        panel.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 35));
        panel.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 65));

        int r = 0;
        foreach (var field in fields)
        {
            panel.RowStyles.Add(new RowStyle(SizeType.Absolute, 48));
            var label = new Label { Text = field.Label, Dock = DockStyle.Fill, TextAlign = ContentAlignment.MiddleLeft, Font = new Font("Segoe UI", 9.5f, FontStyle.Bold), ForeColor = Color.FromArgb(55, 65, 60) };
            Control input;
            if (field.Key == "IdCliente")
            {
                var combo = new ComboBox { Dock = DockStyle.Fill, DropDownStyle = ComboBoxStyle.DropDownList, Font = new Font("Segoe UI", 10) };
                combo.DataSource = clients;
                combo.DisplayMember = "Cliente";
                combo.ValueMember = "IdCliente";
                if (row is not null && row.Table.Columns.Contains("IdCliente")) combo.SelectedValue = row["IdCliente"];
                input = combo;
            }
            else
            {
                var box = new TextBox { Dock = DockStyle.Fill, Font = new Font("Segoe UI", 10), BorderStyle = BorderStyle.FixedSingle };
                if (row is not null && row.Table.Columns.Contains(field.Key) && row[field.Key] != DBNull.Value)
                    box.Text = Convert.ToString(row[field.Key]);
                input = box;
            }
            _inputs[field.Key] = input;
            panel.Controls.Add(label, 0, r);
            panel.Controls.Add(input, 1, r++);
        }

        var buttons = new FlowLayoutPanel { Dock = DockStyle.Fill, FlowDirection = FlowDirection.RightToLeft, Padding = new Padding(0, 12, 0, 0) };
        var save = new Button { Text = "Guardar", Width = 110, Height = 38, BackColor = Color.FromArgb(36, 75, 58), ForeColor = Color.White, FlatStyle = FlatStyle.Flat };
        save.FlatAppearance.BorderSize = 0;
        var cancel = new Button { Text = "Cancelar", Width = 110, Height = 38, DialogResult = DialogResult.Cancel };
        save.Click += (_, _) => SaveValues();
        buttons.Controls.Add(save); buttons.Controls.Add(cancel);
        panel.Controls.Add(buttons, 0, r); panel.SetColumnSpan(buttons, 2);
        Controls.Add(panel);
        AcceptButton = save; CancelButton = cancel;
    }

    private static (string Key, string Label)[] GetFields(string module) => module switch
    {
        "Clientes" => new[] { ("Nombres","Nombres"), ("Apellidos","Apellidos"), ("DocumentoIdentidad","Documento de identidad"), ("Telefono","Teléfono"), ("Direccion","Dirección") },
        "Motocicletas" => new[] { ("Placa","Placa"), ("Marca","Marca"), ("Modelo","Modelo"), ("Anio","Año (opcional)"), ("Color","Color"), ("IdCliente","Cliente propietario") },
        "Repuestos" => new[] { ("CodigoOriginal","Código original"), ("Nombre","Nombre"), ("Descripcion","Descripción"), ("Precio","Precio"), ("Stock","Stock inicial") },
        _ => new[] { ("Nombre","Nombre"), ("Descripcion","Descripción"), ("UnidadMedida","Unidad de medida"), ("Precio","Precio"), ("Stock","Stock inicial") }
    };

    private static string NormalizeText(string key, string value)
    {
        string trimmed = value.Trim();
        // Los campos descriptivos se guardan en mayúsculas; los valores numéricos se conservan.
        if (key is "Anio" or "Precio" or "Stock") return trimmed;
        return trimmed.ToUpperInvariant();
    }

    private void SaveValues()
    {
        try
        {
            foreach (var pair in _inputs)
            {
                string? value = pair.Value switch
                {
                    ComboBox combo => Convert.ToString(combo.SelectedValue),
                    TextBox box => NormalizeText(pair.Key, box.Text),
                    _ => null
                };
                if (pair.Key is "Nombres" or "Apellidos" or "DocumentoIdentidad" or "Placa" or "Marca" or "Modelo" or "CodigoOriginal" or "Nombre" or "UnidadMedida" or "Precio")
                {
                    if (string.IsNullOrWhiteSpace(value)) throw new InvalidOperationException($"El campo {pair.Key} es obligatorio.");
                }
                Values[pair.Key] = string.IsNullOrWhiteSpace(value) ? null : value;
            }

            foreach (var key in new[] { "Precio", "Stock" })
                if (Values.TryGetValue(key, out var number) && number is not null &&
                    (!decimal.TryParse(number, out var n) || n < 0))
                    throw new InvalidOperationException($"{key} debe ser un número válido mayor o igual a cero.");

            if (Values.TryGetValue("Anio", out var year) && year is not null &&
                (!short.TryParse(year, out var y) || y < 1950 || y > 2100))
                throw new InvalidOperationException("El año debe estar entre 1950 y 2100.");

            DialogResult = DialogResult.OK;
            Close();
        }
        catch (Exception ex) { MessageBox.Show(ex.Message, "Validación", MessageBoxButtons.OK, MessageBoxIcon.Warning); }
    }
}

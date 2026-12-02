using System.Data;
using Microsoft.Extensions.Configuration;
using TallerMoraDesktop.Data;

namespace TallerMoraDesktop.Forms;

public sealed class MainForm : Form
{
    private readonly TallerRepository _repository;
    private readonly Panel _sidebar = new();
    private readonly Panel _content = new();
    private readonly Label _title = new();
    private readonly Label _subtitle = new();
    private DataGridView _grid = new();
    private TextBox _search = new();
    private CheckBox _includeInactive = new();
    private readonly Label _status = new();
    private string _module = "Inicio";

    private static readonly Color Green = Color.FromArgb(36, 75, 58);
    private static readonly Color Green2 = Color.FromArgb(48, 96, 74);
    private static readonly Color Ink = Color.FromArgb(35, 45, 40);
    private static readonly Color Muted = Color.FromArgb(115, 126, 119);
    private static readonly Color Canvas = Color.FromArgb(246, 248, 246);

    public MainForm(IConfiguration configuration)
    {
        _repository = new TallerRepository(new Db(configuration));
        Text = "TallerMora | Gestión del taller";
        Width = 1320; Height = 820; MinimumSize = new Size(1100, 700);
        StartPosition = FormStartPosition.CenterScreen;
        BackColor = Canvas;
        BuildShell();
        ShowDashboard();
    }

    private void BuildShell()
    {
        _sidebar.Dock = DockStyle.Left; _sidebar.Width = 238; _sidebar.BackColor = Green;
        _content.Dock = DockStyle.Fill; _content.BackColor = Canvas;
        Controls.Add(_content); Controls.Add(_sidebar);

        var brand = new Panel { Dock = DockStyle.Top, Height = 112, Padding = new Padding(20, 18, 16, 10) };
        var icon = new Label { Text = "🏍", Font = new Font("Segoe UI Emoji", 20), ForeColor = Color.White, AutoSize = true, Location = new Point(18, 15) };
        var name = new Label { Text = "TALLERMORA", Font = new Font("Segoe UI", 10, FontStyle.Bold), ForeColor = Color.White, AutoSize = true, Location = new Point(70, 20) };
        var desc = new Label { Text = "GESTIÓN DE TALLER", Font = new Font("Segoe UI", 8, FontStyle.Bold), ForeColor = Color.FromArgb(190, 215, 199), AutoSize = true, Location = new Point(72, 49) };
        brand.Controls.AddRange(new Control[] { icon, name, desc });
        _sidebar.Controls.Add(brand);

        var nav = new FlowLayoutPanel { Dock = DockStyle.Top, Height = 330, FlowDirection = FlowDirection.TopDown, WrapContents = false, Padding = new Padding(12, 10, 12, 0) };
        _sidebar.Controls.Add(nav);
        AddNav(nav, "⌂", "Inicio");
        AddNav(nav, "♙", "Clientes");
        AddNav(nav, "🏍", "Motocicletas");
        AddNav(nav, "⚙", "Repuestos");
        AddNav(nav, "▦", "Insumos");

        var bottom = new Panel { Dock = DockStyle.Bottom, Height = 70, Padding = new Padding(16) };
        var exit = new Button { Text = "  Cerrar aplicación", Dock = DockStyle.Fill, FlatStyle = FlatStyle.Flat, ForeColor = Color.White, Font = new Font("Segoe UI", 9.5f), TextAlign = ContentAlignment.MiddleLeft };
        exit.FlatAppearance.BorderSize = 0;
        exit.Click += (_, _) => Close();
        bottom.Controls.Add(exit); _sidebar.Controls.Add(bottom);
    }

    private void AddNav(Control parent, string glyph, string text)
    {
        var b = new Button { Text = $"{glyph}     {text}", Width = 210, Height = 48, FlatStyle = FlatStyle.Flat, ForeColor = Color.FromArgb(230, 239, 233), BackColor = Green, TextAlign = ContentAlignment.MiddleLeft, Font = new Font("Segoe UI", 10, FontStyle.Regular), Padding = new Padding(12, 0, 0, 0), Margin = new Padding(0, 4, 0, 4), Cursor = Cursors.Hand };
        b.FlatAppearance.BorderSize = 0;
        b.Click += (_, _) => Navigate(text);
        parent.Controls.Add(b);
    }

    private void Navigate(string module)
    {
        _module = module;
        if (module == "Inicio") { ShowDashboard(); return; }
        ShowModule();
    }

    private void ShowDashboard()
    {
        _content.Controls.Clear();
        var panel = new Panel { Dock = DockStyle.Fill, Padding = new Padding(38) };
        _content.Controls.Add(panel);
        var hello = new Label { Text = "Panel de control", Font = new Font("Segoe UI", 25, FontStyle.Bold), ForeColor = Ink, AutoSize = true, Location = new Point(38, 32) };
        var sub = new Label { Text = "Administración de clientes, motocicletas y existencias del taller.", Font = new Font("Segoe UI", 10.5f), ForeColor = Muted, AutoSize = true, Location = new Point(40, 78) };
        panel.Controls.Add(hello); panel.Controls.Add(sub);

        var cards = new[] {
            ("CLIENTES","♙","Administración de propietarios"),
            ("MOTOCICLETAS","🏍","Registro y asociación con clientes"),
            ("REPUESTOS","⚙","Códigos originales y existencias"),
            ("INSUMOS","▦","Materiales y unidades de medida")
        };
        int x = 40, y = 145;
        foreach (var card in cards)
        {
            var c = new Panel { Location = new Point(x, y), Size = new Size(440, 150), BackColor = Color.White, Padding = new Padding(22) };
            c.Paint += (_, e) => { using var pen = new Pen(Color.FromArgb(229, 235, 230)); e.Graphics.DrawRectangle(pen, 0, 0, c.Width - 1, c.Height - 1); };
            var glyph = new Label { Text = card.Item2, Font = new Font("Segoe UI Emoji", 24), ForeColor = Green, AutoSize = true, Location = new Point(22, 18) };
            var title = new Label { Text = card.Item1, Font = new Font("Segoe UI", 11, FontStyle.Bold), ForeColor = Ink, AutoSize = true, Location = new Point(85, 24) };
            var detail = new Label { Text = card.Item3, Font = new Font("Segoe UI", 9.5f), ForeColor = Muted, AutoSize = true, Location = new Point(85, 55) };
            var go = new Button { Text = "Abrir módulo  →", Location = new Point(85, 91), Width = 140, Height = 32, FlatStyle = FlatStyle.Flat, ForeColor = Green, BackColor = Color.FromArgb(239, 245, 240) };
            go.FlatAppearance.BorderSize = 0;
            string target = card.Item1 switch { "CLIENTES" => "Clientes", "MOTOCICLETAS" => "Motocicletas", "REPUESTOS" => "Repuestos", _ => "Insumos" };
            go.Click += (_, _) => Navigate(target);
            c.Controls.AddRange(new Control[] { glyph, title, detail, go });
            panel.Controls.Add(c);
            x += 470;
            if (x > 900) { x = 40; y += 180; }
        }
        var note = new Label { Text = "TallerMora  •  Sistema de gestión del taller de motocicletas", Font = new Font("Segoe UI", 9), ForeColor = Muted, AutoSize = true, Location = new Point(40, 545) };
        panel.Controls.Add(note);
    }

    private void ShowModule()
    {
        _content.Controls.Clear();
        var root = new Panel { Dock = DockStyle.Fill, Padding = new Padding(32) };
        _content.Controls.Add(root);

        _title.Text = _module; _title.Font = new Font("Segoe UI", 24, FontStyle.Bold); _title.ForeColor = Ink; _title.AutoSize = true; _title.Location = new Point(32, 24);
        _subtitle.Text = ModuleSubtitle(); _subtitle.Font = new Font("Segoe UI", 10); _subtitle.ForeColor = Muted; _subtitle.AutoSize = true; _subtitle.Location = new Point(34, 68);
        root.Controls.Add(_title); root.Controls.Add(_subtitle);

        var toolbar = new Panel { Location = new Point(32, 112), Size = new Size(1000, 52), Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right };
        _search = new TextBox { Location = new Point(0, 8), Width = 300, Height = 30, Font = new Font("Segoe UI", 10), PlaceholderText = SearchPlaceholder() };
        var searchBtn = MakeButton("Buscar", Green, Color.White, 92);
        searchBtn.Location = new Point(310, 5); searchBtn.Click += (_, _) => Search();
        var refresh = MakeButton("Mostrar todos", Color.FromArgb(232, 239, 234), Green, 110);
        refresh.Location = new Point(410, 5); refresh.Click += (_, _) => { _search.Clear(); LoadRows(); };
        var add = MakeButton("+ Nuevo", Green, Color.White, 100);
        add.Location = new Point(520, 5); add.Click += (_, _) => OpenEditor(null);
        var edit = MakeButton("Editar", Color.FromArgb(232, 239, 234), Green, 90);
        edit.Location = new Point(630, 5); edit.Click += (_, _) => EditSelected();
        var toggle = MakeButton("Desactivar / Activar", Color.FromArgb(232, 239, 234), Green, 160);
        toggle.Location = new Point(730, 5); toggle.Click += (_, _) => ToggleSelected();
        _includeInactive = new CheckBox { Text = "Incluir inactivos", AutoSize = true, Location = new Point(900, 13), Font = new Font("Segoe UI", 9), ForeColor = Ink };
        _includeInactive.CheckedChanged += (_, _) => LoadRows();
        toolbar.Controls.AddRange(new Control[] { _search, searchBtn, refresh, add, edit, toggle, _includeInactive });
        root.Controls.Add(toolbar);

        _grid = new DataGridView { Location = new Point(32, 180), Size = new Size(1000, 470), Anchor = AnchorStyles.Top | AnchorStyles.Bottom | AnchorStyles.Left | AnchorStyles.Right, ReadOnly = true, AllowUserToAddRows = false, AllowUserToDeleteRows = false, MultiSelect = false, SelectionMode = DataGridViewSelectionMode.FullRowSelect, AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill, BackgroundColor = Color.White, BorderStyle = BorderStyle.None, RowHeadersVisible = false, Font = new Font("Segoe UI", 9.5f), EnableHeadersVisualStyles = false };
        _grid.ColumnHeadersDefaultCellStyle.BackColor = Green; _grid.ColumnHeadersDefaultCellStyle.ForeColor = Color.White; _grid.ColumnHeadersDefaultCellStyle.Font = new Font("Segoe UI", 9, FontStyle.Bold); _grid.ColumnHeadersHeight = 42;
        _grid.DefaultCellStyle.SelectionBackColor = Color.FromArgb(220, 235, 225); _grid.DefaultCellStyle.SelectionForeColor = Ink; _grid.RowTemplate.Height = 36;
        root.Controls.Add(_grid);

        _status.Text = ""; _status.Location = new Point(34, 660); _status.AutoSize = true; _status.ForeColor = Muted; _status.Font = new Font("Segoe UI", 9);
        root.Controls.Add(_status);
        LoadRows();
    }

    private string ModuleSubtitle() => _module switch
    {
        "Clientes" => "Registra y administra la información de los clientes.",
        "Motocicletas" => "Administra motocicletas y sus propietarios.",
        "Repuestos" => "Controla el catálogo de repuestos y conserva sus códigos originales.",
        _ => "Administra insumos, unidades de medida y existencias."
    };

    private string SearchPlaceholder() => _module switch
    {
        "Clientes" => "DNI, nombres o apellidos...",
        "Motocicletas" => "Placa, marca o modelo...",
        "Repuestos" => "Código original...",
        _ => "Nombre del insumo..."
    };

    private void LoadRows()
    {
        try
        {
            _grid.DataSource = _repository.List(_module, _includeInactive.Checked);
            ConfigureGrid();
            _status.Text = $"{_grid.Rows.Count} registro(s) encontrado(s).";
        }
        catch (Exception ex) { ShowError(ex); }
    }

    private void Search()
    {
        try
        {
            if (string.IsNullOrWhiteSpace(_search.Text)) { LoadRows(); return; }
            _grid.DataSource = _repository.Search(_module, _search.Text.Trim());
            ConfigureGrid();
            _status.Text = $"{_grid.Rows.Count} resultado(s) de búsqueda.";
        }
        catch (Exception ex) { ShowError(ex); }
    }

    private void ConfigureGrid()
    {
        if (_grid.Columns.Contains("IdCliente")) _grid.Columns["IdCliente"]!.Visible = false;
        if (_grid.Columns.Contains("IdMotocicleta")) _grid.Columns["IdMotocicleta"]!.Visible = false;
        if (_grid.Columns.Contains("IdRepuesto")) _grid.Columns["IdRepuesto"]!.Visible = false;
        if (_grid.Columns.Contains("IdInsumo")) _grid.Columns["IdInsumo"]!.Visible = false;
        if (_grid.Columns.Contains("EstadoActivo")) _grid.Columns["EstadoActivo"]!.HeaderText = "Activo";
        if (_grid.Columns.Contains("IdCliente1")) _grid.Columns["IdCliente1"]!.Visible = false;
    }

    private void OpenEditor(DataRow? row)
    {
        try
        {
            DataTable? clients = _module == "Motocicletas" ? _repository.ActiveClients() : null;
            using var dialog = new RecordDialog(_module, row, clients);
            if (dialog.ShowDialog(this) == DialogResult.OK)
            {
                int? id = null;
                if (row is not null)
                {
                    string key = _module switch { "Clientes" => "IdCliente", "Motocicletas" => "IdMotocicleta", "Repuestos" => "IdRepuesto", _ => "IdInsumo" };
                    id = Convert.ToInt32(row[key]);
                }
                _repository.Save(_module, id, dialog.Values);
                LoadRows();
                MessageBox.Show("La información se guardó correctamente.", "TallerMora", MessageBoxButtons.OK, MessageBoxIcon.Information);
            }
        }
        catch (Exception ex) { ShowError(ex); }
    }

    private void EditSelected()
    {
        if (_grid.CurrentRow?.DataBoundItem is not DataRowView view) { MessageBox.Show("Selecciona un registro.", "TallerMora"); return; }
        OpenEditor(view.Row);
    }

    private void ToggleSelected()
    {
        if (_grid.CurrentRow?.DataBoundItem is not DataRowView view) { MessageBox.Show("Selecciona un registro.", "TallerMora"); return; }
        string idColumn = _module switch { "Clientes" => "IdCliente", "Motocicletas" => "IdMotocicleta", "Repuestos" => "IdRepuesto", _ => "IdInsumo" };
        int id = Convert.ToInt32(view.Row[idColumn]);
        bool active = Convert.ToBoolean(view.Row["EstadoActivo"]);
        string action = active ? "desactivar" : "activar";
        if (MessageBox.Show($"¿Deseas {action} este registro?", "Confirmar acción", MessageBoxButtons.YesNo, MessageBoxIcon.Question) != DialogResult.Yes) return;
        try { _repository.SetActive(_module, id, !active); LoadRows(); }
        catch (Exception ex) { ShowError(ex); }
    }

    private Button MakeButton(string text, Color back, Color fore, int width)
    {
        var b = new Button { Text = text, Width = width, Height = 36, BackColor = back, ForeColor = fore, FlatStyle = FlatStyle.Flat, Font = new Font("Segoe UI", 9, FontStyle.Bold), Cursor = Cursors.Hand };
        b.FlatAppearance.BorderSize = 0;
        return b;
    }

    private void ShowError(Exception ex) =>
        MessageBox.Show(ex.Message, "Error en TallerMora", MessageBoxButtons.OK, MessageBoxIcon.Error);
}

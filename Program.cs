using Microsoft.Extensions.Configuration;
using TallerMoraDesktop.Forms;

namespace TallerMoraDesktop;

internal static class Program
{
    [STAThread]
    static void Main()
    {
        ApplicationConfiguration.Initialize();

        var configuration = new ConfigurationBuilder()
            .SetBasePath(AppContext.BaseDirectory)
            .AddJsonFile("appsettings.json", optional: false, reloadOnChange: true)
            .Build();

        Application.Run(new MainForm(configuration));
    }
}

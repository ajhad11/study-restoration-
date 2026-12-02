using System.Windows;
using BuildTrack.Admin.Services;
using BuildTrack.Admin.ViewModels;
using Microsoft.Extensions.DependencyInjection;

namespace BuildTrack.Admin;

/// <summary>
/// Interaction logic for App.xaml
/// </summary>
public partial class App : Application
{
    public static IServiceProvider? Services { get; private set; }

    protected override async void OnStartup(StartupEventArgs e)
    {
        base.OnStartup(e);

        var serviceCollection = new ServiceCollection();
        serviceCollection.AddSingleton<ISupabaseService, SupabaseService>();
        serviceCollection.AddSingleton<IAuthService, AuthService>();
        serviceCollection.AddSingleton<MainViewModel>();
        serviceCollection.AddSingleton<MainWindow>();

        Services = serviceCollection.BuildServiceProvider();

        // Initialize Supabase configuration / client
        var supabase = Services.GetRequiredService<ISupabaseService>();
        await supabase.InitializeAsync();

        var mainWindow = Services.GetRequiredService<MainWindow>();
        mainWindow.Show();
    }
}

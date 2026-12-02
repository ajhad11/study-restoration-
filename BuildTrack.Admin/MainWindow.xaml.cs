using System.Windows;
using BuildTrack.Admin.ViewModels;
using BuildTrack.Admin.Services;
using Microsoft.Extensions.DependencyInjection;

namespace BuildTrack.Admin;

/// <summary>
/// Interaction logic for MainWindow.xaml
/// </summary>
public partial class MainWindow : Window
{
    public MainWindow(MainViewModel viewModel)
    {
        InitializeComponent();
        DataContext = viewModel;
        Loaded += async (s, e) =>
        {
            if (viewModel.IsAuthenticated)
            {
                await viewModel.LoadAsync();
            }
        };
    }

    public MainWindow() : this(App.Services?.GetService<MainViewModel>() ?? CreateFallbackViewModel())
    {
    }

    private static MainViewModel CreateFallbackViewModel()
    {
        var supabase = new SupabaseService();
        var auth = new AuthService(supabase);
        return new MainViewModel(supabase, auth);
    }
}

using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using BuildTrack.Admin.Core.Config;
using BuildTrack.Admin.Models;
using BuildTrack.Admin.Services;

namespace BuildTrack.Admin.ViewModels;

public partial class CompanySettingsViewModel : BaseViewModel
{
    private readonly ISupabaseService _supabase;

    [ObservableProperty]
    private CompanySettings _settings = new();

    [ObservableProperty]
    private string _supabaseUrl = SupabaseConfig.Url;

    [ObservableProperty]
    private string _supabaseAnonKey = SupabaseConfig.AnonKey;

    [ObservableProperty]
    private string _supabaseStorageBucket = SupabaseConfig.StorageBucket;

    [ObservableProperty]
    private bool _isConnectedToCloud;

    public CompanySettingsViewModel(ISupabaseService supabase)
    {
        _supabase = supabase;
    }

    [RelayCommand]
    public override async Task LoadAsync()
    {
        IsLoading = true;
        try
        {
            Settings = await _supabase.GetCompanySettingsAsync();
            SupabaseUrl = SupabaseConfig.Url;
            SupabaseAnonKey = SupabaseConfig.AnonKey;
            SupabaseStorageBucket = SupabaseConfig.StorageBucket;
            IsConnectedToCloud = _supabase.IsConnected;
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Failed to load settings: {ex.Message}";
        }
        finally
        {
            IsLoading = false;
        }
    }

    [RelayCommand]
    public async Task SaveCompanySettingsAsync()
    {
        IsLoading = true;
        try
        {
            await _supabase.SaveCompanySettingsAsync(Settings);
            SupabaseConfig.Save(SupabaseUrl.Trim(), SupabaseAnonKey.Trim());
            SuccessMessage = "Company settings and Supabase configuration updated successfully.";
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Failed to save settings: {ex.Message}";
        }
        finally
        {
            IsLoading = false;
        }
    }
}

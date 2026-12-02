using System.Collections.ObjectModel;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using BuildTrack.Admin.Models;
using BuildTrack.Admin.Services;

namespace BuildTrack.Admin.ViewModels;

public partial class AuditLogsViewModel : BaseViewModel
{
    private readonly ISupabaseService _supabase;
    private List<AuditLog> _allLogs = new();

    [ObservableProperty]
    private ObservableCollection<AuditLog> _logs = new();

    [ObservableProperty]
    private string _searchQuery = string.Empty;

    public AuditLogsViewModel(ISupabaseService supabase)
    {
        _supabase = supabase;
    }

    [RelayCommand]
    public override async Task LoadAsync()
    {
        IsLoading = true;
        try
        {
            _allLogs = await _supabase.GetAuditLogsAsync();
            ApplyFilter();
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Failed to load audit logs: {ex.Message}";
        }
        finally
        {
            IsLoading = false;
        }
    }

    partial void OnSearchQueryChanged(string value) => ApplyFilter();

    private void ApplyFilter()
    {
        var q = SearchQuery.Trim().ToLowerInvariant();
        var filtered = string.IsNullOrWhiteSpace(q)
            ? _allLogs
            : _allLogs.Where(l => l.Action.ToLowerInvariant().Contains(q) ||
                                 l.TableName.ToLowerInvariant().Contains(q) ||
                                 (l.Details?.ToLowerInvariant().Contains(q) ?? false) ||
                                 l.ActorEmail.ToLowerInvariant().Contains(q)).ToList();

        Logs = new ObservableCollection<AuditLog>(filtered);
    }
}

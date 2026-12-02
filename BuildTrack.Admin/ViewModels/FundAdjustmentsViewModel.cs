using System.Collections.ObjectModel;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using BuildTrack.Admin.Models;
using BuildTrack.Admin.Services;

namespace BuildTrack.Admin.ViewModels;

public partial class FundAdjustmentsViewModel : BaseViewModel
{
    private readonly ISupabaseService _supabase;
    private List<FundAdjustment> _allAdjustments = new();

    [ObservableProperty]
    private ObservableCollection<FundAdjustment> _adjustments = new();

    [ObservableProperty]
    private ObservableCollection<Profile> _supervisors = new();

    [ObservableProperty]
    private string _searchQuery = string.Empty;

    // Form fields
    [ObservableProperty]
    private bool _isFormVisible;

    [ObservableProperty]
    private string _formSupervisorId = string.Empty;

    [ObservableProperty]
    private string _formType = "Increase"; // Increase, Decrease

    [ObservableProperty]
    private decimal _formAmount = 500.00m;

    [ObservableProperty]
    private string _formDate = DateTime.UtcNow.ToString("yyyy-MM-dd");

    [ObservableProperty]
    private string _formReason = string.Empty;

    public FundAdjustmentsViewModel(ISupabaseService supabase)
    {
        _supabase = supabase;
    }

    [RelayCommand]
    public override async Task LoadAsync()
    {
        IsLoading = true;
        try
        {
            var sups = await _supabase.GetSupervisorsAsync();
            Supervisors = new ObservableCollection<Profile>(sups);

            _allAdjustments = await _supabase.GetFundAdjustmentsAsync();
            ApplyFilter();
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Failed to load fund adjustments: {ex.Message}";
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
            ? _allAdjustments
            : _allAdjustments.Where(a => a.SupervisorName.ToLowerInvariant().Contains(q) ||
                                         a.Reason.ToLowerInvariant().Contains(q)).ToList();

        Adjustments = new ObservableCollection<FundAdjustment>(filtered);
    }

    [RelayCommand]
    public void OpenAddForm()
    {
        FormSupervisorId = Supervisors.FirstOrDefault()?.Id ?? string.Empty;
        FormType = "Increase";
        FormAmount = 500.00m;
        FormDate = DateTime.UtcNow.ToString("yyyy-MM-dd");
        FormReason = string.Empty;
        IsFormVisible = true;
    }

    [RelayCommand]
    public void CloseForm()
    {
        IsFormVisible = false;
    }

    [RelayCommand]
    public async Task SaveAdjustmentAsync()
    {
        if (string.IsNullOrWhiteSpace(FormSupervisorId) || FormAmount <= 0 || string.IsNullOrWhiteSpace(FormReason))
        {
            ErrorMessage = "Supervisor, positive amount, and a mandatory reason are required.";
            return;
        }

        IsLoading = true;
        try
        {
            var sup = Supervisors.FirstOrDefault(s => s.Id == FormSupervisorId);

            var adj = new FundAdjustment
            {
                Id = Guid.NewGuid().ToString(),
                SupervisorId = FormSupervisorId,
                SupervisorName = sup?.FullName ?? string.Empty,
                AdjustmentType = FormType,
                Amount = FormAmount,
                AdjustmentDate = FormDate,
                Reason = FormReason.Trim()
            };

            await _supabase.AddFundAdjustmentAsync(adj);
            SuccessMessage = $"Fund adjustment ({adj.AdjustmentType} {adj.Amount:C}) saved for {adj.SupervisorName}.";
            IsFormVisible = false;
            await LoadAsync();
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Adjustment saving failed: {ex.Message}";
        }
        finally
        {
            IsLoading = false;
        }
    }
}

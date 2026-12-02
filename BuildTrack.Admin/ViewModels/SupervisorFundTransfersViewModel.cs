using System.Collections.ObjectModel;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using BuildTrack.Admin.Models;
using BuildTrack.Admin.Services;

namespace BuildTrack.Admin.ViewModels;

public partial class SupervisorFundTransfersViewModel : BaseViewModel
{
    private readonly ISupabaseService _supabase;
    private List<SupervisorFundTransfer> _allTransfers = new();

    [ObservableProperty]
    private ObservableCollection<SupervisorFundTransfer> _transfers = new();

    [ObservableProperty]
    private ObservableCollection<Profile> _supervisors = new();

    [ObservableProperty]
    private ObservableCollection<CompanyAccount> _accounts = new();

    [ObservableProperty]
    private ObservableCollection<SupervisorFundSummary> _fundSummaries = new();

    [ObservableProperty]
    private SupervisorFundSummary? _selectedSummary;

    [ObservableProperty]
    private decimal _totalTransfersIssued;

    [ObservableProperty]
    private string _searchQuery = string.Empty;

    // Form fields
    [ObservableProperty]
    private bool _isFormVisible;

    [ObservableProperty]
    private string _formTransferNumber = string.Empty;

    [ObservableProperty]
    private string _formSupervisorId = string.Empty;

    [ObservableProperty]
    private string _formAccountId = string.Empty;

    [ObservableProperty]
    private decimal _formAmount = 50000.00m;

    [ObservableProperty]
    private string _formDate = DateTime.UtcNow.ToString("yyyy-MM-dd");

    [ObservableProperty]
    private string _formMethod = "upi";

    [ObservableProperty]
    private string _formReference = string.Empty;

    [ObservableProperty]
    private string _formNotes = string.Empty;

    public SupervisorFundTransfersViewModel(ISupabaseService supabase)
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

            var accs = await _supabase.GetCompanyAccountsAsync();
            Accounts = new ObservableCollection<CompanyAccount>(accs);

            var sums = await _supabase.GetSupervisorFundSummariesAsync();
            FundSummaries = new ObservableCollection<SupervisorFundSummary>(sums);

            _allTransfers = await _supabase.GetSupervisorFundTransfersAsync();
            ApplyFilter();
            TotalTransfersIssued = _allTransfers.Sum(t => t.Amount);

            if (FundSummaries.Count > 0 && SelectedSummary == null)
            {
                SelectedSummary = FundSummaries[0];
            }
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Failed to load fund transfers: {ex.Message}";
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
            ? _allTransfers
            : _allTransfers.Where(t => t.SupervisorName.ToLowerInvariant().Contains(q) ||
                                       t.TransferNumber.ToLowerInvariant().Contains(q) ||
                                       (t.ReferenceNumber?.ToLowerInvariant().Contains(q) ?? false)).ToList();

        Transfers = new ObservableCollection<SupervisorFundTransfer>(filtered);
    }

    [RelayCommand]
    public void OpenAddForm()
    {
        FormTransferNumber = $"TRF-{DateTime.UtcNow:yyyyMMdd}-{_allTransfers.Count + 1:D3}";
        FormSupervisorId = Supervisors.FirstOrDefault()?.Id ?? string.Empty;
        FormAccountId = Accounts.FirstOrDefault()?.Id ?? string.Empty;
        FormAmount = 50000.00m;
        FormDate = DateTime.UtcNow.ToString("yyyy-MM-dd");
        FormMethod = "upi";
        FormReference = $"UPI-REF-{DateTime.UtcNow.Ticks.ToString()[^6..]}";
        FormNotes = "Site operational advance for materials & labor";
        IsFormVisible = true;
    }

    [RelayCommand]
    public void CloseForm()
    {
        IsFormVisible = false;
    }

    [RelayCommand]
    public async Task SaveTransferAsync()
    {
        if (string.IsNullOrWhiteSpace(FormSupervisorId) || FormAmount <= 0)
        {
            ErrorMessage = "Select a supervisor and enter a valid positive transfer amount.";
            return;
        }

        IsLoading = true;
        try
        {
            var sup = Supervisors.FirstOrDefault(s => s.Id == FormSupervisorId);
            var acc = Accounts.FirstOrDefault(a => a.Id == FormAccountId);

            var transfer = new SupervisorFundTransfer
            {
                Id = Guid.NewGuid().ToString(),
                TransferNumber = FormTransferNumber,
                SupervisorId = FormSupervisorId,
                SupervisorName = sup?.FullName ?? string.Empty,
                AccountId = FormAccountId,
                SourceAccountName = acc?.AccountName,
                TransferDate = FormDate,
                Amount = FormAmount,
                PaymentMethod = FormMethod,
                ReferenceNumber = string.IsNullOrWhiteSpace(FormReference) ? null : FormReference.Trim(),
                Notes = string.IsNullOrWhiteSpace(FormNotes) ? null : FormNotes.Trim()
            };

            await _supabase.AddSupervisorFundTransferAsync(transfer);
            SuccessMessage = $"Transferred {transfer.Amount:C} to {transfer.SupervisorName} successfully.";
            IsFormVisible = false;
            await LoadAsync();
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Transfer failed: {ex.Message}";
        }
        finally
        {
            IsLoading = false;
        }
    }
}

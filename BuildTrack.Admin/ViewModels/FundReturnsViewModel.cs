using System.Collections.ObjectModel;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using BuildTrack.Admin.Models;
using BuildTrack.Admin.Services;

namespace BuildTrack.Admin.ViewModels;

public partial class FundReturnsViewModel : BaseViewModel
{
    private readonly ISupabaseService _supabase;
    private List<SupervisorFundReturn> _allReturns = new();

    [ObservableProperty]
    private ObservableCollection<SupervisorFundReturn> _returns = new();

    [ObservableProperty]
    private ObservableCollection<Profile> _supervisors = new();

    [ObservableProperty]
    private ObservableCollection<CompanyAccount> _accounts = new();

    [ObservableProperty]
    private decimal _totalReturnsReceived;

    [ObservableProperty]
    private string _searchQuery = string.Empty;

    // Form fields
    [ObservableProperty]
    private bool _isFormVisible;

    [ObservableProperty]
    private string _formReturnNumber = string.Empty;

    [ObservableProperty]
    private string _formSupervisorId = string.Empty;

    [ObservableProperty]
    private string _formAccountId = string.Empty;

    [ObservableProperty]
    private decimal _formAmount = 5000.00m;

    [ObservableProperty]
    private string _formDate = DateTime.UtcNow.ToString("yyyy-MM-dd");

    [ObservableProperty]
    private string _formMethod = "bank_transfer";

    [ObservableProperty]
    private string _formReference = string.Empty;

    [ObservableProperty]
    private string _formNotes = string.Empty;

    public FundReturnsViewModel(ISupabaseService supabase)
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

            _allReturns = await _supabase.GetSupervisorFundReturnsAsync();
            ApplyFilter();
            TotalReturnsReceived = _allReturns.Sum(r => r.Amount);
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Failed to load fund returns: {ex.Message}";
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
            ? _allReturns
            : _allReturns.Where(r => r.SupervisorName.ToLowerInvariant().Contains(q) ||
                                     r.ReturnNumber.ToLowerInvariant().Contains(q) ||
                                     (r.ReferenceNumber?.ToLowerInvariant().Contains(q) ?? false)).ToList();

        Returns = new ObservableCollection<SupervisorFundReturn>(filtered);
    }

    [RelayCommand]
    public void OpenAddForm()
    {
        FormReturnNumber = $"RET-{DateTime.UtcNow:yyyyMMdd}-{_allReturns.Count + 1:D3}";
        FormSupervisorId = Supervisors.FirstOrDefault()?.Id ?? string.Empty;
        FormAccountId = Accounts.FirstOrDefault()?.Id ?? string.Empty;
        FormAmount = 5000.00m;
        FormDate = DateTime.UtcNow.ToString("yyyy-MM-dd");
        FormMethod = "bank_transfer";
        FormReference = string.Empty;
        FormNotes = "Unspent site cash returned to treasury";
        IsFormVisible = true;
    }

    [RelayCommand]
    public void CloseForm()
    {
        IsFormVisible = false;
    }

    [RelayCommand]
    public async Task SaveReturnAsync()
    {
        if (string.IsNullOrWhiteSpace(FormSupervisorId) || FormAmount <= 0)
        {
            ErrorMessage = "Select a supervisor and enter a positive return amount.";
            return;
        }

        IsLoading = true;
        try
        {
            // Validate supervisor has sufficient balance to return
            var summaries = await _supabase.GetSupervisorFundSummariesAsync();
            var supSummary = summaries.FirstOrDefault(s => s.SupervisorId == FormSupervisorId);
            if (supSummary != null && supSummary.CurrentBalance < FormAmount)
            {
                ErrorMessage = $"Cannot return {FormAmount:C}. Supervisor current balance is only {supSummary.CurrentBalance:C}.";
                IsLoading = false;
                return;
            }

            var sup = Supervisors.FirstOrDefault(s => s.Id == FormSupervisorId);
            var acc = Accounts.FirstOrDefault(a => a.Id == FormAccountId);

            var fundReturn = new SupervisorFundReturn
            {
                Id = Guid.NewGuid().ToString(),
                ReturnNumber = FormReturnNumber,
                SupervisorId = FormSupervisorId,
                SupervisorName = sup?.FullName ?? string.Empty,
                AccountId = FormAccountId,
                DestinationAccountName = acc?.AccountName,
                ReturnDate = FormDate,
                Amount = FormAmount,
                PaymentMethod = FormMethod,
                ReferenceNumber = string.IsNullOrWhiteSpace(FormReference) ? null : FormReference.Trim(),
                Notes = string.IsNullOrWhiteSpace(FormNotes) ? null : FormNotes.Trim()
            };

            await _supabase.AddSupervisorFundReturnAsync(fundReturn);
            SuccessMessage = $"Cash return of {fundReturn.Amount:C} from {fundReturn.SupervisorName} received successfully.";
            IsFormVisible = false;
            await LoadAsync();
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Return recording failed: {ex.Message}";
        }
        finally
        {
            IsLoading = false;
        }
    }
}

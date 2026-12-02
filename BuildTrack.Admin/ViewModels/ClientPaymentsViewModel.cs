using System.Collections.ObjectModel;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using BuildTrack.Admin.Models;
using BuildTrack.Admin.Services;

namespace BuildTrack.Admin.ViewModels;

public partial class ClientPaymentsViewModel : BaseViewModel
{
    private readonly ISupabaseService _supabase;
    private List<ClientPayment> _allPayments = new();

    [ObservableProperty]
    private ObservableCollection<ClientPayment> _payments = new();

    [ObservableProperty]
    private ObservableCollection<Client> _clients = new();

    [ObservableProperty]
    private ObservableCollection<Project> _projects = new();

    [ObservableProperty]
    private ObservableCollection<CompanyAccount> _accounts = new();

    [ObservableProperty]
    private decimal _totalPaymentsReceived;

    [ObservableProperty]
    private string _searchQuery = string.Empty;

    // Form fields
    [ObservableProperty]
    private bool _isFormVisible;

    [ObservableProperty]
    private string _formReceiptNumber = string.Empty;

    [ObservableProperty]
    private string _formClientId = string.Empty;

    [ObservableProperty]
    private string? _formProjectId;

    [ObservableProperty]
    private string _formAccountId = string.Empty;

    [ObservableProperty]
    private decimal _formAmount;

    [ObservableProperty]
    private string _formPaymentDate = DateTime.UtcNow.ToString("yyyy-MM-dd");

    [ObservableProperty]
    private string _formPaymentMethod = "bank_transfer";

    [ObservableProperty]
    private string _formReferenceNumber = string.Empty;

    [ObservableProperty]
    private string _formNotes = string.Empty;

    public ClientPaymentsViewModel(ISupabaseService supabase)
    {
        _supabase = supabase;
    }

    [RelayCommand]
    public override async Task LoadAsync()
    {
        IsLoading = true;
        try
        {
            var cl = await _supabase.GetClientsAsync();
            Clients = new ObservableCollection<Client>(cl);

            var pr = await _supabase.GetProjectsAsync();
            Projects = new ObservableCollection<Project>(pr);

            var acc = await _supabase.GetCompanyAccountsAsync();
            Accounts = new ObservableCollection<CompanyAccount>(acc);

            _allPayments = await _supabase.GetClientPaymentsAsync();
            ApplyFilter();
            TotalPaymentsReceived = _allPayments.Sum(p => p.Amount);
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Failed to load payments: {ex.Message}";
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
            ? _allPayments
            : _allPayments.Where(p => p.ClientName.ToLowerInvariant().Contains(q) ||
                                     p.ReceiptNumber.ToLowerInvariant().Contains(q) ||
                                     (p.ProjectName?.ToLowerInvariant().Contains(q) ?? false) ||
                                     (p.ReferenceNumber?.ToLowerInvariant().Contains(q) ?? false)).ToList();

        Payments = new ObservableCollection<ClientPayment>(filtered);
    }

    [RelayCommand]
    public void OpenAddForm()
    {
        FormReceiptNumber = $"RCP-{DateTime.UtcNow:yyyyMMdd}-{_allPayments.Count + 1:D3}";
        FormClientId = Clients.FirstOrDefault()?.Id ?? string.Empty;
        FormProjectId = Projects.FirstOrDefault(p => p.ClientId == FormClientId)?.Id;
        FormAccountId = Accounts.FirstOrDefault()?.Id ?? string.Empty;
        FormAmount = 0m;
        FormPaymentDate = DateTime.UtcNow.ToString("yyyy-MM-dd");
        FormPaymentMethod = "bank_transfer";
        FormReferenceNumber = string.Empty;
        FormNotes = string.Empty;
        IsFormVisible = true;
    }

    [RelayCommand]
    public void CloseForm()
    {
        IsFormVisible = false;
    }

    [RelayCommand]
    public async Task SavePaymentAsync()
    {
        if (string.IsNullOrWhiteSpace(FormClientId) || FormAmount <= 0)
        {
            ErrorMessage = "Please select a client and enter a valid positive amount.";
            return;
        }

        IsLoading = true;
        try
        {
            var client = Clients.FirstOrDefault(c => c.Id == FormClientId);
            var project = Projects.FirstOrDefault(p => p.Id == FormProjectId);
            var account = Accounts.FirstOrDefault(a => a.Id == FormAccountId);

            var payment = new ClientPayment
            {
                Id = Guid.NewGuid().ToString(),
                ReceiptNumber = FormReceiptNumber,
                ClientId = FormClientId,
                ClientName = client?.Name ?? string.Empty,
                ProjectId = FormProjectId,
                ProjectName = project?.Name,
                AccountId = FormAccountId,
                AccountName = account?.AccountName,
                Amount = FormAmount,
                PaymentDate = FormPaymentDate,
                PaymentMethod = FormPaymentMethod,
                ReferenceNumber = string.IsNullOrWhiteSpace(FormReferenceNumber) ? null : FormReferenceNumber.Trim(),
                Notes = string.IsNullOrWhiteSpace(FormNotes) ? null : FormNotes.Trim()
            };

            await _supabase.AddClientPaymentAsync(payment);
            SuccessMessage = $"Payment of {payment.Amount:C} recorded successfully.";
            IsFormVisible = false;
            await LoadAsync();
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Error saving payment: {ex.Message}";
        }
        finally
        {
            IsLoading = false;
        }
    }
}

using System.Collections.ObjectModel;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using BuildTrack.Admin.Models;
using BuildTrack.Admin.Services;

namespace BuildTrack.Admin.ViewModels;

public partial class CompanyAccountsViewModel : BaseViewModel
{
    private readonly ISupabaseService _supabase;

    [ObservableProperty]
    private ObservableCollection<CompanyAccount> _accounts = new();

    [ObservableProperty]
    private CompanyAccount? _selectedAccount;

    [ObservableProperty]
    private decimal _totalCashBalance;

    [ObservableProperty]
    private decimal _totalBankBalance;

    [ObservableProperty]
    private decimal _grandTotalBalance;

    // Account ledger transactions
    [ObservableProperty]
    private ObservableCollection<ClientPayment> _accountPayments = new();

    [ObservableProperty]
    private ObservableCollection<SupervisorFundTransfer> _accountTransfers = new();

    [ObservableProperty]
    private ObservableCollection<SupervisorFundReturn> _accountReturns = new();

    [ObservableProperty]
    private ObservableCollection<Expense> _accountDirectExpenses = new();

    // Form fields
    [ObservableProperty]
    private bool _isFormVisible;

    [ObservableProperty]
    private bool _isEditing;

    [ObservableProperty]
    private string _formId = string.Empty;

    [ObservableProperty]
    private string _formName = string.Empty;

    [ObservableProperty]
    private string _formType = "bank"; // 'bank', 'cash'

    [ObservableProperty]
    private string _formNumber = string.Empty;

    [ObservableProperty]
    private string _formBankName = string.Empty;

    [ObservableProperty]
    private decimal _formOpeningBalance;

    [ObservableProperty]
    private string _formNotes = string.Empty;

    public CompanyAccountsViewModel(ISupabaseService supabase)
    {
        _supabase = supabase;
    }

    [RelayCommand]
    public override async Task LoadAsync()
    {
        IsLoading = true;
        try
        {
            var accs = await _supabase.GetCompanyAccountsAsync();
            Accounts = new ObservableCollection<CompanyAccount>(accs);

            TotalCashBalance = Accounts.Where(a => a.AccountType == "cash").Sum(a => a.CurrentBalance);
            TotalBankBalance = Accounts.Where(a => a.AccountType == "bank").Sum(a => a.CurrentBalance);
            GrandTotalBalance = TotalCashBalance + TotalBankBalance;

            if (Accounts.Count > 0 && SelectedAccount == null)
            {
                SelectedAccount = Accounts[0];
            }
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Failed to load company accounts: {ex.Message}";
        }
        finally
        {
            IsLoading = false;
        }
    }

    partial void OnSelectedAccountChanged(CompanyAccount? value)
    {
        if (value != null)
        {
            _ = LoadAccountLedgerAsync(value.Id);
        }
    }

    private async Task LoadAccountLedgerAsync(string accountId)
    {
        var allPayments = await _supabase.GetClientPaymentsAsync();
        AccountPayments = new ObservableCollection<ClientPayment>(allPayments.Where(p => p.AccountId == accountId));

        var allTransfers = await _supabase.GetSupervisorFundTransfersAsync();
        AccountTransfers = new ObservableCollection<SupervisorFundTransfer>(allTransfers.Where(t => t.AccountId == accountId));

        var allReturns = await _supabase.GetSupervisorFundReturnsAsync();
        AccountReturns = new ObservableCollection<SupervisorFundReturn>(allReturns.Where(r => r.AccountId == accountId));

        var allExpenses = await _supabase.GetExpensesAsync();
        AccountDirectExpenses = new ObservableCollection<Expense>(allExpenses.Where(e => e.PaymentSource == "CompanyAccount" && e.AccountId == accountId));
    }

    [RelayCommand]
    public void OpenAddForm()
    {
        IsEditing = false;
        FormId = Guid.NewGuid().ToString();
        FormName = string.Empty;
        FormType = "bank";
        FormNumber = string.Empty;
        FormBankName = string.Empty;
        FormOpeningBalance = 0m;
        FormNotes = string.Empty;
        IsFormVisible = true;
    }

    [RelayCommand]
    public void OpenEditForm(CompanyAccount? acc)
    {
        if (acc == null) return;
        IsEditing = true;
        FormId = acc.Id;
        FormName = acc.AccountName;
        FormType = acc.AccountType;
        FormNumber = acc.AccountNumber ?? string.Empty;
        FormBankName = acc.BankName ?? string.Empty;
        FormOpeningBalance = acc.OpeningBalance;
        FormNotes = acc.Notes ?? string.Empty;
        IsFormVisible = true;
    }

    [RelayCommand]
    public void CloseForm()
    {
        IsFormVisible = false;
    }

    [RelayCommand]
    public async Task SaveAccountAsync()
    {
        if (string.IsNullOrWhiteSpace(FormName))
        {
            ErrorMessage = "Account name is required.";
            return;
        }

        IsLoading = true;
        try
        {
            var acc = new CompanyAccount
            {
                Id = FormId,
                AccountName = FormName.Trim(),
                AccountType = FormType,
                AccountNumber = string.IsNullOrWhiteSpace(FormNumber) ? null : FormNumber.Trim(),
                BankName = string.IsNullOrWhiteSpace(FormBankName) ? null : FormBankName.Trim(),
                OpeningBalance = FormOpeningBalance,
                Notes = string.IsNullOrWhiteSpace(FormNotes) ? null : FormNotes.Trim()
            };

            if (IsEditing)
            {
                await _supabase.UpdateCompanyAccountAsync(acc);
                SuccessMessage = "Account updated successfully.";
            }
            else
            {
                await _supabase.AddCompanyAccountAsync(acc);
                SuccessMessage = "Account registered successfully.";
            }

            IsFormVisible = false;
            await LoadAsync();
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Error saving account: {ex.Message}";
        }
        finally
        {
            IsLoading = false;
        }
    }
}

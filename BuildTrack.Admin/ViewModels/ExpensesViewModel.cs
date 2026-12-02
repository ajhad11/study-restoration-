using System.Collections.ObjectModel;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using BuildTrack.Admin.Models;
using BuildTrack.Admin.Services;

namespace BuildTrack.Admin.ViewModels;

public partial class ExpensesViewModel : BaseViewModel
{
    private readonly ISupabaseService _supabase;
    private List<Expense> _allExpenses = new();

    [ObservableProperty]
    private ObservableCollection<Expense> _expenses = new();

    [ObservableProperty]
    private ObservableCollection<Client> _clients = new();

    [ObservableProperty]
    private ObservableCollection<Project> _projects = new();

    [ObservableProperty]
    private ObservableCollection<Profile> _supervisors = new();

    [ObservableProperty]
    private ObservableCollection<CompanyAccount> _accounts = new();

    [ObservableProperty]
    private Expense? _selectedExpense;

    [ObservableProperty]
    private decimal _totalExpensesAmount;

    [ObservableProperty]
    private string _searchQuery = string.Empty;

    [ObservableProperty]
    private string _selectedTypeFilter = "All";

    // Form fields
    [ObservableProperty]
    private bool _isFormVisible;

    [ObservableProperty]
    private string _formExpenseNumber = string.Empty;

    [ObservableProperty]
    private string _formDate = DateTime.UtcNow.ToString("yyyy-MM-dd");

    [ObservableProperty]
    private string _formExpenseType = "Construction"; // Construction, Planning, Designing, Additional, General

    [ObservableProperty]
    private string _formCategory = "Cement & Concrete";

    [ObservableProperty]
    private string _formDescription = string.Empty;

    [ObservableProperty]
    private string? _formClientId;

    [ObservableProperty]
    private string? _formProjectId;

    [ObservableProperty]
    private string? _formSupervisorId;

    [ObservableProperty]
    private string _formPaymentSource = "SupervisorFund"; // CompanyAccount, SupervisorFund

    [ObservableProperty]
    private string? _formAccountId;

    [ObservableProperty]
    private string _formSupplierName = string.Empty;

    [ObservableProperty]
    private string _formPaymentMethod = "cash";

    [ObservableProperty]
    private string _formNotes = string.Empty;

    [ObservableProperty]
    private ObservableCollection<ExpenseItem> _formItems = new();

    [ObservableProperty]
    private decimal _formCalculatedTotal;

    // Single item add inputs
    [ObservableProperty]
    private string _newItemName = string.Empty;

    [ObservableProperty]
    private string _newItemDescription = string.Empty;

    [ObservableProperty]
    private decimal _newItemQuantity = 1.0m;

    [ObservableProperty]
    private string _newItemUnit = "Bags";

    [ObservableProperty]
    private decimal _newItemUnitPrice = 350.0m;

    public ExpensesViewModel(ISupabaseService supabase)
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

            var sups = await _supabase.GetSupervisorsAsync();
            Supervisors = new ObservableCollection<Profile>(sups);

            var accs = await _supabase.GetCompanyAccountsAsync();
            Accounts = new ObservableCollection<CompanyAccount>(accs);

            _allExpenses = await _supabase.GetExpensesAsync();
            ApplyFilter();
            TotalExpensesAmount = _allExpenses.Where(e => e.Status != "flagged").Sum(e => e.TotalAmount);

            if (Expenses.Count > 0 && SelectedExpense == null)
            {
                SelectedExpense = Expenses[0];
            }
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Failed to load expenses: {ex.Message}";
        }
        finally
        {
            IsLoading = false;
        }
    }

    partial void OnSearchQueryChanged(string value) => ApplyFilter();
    partial void OnSelectedTypeFilterChanged(string value) => ApplyFilter();

    private void ApplyFilter()
    {
        var q = SearchQuery.Trim().ToLowerInvariant();
        var type = SelectedTypeFilter;

        var filtered = _allExpenses.AsEnumerable();
        if (type != "All")
        {
            filtered = filtered.Where(e => e.ExpenseType.Equals(type, StringComparison.OrdinalIgnoreCase));
        }

        if (!string.IsNullOrWhiteSpace(q))
        {
            filtered = filtered.Where(e => e.ExpenseNumber.ToLowerInvariant().Contains(q) ||
                                           e.Description.ToLowerInvariant().Contains(q) ||
                                           (e.SupplierName?.ToLowerInvariant().Contains(q) ?? false) ||
                                           (e.ProjectName?.ToLowerInvariant().Contains(q) ?? false) ||
                                           (e.SupervisorName?.ToLowerInvariant().Contains(q) ?? false));
        }

        Expenses = new ObservableCollection<Expense>(filtered.ToList());
    }

    [RelayCommand]
    public void OpenAddForm()
    {
        FormExpenseNumber = $"EXP-{DateTime.UtcNow:yyyyMMdd}-{_allExpenses.Count + 1:D3}";
        FormDate = DateTime.UtcNow.ToString("yyyy-MM-dd");
        FormExpenseType = "Construction";
        FormCategory = "Cement & Concrete";
        FormDescription = string.Empty;
        FormClientId = Clients.FirstOrDefault()?.Id;
        FormProjectId = Projects.FirstOrDefault()?.Id;
        FormSupervisorId = Supervisors.FirstOrDefault()?.Id;
        FormPaymentSource = "SupervisorFund";
        FormAccountId = Accounts.FirstOrDefault()?.Id;
        FormSupplierName = string.Empty;
        FormPaymentMethod = "cash";
        FormNotes = string.Empty;

        FormItems.Clear();
        NewItemName = "UltraTech 53 Grade Cement";
        NewItemDescription = "Foundation grade";
        NewItemQuantity = 40.0m;
        NewItemUnit = "Bags";
        NewItemUnitPrice = 375.0m;
        AddItem(); // pre-populate first sample item

        IsFormVisible = true;
    }

    [RelayCommand]
    public void AddItem()
    {
        if (string.IsNullOrWhiteSpace(NewItemName) || NewItemUnitPrice <= 0 || NewItemQuantity <= 0)
        {
            ErrorMessage = "Enter valid item name, quantity, and unit price.";
            return;
        }

        FormItems.Add(new ExpenseItem
        {
            ItemName = NewItemName.Trim(),
            Description = NewItemDescription.Trim(),
            Quantity = NewItemQuantity,
            Unit = NewItemUnit.Trim(),
            UnitPrice = NewItemUnitPrice
        });

        RecalculateFormTotal();

        NewItemName = string.Empty;
        NewItemDescription = string.Empty;
        NewItemQuantity = 1.0m;
        NewItemUnitPrice = 0m;
    }

    [RelayCommand]
    public void RemoveItem(ExpenseItem? item)
    {
        if (item != null)
        {
            FormItems.Remove(item);
            RecalculateFormTotal();
        }
    }

    private void RecalculateFormTotal()
    {
        FormCalculatedTotal = FormItems.Sum(i => i.LineTotal);
    }

    [RelayCommand]
    public void CloseForm()
    {
        IsFormVisible = false;
    }

    [RelayCommand]
    public async Task SaveExpenseAsync()
    {
        if (string.IsNullOrWhiteSpace(FormDescription) || FormItems.Count == 0)
        {
            ErrorMessage = "Please enter an expense description and at least one purchase item.";
            return;
        }

        IsLoading = true;
        try
        {
            var cl = Clients.FirstOrDefault(c => c.Id == FormClientId);
            var pr = Projects.FirstOrDefault(p => p.Id == FormProjectId);
            var sup = Supervisors.FirstOrDefault(s => s.Id == FormSupervisorId);

            var exp = new Expense
            {
                Id = Guid.NewGuid().ToString(),
                ExpenseNumber = FormExpenseNumber,
                ExpenseDate = FormDate,
                ExpenseType = FormExpenseType,
                Category = FormCategory,
                Description = FormDescription.Trim(),
                ClientId = FormClientId,
                ClientName = cl?.Name,
                ProjectId = FormProjectId,
                ProjectName = pr?.Name,
                SupervisorId = FormSupervisorId,
                SupervisorName = sup?.FullName,
                PaymentSource = FormPaymentSource,
                AccountId = FormAccountId,
                SupplierName = string.IsNullOrWhiteSpace(FormSupplierName) ? null : FormSupplierName.Trim(),
                PaymentMethod = FormPaymentMethod,
                Notes = string.IsNullOrWhiteSpace(FormNotes) ? null : FormNotes.Trim(),
                Status = "submitted"
            };

            foreach (var item in FormItems)
            {
                item.ExpenseId = exp.Id;
                exp.Items.Add(item);
            }
            exp.TotalAmount = exp.Items.Sum(i => i.LineTotal);

            await _supabase.AddExpenseAsync(exp);
            SuccessMessage = $"Expense {exp.ExpenseNumber} for {exp.TotalAmount:C} recorded successfully.";
            IsFormVisible = false;
            await LoadAsync();
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Error saving expense: {ex.Message}";
        }
        finally
        {
            IsLoading = false;
        }
    }
}

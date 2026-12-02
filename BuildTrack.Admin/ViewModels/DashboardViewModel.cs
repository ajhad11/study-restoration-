using System.Collections.ObjectModel;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using BuildTrack.Admin.Models;
using BuildTrack.Admin.Services;

namespace BuildTrack.Admin.ViewModels;

public partial class DashboardViewModel : BaseViewModel
{
    private readonly ISupabaseService _supabase;

    [ObservableProperty]
    private DashboardMetrics _metrics = new();

    [ObservableProperty]
    private ObservableCollection<ClientPayment> _recentPayments = new();

    [ObservableProperty]
    private ObservableCollection<Expense> _recentExpenses = new();

    [ObservableProperty]
    private ObservableCollection<SupervisorFundTransfer> _recentTransfers = new();

    [ObservableProperty]
    private ObservableCollection<Project> _projectSummaries = new();

    [ObservableProperty]
    private decimal _constructionCostBreakdown;

    [ObservableProperty]
    private decimal _planningCostBreakdown;

    [ObservableProperty]
    private decimal _designingCostBreakdown;

    [ObservableProperty]
    private decimal _additionalCostBreakdown;

    public DashboardViewModel(ISupabaseService supabase)
    {
        _supabase = supabase;
    }

    [RelayCommand]
    public override async Task LoadAsync()
    {
        IsLoading = true;
        try
        {
            Metrics = await _supabase.GetDashboardMetricsAsync();

            var payments = await _supabase.GetClientPaymentsAsync();
            RecentPayments = new ObservableCollection<ClientPayment>(payments.Take(5));

            var expenses = await _supabase.GetExpensesAsync();
            RecentExpenses = new ObservableCollection<Expense>(expenses.Take(5));

            var transfers = await _supabase.GetSupervisorFundTransfersAsync();
            RecentTransfers = new ObservableCollection<SupervisorFundTransfer>(transfers.Take(5));

            var projects = await _supabase.GetProjectsAsync();
            ProjectSummaries = new ObservableCollection<Project>(projects);

            // Cost breakdowns
            ConstructionCostBreakdown = expenses.Where(e => e.ExpenseType == "Construction").Sum(e => e.TotalAmount);
            PlanningCostBreakdown = expenses.Where(e => e.ExpenseType == "Planning").Sum(e => e.TotalAmount);
            DesigningCostBreakdown = expenses.Where(e => e.ExpenseType == "Designing").Sum(e => e.TotalAmount);
            AdditionalCostBreakdown = expenses.Where(e => e.ExpenseType == "Additional" || e.ExpenseType == "General").Sum(e => e.TotalAmount);
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Failed to load dashboard: {ex.Message}";
        }
        finally
        {
            IsLoading = false;
        }
    }
}

using System.Collections.ObjectModel;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using BuildTrack.Admin.Core.Helpers;
using BuildTrack.Admin.Models;
using BuildTrack.Admin.Services;

namespace BuildTrack.Admin.ViewModels;

public class ReportRow
{
    public string Column1 { get; set; } = string.Empty;
    public string Column2 { get; set; } = string.Empty;
    public string Column3 { get; set; } = string.Empty;
    public string Column4 { get; set; } = string.Empty;
    public string Column5 { get; set; } = string.Empty;
    public decimal Amount { get; set; }
}

public partial class FinancialReportsViewModel : BaseViewModel
{
    private readonly ISupabaseService _supabase;

    [ObservableProperty]
    private string _selectedReportType = "ProjectProfit"; // 'ProjectProfit', 'SupervisorLedger', 'ClientPayments', 'Purchases', 'CompanyAccounts'

    [ObservableProperty]
    private string _headerCol1 = "Project";

    [ObservableProperty]
    private string _headerCol2 = "Client";

    [ObservableProperty]
    private string _headerCol3 = "Agreed Construction Cost";

    [ObservableProperty]
    private string _headerCol4 = "Target 15% Profit";

    [ObservableProperty]
    private string _headerCol5 = "Total Received";

    [ObservableProperty]
    private ObservableCollection<ReportRow> _reportRows = new();

    [ObservableProperty]
    private decimal _reportTotalAmount;

    public FinancialReportsViewModel(ISupabaseService supabase)
    {
        _supabase = supabase;
    }

    [RelayCommand]
    public override async Task LoadAsync()
    {
        IsLoading = true;
        try
        {
            switch (SelectedReportType)
            {
                case "ProjectProfit":
                    await GenerateProjectProfitReportAsync();
                    break;
                case "SupervisorLedger":
                    await GenerateSupervisorLedgerReportAsync();
                    break;
                case "ClientPayments":
                    await GenerateClientPaymentsReportAsync();
                    break;
                case "Purchases":
                    await GeneratePurchasesReportAsync();
                    break;
                case "CompanyAccounts":
                    await GenerateCompanyAccountsReportAsync();
                    break;
            }
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Report generation error: {ex.Message}";
        }
        finally
        {
            IsLoading = false;
        }
    }

    partial void OnSelectedReportTypeChanged(string value)
    {
        _ = LoadAsync();
    }

    private async Task GenerateProjectProfitReportAsync()
    {
        HeaderCol1 = "Project Name";
        HeaderCol2 = "Client";
        HeaderCol3 = "Agreed Cost";
        HeaderCol4 = "15% Target Profit";
        HeaderCol5 = "Cost Balance";

        var projects = await _supabase.GetProjectsAsync();
        var rows = projects.Select(p => new ReportRow
        {
            Column1 = p.Name,
            Column2 = p.ClientName,
            Column3 = CurrencyHelper.FormatInr(p.AgreedConstructionCost),
            Column4 = CurrencyHelper.FormatInr(p.CalculatedCompanyProfit),
            Column5 = CurrencyHelper.FormatInr(p.AgreedConstructionCost - p.TotalConstructionExpenses),
            Amount = p.CalculatedCompanyProfit
        }).ToList();

        ReportRows = new ObservableCollection<ReportRow>(rows);
        ReportTotalAmount = rows.Sum(r => r.Amount);
    }

    private async Task GenerateSupervisorLedgerReportAsync()
    {
        HeaderCol1 = "Supervisor";
        HeaderCol2 = "Employee Code";
        HeaderCol3 = "Total Transferred";
        HeaderCol4 = "Total Expenses";
        HeaderCol5 = "Outstanding Balance";

        var summaries = await _supabase.GetSupervisorFundSummariesAsync();
        var rows = summaries.Select(s => new ReportRow
        {
            Column1 = s.SupervisorName,
            Column2 = s.EmployeeCode,
            Column3 = CurrencyHelper.FormatInr(s.TotalTransfers),
            Column4 = CurrencyHelper.FormatInr(s.TotalExpenses),
            Column5 = CurrencyHelper.FormatInr(s.CurrentBalance),
            Amount = s.CurrentBalance
        }).ToList();

        ReportRows = new ObservableCollection<ReportRow>(rows);
        ReportTotalAmount = rows.Sum(r => r.Amount);
    }

    private async Task GenerateClientPaymentsReportAsync()
    {
        HeaderCol1 = "Receipt #";
        HeaderCol2 = "Client";
        HeaderCol3 = "Project";
        HeaderCol4 = "Date";
        HeaderCol5 = "Method";

        var payments = await _supabase.GetClientPaymentsAsync();
        var rows = payments.Select(p => new ReportRow
        {
            Column1 = p.ReceiptNumber,
            Column2 = p.ClientName,
            Column3 = p.ProjectName ?? "-",
            Column4 = p.PaymentDate,
            Column5 = p.PaymentMethod.ToUpper(),
            Amount = p.Amount
        }).ToList();

        ReportRows = new ObservableCollection<ReportRow>(rows);
        ReportTotalAmount = rows.Sum(r => r.Amount);
    }

    private async Task GeneratePurchasesReportAsync()
    {
        HeaderCol1 = "Expense #";
        HeaderCol2 = "Supplier";
        HeaderCol3 = "Category";
        HeaderCol4 = "Project";
        HeaderCol5 = "Date";

        var expenses = await _supabase.GetExpensesAsync();
        var rows = expenses.Select(e => new ReportRow
        {
            Column1 = e.ExpenseNumber,
            Column2 = e.SupplierName ?? "Local Direct",
            Column3 = e.Category,
            Column4 = e.ProjectName ?? "-",
            Column5 = e.ExpenseDate,
            Amount = e.TotalAmount
        }).ToList();

        ReportRows = new ObservableCollection<ReportRow>(rows);
        ReportTotalAmount = rows.Sum(r => r.Amount);
    }

    private async Task GenerateCompanyAccountsReportAsync()
    {
        HeaderCol1 = "Account Name";
        HeaderCol2 = "Account Type";
        HeaderCol3 = "Account / Bank";
        HeaderCol4 = "Opening Balance";
        HeaderCol5 = "Current Calculated";

        var accounts = await _supabase.GetCompanyAccountsAsync();
        var rows = accounts.Select(a => new ReportRow
        {
            Column1 = a.AccountName,
            Column2 = a.AccountType.ToUpper(),
            Column3 = a.BankName ?? a.AccountNumber ?? "-",
            Column4 = CurrencyHelper.FormatInr(a.OpeningBalance),
            Column5 = CurrencyHelper.FormatInr(a.CurrentBalance),
            Amount = a.CurrentBalance
        }).ToList();

        ReportRows = new ObservableCollection<ReportRow>(rows);
        ReportTotalAmount = rows.Sum(r => r.Amount);
    }

    [RelayCommand]
    public void ExportToCsv()
    {
        if (ReportRows.Count == 0) return;

        var header = $"{HeaderCol1},{HeaderCol2},{HeaderCol3},{HeaderCol4},{HeaderCol5},Amount";
        var lines = ReportRows.Select(r => $"\"{r.Column1}\",\"{r.Column2}\",\"{r.Column3}\",\"{r.Column4}\",\"{r.Column5}\",{r.Amount}");

        var exported = CsvExporter.ExportToCsv($"BuildTrack_Report_{SelectedReportType}_{DateTime.UtcNow:yyyyMMdd}.csv", header, lines);
        if (exported)
        {
            SuccessMessage = "Report exported to CSV successfully.";
        }
    }
}

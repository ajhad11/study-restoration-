using System.Collections.ObjectModel;
using System.Text.Json.Serialization;
using Supabase.Postgrest.Attributes;
using Supabase.Postgrest.Models;

namespace BuildTrack.Admin.Models;

[Table("profiles")]
public class Profile : BaseModel
{
    [PrimaryKey("id", false)]
    [JsonPropertyName("id")]
    public string Id { get; set; } = Guid.NewGuid().ToString();

    [Column("email")]
    [JsonPropertyName("email")]
    public string Email { get; set; } = string.Empty;

    [Column("full_name")]
    [JsonPropertyName("full_name")]
    public string FullName { get; set; } = string.Empty;

    [Column("phone")]
    [JsonPropertyName("phone")]
    public string? Phone { get; set; }

    [Column("role")]
    [JsonPropertyName("role")]
    public string Role { get; set; } = "supervisor"; // 'admin', 'supervisor'

    [Column("employee_code")]
    [JsonPropertyName("employee_code")]
    public string? EmployeeCode { get; set; }

    [Column("is_active")]
    [JsonPropertyName("is_active")]
    public bool IsActive { get; set; } = true;

    [Column("created_at")]
    [JsonPropertyName("created_at")]
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}

[Table("clients")]
public class Client : BaseModel
{
    [PrimaryKey("id", false)]
    [JsonPropertyName("id")]
    public string Id { get; set; } = Guid.NewGuid().ToString();

    [Column("name")]
    [JsonPropertyName("name")]
    public string Name { get; set; } = string.Empty;

    [Column("phone")]
    [JsonPropertyName("phone")]
    public string? Phone { get; set; }

    [Column("email")]
    [JsonPropertyName("email")]
    public string? Email { get; set; }

    [Column("address")]
    [JsonPropertyName("address")]
    public string? Address { get; set; }

    [Column("notes")]
    [JsonPropertyName("notes")]
    public string? Notes { get; set; }

    [Column("is_archived")]
    [JsonPropertyName("is_archived")]
    public bool IsArchived { get; set; } = false;

    [Column("created_at")]
    [JsonPropertyName("created_at")]
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // View-helper properties
    [JsonIgnore]
    public decimal TotalPaymentsReceived { get; set; }

    [JsonIgnore]
    public decimal TotalProjectsAgreedCost { get; set; }

    [JsonIgnore]
    public decimal TotalExpenses { get; set; }
}

[Table("projects")]
public class Project : BaseModel
{
    [PrimaryKey("id", false)]
    [JsonPropertyName("id")]
    public string Id { get; set; } = Guid.NewGuid().ToString();

    [Column("name")]
    [JsonPropertyName("name")]
    public string Name { get; set; } = string.Empty;

    [Column("client_id")]
    [JsonPropertyName("client_id")]
    public string ClientId { get; set; } = string.Empty;

    [Column("site_address")]
    [JsonPropertyName("site_address")]
    public string? SiteAddress { get; set; }

    [Column("start_date")]
    [JsonPropertyName("start_date")]
    public string? StartDate { get; set; }

    [Column("expected_completion_date")]
    [JsonPropertyName("expected_completion_date")]
    public string? ExpectedCompletionDate { get; set; }

    [Column("actual_end_date")]
    [JsonPropertyName("actual_end_date")]
    public string? ActualEndDate { get; set; }

    [Column("status")]
    [JsonPropertyName("status")]
    public string Status { get; set; } = "in_progress"; // 'planning', 'in_progress', 'on_hold', 'completed', 'archived'

    [Column("agreed_construction_cost")]
    [JsonPropertyName("agreed_construction_cost")]
    public decimal AgreedConstructionCost { get; set; }

    [Column("company_profit_percentage")]
    [JsonPropertyName("company_profit_percentage")]
    public decimal CompanyProfitPercentage { get; set; } = 15.0m;

    [Column("planning_designing_charges")]
    [JsonPropertyName("planning_designing_charges")]
    public decimal PlanningDesigningCharges { get; set; }

    [Column("other_charges")]
    [JsonPropertyName("other_charges")]
    public decimal OtherCharges { get; set; }

    [Column("notes")]
    [JsonPropertyName("notes")]
    public string? Notes { get; set; }

    [Column("is_archived")]
    [JsonPropertyName("is_archived")]
    public bool IsArchived { get; set; } = false;

    [Column("created_at")]
    [JsonPropertyName("created_at")]
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // Computed Profit Invariant: Strictly 15% (or configured %) of agreed construction cost ONLY
    [JsonIgnore]
    public decimal CalculatedCompanyProfit => Math.Round(AgreedConstructionCost * (CompanyProfitPercentage / 100.0m), 2);

    [JsonIgnore]
    public decimal ConstructionAmountWithProfit => AgreedConstructionCost + CalculatedCompanyProfit;

    [JsonIgnore]
    public string ClientName { get; set; } = string.Empty;

    [JsonIgnore]
    public List<string> AssignedSupervisorIds { get; set; } = new();

    [JsonIgnore]
    public string AssignedSupervisorNames { get; set; } = string.Empty;

    [JsonIgnore]
    public decimal TotalPaymentsReceived { get; set; }

    [JsonIgnore]
    public decimal TotalConstructionExpenses { get; set; }

    [JsonIgnore]
    public decimal TotalPlanningCosts { get; set; }

    [JsonIgnore]
    public decimal OutstandingReceivable => Math.Max(0, (AgreedConstructionCost + PlanningDesigningCharges + OtherCharges) - TotalPaymentsReceived);
}

[Table("project_supervisors")]
public class SupervisorProject : BaseModel
{
    [PrimaryKey("id", false)]
    [JsonPropertyName("id")]
    public string Id { get; set; } = Guid.NewGuid().ToString();

    [Column("project_id")]
    [JsonPropertyName("project_id")]
    public string ProjectId { get; set; } = string.Empty;

    [Column("supervisor_id")]
    [JsonPropertyName("supervisor_id")]
    public string SupervisorId { get; set; } = string.Empty;

    [Column("assigned_at")]
    [JsonPropertyName("assigned_at")]
    public DateTime AssignedAt { get; set; } = DateTime.UtcNow;

    [JsonIgnore]
    public string ProjectName { get; set; } = string.Empty;

    [JsonIgnore]
    public string SupervisorName { get; set; } = string.Empty;
}

[Table("company_accounts")]
public class CompanyAccount : BaseModel
{
    [PrimaryKey("id", false)]
    [JsonPropertyName("id")]
    public string Id { get; set; } = Guid.NewGuid().ToString();

    [Column("name")]
    [JsonPropertyName("name")]
    public string AccountName { get; set; } = string.Empty;

    [Column("account_type")]
    [JsonPropertyName("account_type")]
    public string AccountType { get; set; } = "bank"; // 'bank', 'cash'

    [Column("account_number")]
    [JsonPropertyName("account_number")]
    public string? AccountNumber { get; set; }

    [Column("bank_name")]
    [JsonPropertyName("bank_name")]
    public string? BankName { get; set; }

    [Column("opening_balance")]
    [JsonPropertyName("opening_balance")]
    public decimal OpeningBalance { get; set; }

    [Column("current_balance")]
    [JsonPropertyName("current_balance")]
    public decimal CurrentBalance { get; set; }

    [Column("notes")]
    [JsonPropertyName("notes")]
    public string? Notes { get; set; }

    [Column("is_active")]
    [JsonPropertyName("is_active")]
    public bool IsActive { get; set; } = true;
}

[Table("client_payments")]
public class ClientPayment : BaseModel
{
    [PrimaryKey("id", false)]
    [JsonPropertyName("id")]
    public string Id { get; set; } = Guid.NewGuid().ToString();

    [Column("receipt_number")]
    [JsonPropertyName("receipt_number")]
    public string ReceiptNumber { get; set; } = string.Empty;

    [Column("client_id")]
    [JsonPropertyName("client_id")]
    public string ClientId { get; set; } = string.Empty;

    [Column("project_id")]
    [JsonPropertyName("project_id")]
    public string? ProjectId { get; set; }

    [Column("account_id")]
    [JsonPropertyName("account_id")]
    public string? AccountId { get; set; }

    [Column("payment_date")]
    [JsonPropertyName("payment_date")]
    public string PaymentDate { get; set; } = DateTime.UtcNow.ToString("yyyy-MM-dd");

    [Column("amount")]
    [JsonPropertyName("amount")]
    public decimal Amount { get; set; }

    [Column("payment_method")]
    [JsonPropertyName("payment_method")]
    public string PaymentMethod { get; set; } = "bank_transfer"; // 'cash', 'bank_transfer', 'cheque', 'upi', 'neft', 'rtgs'

    [Column("reference_number")]
    [JsonPropertyName("reference_number")]
    public string? ReferenceNumber { get; set; }

    [Column("notes")]
    [JsonPropertyName("notes")]
    public string? Notes { get; set; }

    [JsonIgnore]
    public string ClientName { get; set; } = string.Empty;

    [JsonIgnore]
    public string? ProjectName { get; set; }

    [JsonIgnore]
    public string? AccountName { get; set; }
}

[Table("supervisor_fund_transfers")]
public class SupervisorFundTransfer : BaseModel
{
    [PrimaryKey("id", false)]
    [JsonPropertyName("id")]
    public string Id { get; set; } = Guid.NewGuid().ToString();

    [Column("transfer_number")]
    [JsonPropertyName("transfer_number")]
    public string TransferNumber { get; set; } = string.Empty;

    [Column("supervisor_id")]
    [JsonPropertyName("supervisor_id")]
    public string SupervisorId { get; set; } = string.Empty;

    [Column("account_id")]
    [JsonPropertyName("account_id")]
    public string? AccountId { get; set; }

    [Column("transfer_date")]
    [JsonPropertyName("transfer_date")]
    public string TransferDate { get; set; } = DateTime.UtcNow.ToString("yyyy-MM-dd");

    [Column("amount")]
    [JsonPropertyName("amount")]
    public decimal Amount { get; set; }

    [Column("payment_method")]
    [JsonPropertyName("payment_method")]
    public string PaymentMethod { get; set; } = "upi";

    [Column("reference_number")]
    [JsonPropertyName("reference_number")]
    public string? ReferenceNumber { get; set; }

    [Column("notes")]
    [JsonPropertyName("notes")]
    public string? Notes { get; set; }

    [JsonIgnore]
    public string SupervisorName { get; set; } = string.Empty;

    [JsonIgnore]
    public string? SourceAccountName { get; set; }
}

[Table("expenses")]
public class Expense : BaseModel
{
    [PrimaryKey("id", false)]
    [JsonPropertyName("id")]
    public string Id { get; set; } = Guid.NewGuid().ToString();

    [Column("expense_number")]
    [JsonPropertyName("expense_number")]
    public string ExpenseNumber { get; set; } = string.Empty;

    [Column("expense_date")]
    [JsonPropertyName("expense_date")]
    public string ExpenseDate { get; set; } = DateTime.UtcNow.ToString("yyyy-MM-dd");

    [Column("expense_type")]
    [JsonPropertyName("expense_type")]
    public string ExpenseType { get; set; } = "Construction"; // 'Construction', 'Planning', 'Designing', 'Additional', 'General'

    [Column("category")]
    [JsonPropertyName("category")]
    public string Category { get; set; } = string.Empty;

    [Column("description")]
    [JsonPropertyName("description")]
    public string Description { get; set; } = string.Empty;

    [Column("client_id")]
    [JsonPropertyName("client_id")]
    public string? ClientId { get; set; }

    [Column("project_id")]
    [JsonPropertyName("project_id")]
    public string? ProjectId { get; set; }

    [Column("supervisor_id")]
    [JsonPropertyName("supervisor_id")]
    public string? SupervisorId { get; set; }

    [Column("payment_source")]
    [JsonPropertyName("payment_source")]
    public string PaymentSource { get; set; } = "SupervisorFund"; // 'CompanyAccount', 'SupervisorFund'

    [Column("account_id")]
    [JsonPropertyName("account_id")]
    public string? AccountId { get; set; }

    [Column("supplier_name")]
    [JsonPropertyName("supplier_name")]
    public string? SupplierName { get; set; }

    [Column("payment_method")]
    [JsonPropertyName("payment_method")]
    public string PaymentMethod { get; set; } = "cash";

    [Column("bill_image_url")]
    [JsonPropertyName("bill_image_url")]
    public string? BillImageUrl { get; set; }

    [Column("notes")]
    [JsonPropertyName("notes")]
    public string? Notes { get; set; }

    [Column("total_amount")]
    [JsonPropertyName("total_amount")]
    public decimal TotalAmount { get; set; }

    [Column("status")]
    [JsonPropertyName("status")]
    public string Status { get; set; } = "verified"; // 'submitted', 'verified', 'flagged'

    [JsonIgnore]
    public string? ClientName { get; set; }

    [JsonIgnore]
    public string? ProjectName { get; set; }

    [JsonIgnore]
    public string? SupervisorName { get; set; }

    [JsonIgnore]
    public ObservableCollection<ExpenseItem> Items { get; set; } = new();
}

[Table("expense_items")]
public class ExpenseItem : BaseModel
{
    [PrimaryKey("id", false)]
    [JsonPropertyName("id")]
    public string Id { get; set; } = Guid.NewGuid().ToString();

    [Column("expense_id")]
    [JsonPropertyName("expense_id")]
    public string ExpenseId { get; set; } = string.Empty;

    [Column("item_name")]
    [JsonPropertyName("item_name")]
    public string ItemName { get; set; } = string.Empty;

    [Column("description")]
    [JsonPropertyName("description")]
    public string? Description { get; set; }

    [Column("quantity")]
    [JsonPropertyName("quantity")]
    public decimal Quantity { get; set; } = 1.0m;

    [Column("unit")]
    [JsonPropertyName("unit")]
    public string Unit { get; set; } = "Bags";

    [Column("unit_price")]
    [JsonPropertyName("unit_price")]
    public decimal UnitPrice { get; set; }

    [Column("line_total")]
    [JsonPropertyName("line_total")]
    public decimal LineTotal => Math.Round(Quantity * UnitPrice, 2);
}

[Table("supervisor_fund_returns")]
public class SupervisorFundReturn : BaseModel
{
    [PrimaryKey("id", false)]
    [JsonPropertyName("id")]
    public string Id { get; set; } = Guid.NewGuid().ToString();

    [Column("return_number")]
    [JsonPropertyName("return_number")]
    public string ReturnNumber { get; set; } = string.Empty;

    [Column("supervisor_id")]
    [JsonPropertyName("supervisor_id")]
    public string SupervisorId { get; set; } = string.Empty;

    [Column("account_id")]
    [JsonPropertyName("account_id")]
    public string? AccountId { get; set; }

    [Column("return_date")]
    [JsonPropertyName("return_date")]
    public string ReturnDate { get; set; } = DateTime.UtcNow.ToString("yyyy-MM-dd");

    [Column("amount")]
    [JsonPropertyName("amount")]
    public decimal Amount { get; set; }

    [Column("payment_method")]
    [JsonPropertyName("payment_method")]
    public string PaymentMethod { get; set; } = "bank_transfer";

    [Column("reference_number")]
    [JsonPropertyName("reference_number")]
    public string? ReferenceNumber { get; set; }

    [Column("notes")]
    [JsonPropertyName("notes")]
    public string? Notes { get; set; }

    [JsonIgnore]
    public string SupervisorName { get; set; } = string.Empty;

    [JsonIgnore]
    public string? DestinationAccountName { get; set; }
}

[Table("fund_adjustments")]
public class FundAdjustment : BaseModel
{
    [PrimaryKey("id", false)]
    [JsonPropertyName("id")]
    public string Id { get; set; } = Guid.NewGuid().ToString();

    [Column("supervisor_id")]
    [JsonPropertyName("supervisor_id")]
    public string SupervisorId { get; set; } = string.Empty;

    [Column("adjustment_type")]
    [JsonPropertyName("adjustment_type")]
    public string AdjustmentType { get; set; } = "Increase"; // 'Increase' (+), 'Decrease' (-)

    [Column("amount")]
    [JsonPropertyName("amount")]
    public decimal Amount { get; set; }

    [Column("adjustment_date")]
    [JsonPropertyName("adjustment_date")]
    public string AdjustmentDate { get; set; } = DateTime.UtcNow.ToString("yyyy-MM-dd");

    [Column("reason")]
    [JsonPropertyName("reason")]
    public string Reason { get; set; } = string.Empty;

    [JsonIgnore]
    public string SupervisorName { get; set; } = string.Empty;

    [JsonIgnore]
    public decimal EffectiveAmount => AdjustmentType == "Increase" ? Amount : -Amount;
}

[Table("project_cost_records")]
public class ProjectCostRecord : BaseModel
{
    [PrimaryKey("id", false)]
    [JsonPropertyName("id")]
    public string Id { get; set; } = Guid.NewGuid().ToString();

    [Column("project_id")]
    [JsonPropertyName("project_id")]
    public string ProjectId { get; set; } = string.Empty;

    [Column("category")]
    [JsonPropertyName("category")]
    public string Category { get; set; } = "Construction"; // 'Construction', 'Planning', 'Designing', 'Additional'

    [Column("estimated_amount")]
    [JsonPropertyName("estimated_amount")]
    public decimal EstimatedAmount { get; set; }

    [Column("actual_amount")]
    [JsonPropertyName("actual_amount")]
    public decimal ActualAmount { get; set; }

    [Column("notes")]
    [JsonPropertyName("notes")]
    public string? Notes { get; set; }

    [JsonIgnore]
    public string ProjectName { get; set; } = string.Empty;

    [JsonIgnore]
    public decimal Variance => EstimatedAmount - ActualAmount;
}

[Table("audit_logs")]
public class AuditLog : BaseModel
{
    [PrimaryKey("id", false)]
    [JsonPropertyName("id")]
    public string Id { get; set; } = Guid.NewGuid().ToString();

    [Column("table_name")]
    [JsonPropertyName("table_name")]
    public new string TableName { get; set; } = string.Empty;

    [Column("record_id")]
    [JsonPropertyName("record_id")]
    public string RecordId { get; set; } = string.Empty;

    [Column("action")]
    [JsonPropertyName("action")]
    public string Action { get; set; } = string.Empty;

    [Column("actor_email")]
    [JsonPropertyName("actor_email")]
    public string ActorEmail { get; set; } = "admin@buildtrack.in";

    [Column("details")]
    [JsonPropertyName("details")]
    public string? Details { get; set; }

    [Column("timestamp")]
    [JsonPropertyName("timestamp")]
    public DateTime Timestamp { get; set; } = DateTime.UtcNow;
}

public class CompanySettings
{
    public string CompanyName { get; set; } = "BuildTrack Infra Constructions Ltd.";
    public string Tagline { get; set; } = "Manage Projects. Track Every Rupee.";
    public string Address { get; set; } = "Level 4, Skyline Plaza, MG Road, Bengaluru, Karnataka, 560001";
    public string Phone { get; set; } = "+91 80 4920 1800";
    public string Email { get; set; } = "contact@buildtrack.in";
    public string Website { get; set; } = "https://buildtrack.in";
    public string Currency { get; set; } = "INR (₹)";
    public decimal DefaultProfitPercentage { get; set; } = 15.0m;
}

public class SupervisorFundSummary
{
    public string SupervisorId { get; set; } = string.Empty;
    public string SupervisorName { get; set; } = string.Empty;
    public string EmployeeCode { get; set; } = string.Empty;
    public decimal TotalTransfers { get; set; }
    public decimal TotalExpenses { get; set; }
    public decimal TotalReturns { get; set; }
    public decimal TotalAdjustments { get; set; }

    // Supervisor outstanding balance = Funds received − Expenses accounted for − Cash returned + Applicable adjustments
    public decimal CurrentBalance => (TotalTransfers - TotalExpenses - TotalReturns + TotalAdjustments);
    public bool IsNegative => CurrentBalance < 0;
}

public class DashboardMetrics
{
    public int TotalClients { get; set; }
    public int TotalProjects { get; set; }
    public int ActiveProjects { get; set; }
    public int CompletedProjects { get; set; }
    public decimal TotalConstructionCost { get; set; }
    public decimal CalculatedCompanyProfit { get; set; }
    public decimal TotalPaymentsReceived { get; set; }
    public decimal TotalProjectExpenses { get; set; }
    public decimal CashAccountBalance { get; set; }
    public decimal BankAccountBalance { get; set; }
    public decimal TotalCompanyCashBalance => CashAccountBalance + BankAccountBalance;
    public decimal OutstandingSupervisorFunds { get; set; }
}

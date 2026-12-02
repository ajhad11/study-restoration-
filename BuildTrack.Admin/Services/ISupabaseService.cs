using BuildTrack.Admin.Models;

namespace BuildTrack.Admin.Services;

public interface ISupabaseService
{
    bool IsConnected { get; }
    Task InitializeAsync();

    // Clients
    Task<List<Client>> GetClientsAsync(bool includeArchived = false);
    Task<Client> AddClientAsync(Client client);
    Task UpdateClientAsync(Client client);
    Task ArchiveClientAsync(string clientId, bool archive);

    // Projects
    Task<List<Project>> GetProjectsAsync(bool includeArchived = false);
    Task<Project> AddProjectAsync(Project project, List<string>? assignedSupervisorIds = null);
    Task UpdateProjectAsync(Project project, List<string>? assignedSupervisorIds = null);
    Task ArchiveProjectAsync(string projectId, bool archive);

    // Supervisors
    Task<List<Profile>> GetSupervisorsAsync();
    Task<Profile> AddSupervisorAsync(Profile supervisor);
    Task UpdateSupervisorAsync(Profile supervisor);

    // Supervisor Assignments
    Task<List<SupervisorProject>> GetSupervisorAssignmentsAsync();
    Task AssignSupervisorToProjectAsync(string projectId, string supervisorId);
    Task RemoveSupervisorFromProjectAsync(string projectId, string supervisorId);

    // Company Accounts
    Task<List<CompanyAccount>> GetCompanyAccountsAsync();
    Task<CompanyAccount> AddCompanyAccountAsync(CompanyAccount account);
    Task UpdateCompanyAccountAsync(CompanyAccount account);

    // Client Payments
    Task<List<ClientPayment>> GetClientPaymentsAsync(string? clientId = null, string? projectId = null);
    Task<ClientPayment> AddClientPaymentAsync(ClientPayment payment);

    // Supervisor Fund Transfers
    Task<List<SupervisorFundTransfer>> GetSupervisorFundTransfersAsync(string? supervisorId = null);
    Task<SupervisorFundTransfer> AddSupervisorFundTransferAsync(SupervisorFundTransfer transfer);

    // Expenses & Purchases
    Task<List<Expense>> GetExpensesAsync(string? projectId = null, string? supervisorId = null);
    Task<Expense> AddExpenseAsync(Expense expense);
    Task UpdateExpenseStatusAsync(string expenseId, string status);

    // Fund Returns & Adjustments
    Task<List<SupervisorFundReturn>> GetSupervisorFundReturnsAsync(string? supervisorId = null);
    Task<SupervisorFundReturn> AddSupervisorFundReturnAsync(SupervisorFundReturn fundReturn);

    Task<List<FundAdjustment>> GetFundAdjustmentsAsync(string? supervisorId = null);
    Task<FundAdjustment> AddFundAdjustmentAsync(FundAdjustment adjustment);

    // Project Cost Management
    Task<List<ProjectCostRecord>> GetProjectCostRecordsAsync(string? projectId = null);
    Task<ProjectCostRecord> AddProjectCostRecordAsync(ProjectCostRecord record);

    // Audit Logs & Settings
    Task<List<AuditLog>> GetAuditLogsAsync();
    Task LogAuditAsync(string tableName, string recordId, string action, string? details = null);

    Task<CompanySettings> GetCompanySettingsAsync();
    Task SaveCompanySettingsAsync(CompanySettings settings);

    // Dashboard & Fund Summaries
    Task<DashboardMetrics> GetDashboardMetricsAsync();
    Task<List<SupervisorFundSummary>> GetSupervisorFundSummariesAsync();
}

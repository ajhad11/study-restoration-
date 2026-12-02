using System.Collections.ObjectModel;
using BuildTrack.Admin.Core.Config;
using BuildTrack.Admin.Models;

namespace BuildTrack.Admin.Services;

public class SupabaseService : ISupabaseService
{
    private Supabase.Client? _supabaseClient;
    public bool IsConnected { get; private set; }

    // Fallback/In-memory persistent store
    private readonly List<Profile> _supervisors = new();
    private readonly List<Client> _clients = new();
    private readonly List<Project> _projects = new();
    private readonly List<SupervisorProject> _supervisorProjects = new();
    private readonly List<CompanyAccount> _accounts = new();
    private readonly List<ClientPayment> _payments = new();
    private readonly List<SupervisorFundTransfer> _transfers = new();
    private readonly List<Expense> _expenses = new();
    private readonly List<SupervisorFundReturn> _returns = new();
    private readonly List<FundAdjustment> _adjustments = new();
    private readonly List<ProjectCostRecord> _costRecords = new();
    private readonly List<AuditLog> _auditLogs = new();
    private CompanySettings _settings = new();

    public SupabaseService()
    {
        SeedLocalData();
    }

    public async Task InitializeAsync()
    {
        SupabaseConfig.Load();
        if (SupabaseConfig.IsConfigured)
        {
            try
            {
                var options = new Supabase.SupabaseOptions
                {
                    AutoRefreshToken = true
                };

                _supabaseClient = new Supabase.Client(SupabaseConfig.Url, SupabaseConfig.AnonKey, options);
                await _supabaseClient.InitializeAsync();
                IsConnected = true;
                await LogAuditAsync("system", "init", "CONNECT", "Connected to Supabase PostgreSQL cloud backend");
            }
            catch
            {
                IsConnected = false;
            }
        }
    }

    private void SeedLocalData()
    {
        // Supervisors
        _supervisors.Add(new Profile
        {
            Id = "b0000000-0000-0000-0000-000000000001",
            FullName = "Vikas Patel",
            Email = "supervisor1@buildtrack.in",
            Phone = "+91 9876500002",
            Role = "supervisor",
            EmployeeCode = "BT-SUP-001",
            IsActive = true
        });

        _supervisors.Add(new Profile
        {
            Id = "b0000000-0000-0000-0000-000000000002",
            FullName = "Arjun Verma",
            Email = "supervisor2@buildtrack.in",
            Phone = "+91 9876500003",
            Role = "supervisor",
            EmployeeCode = "BT-SUP-002",
            IsActive = true
        });

        _supervisors.Add(new Profile
        {
            Id = "b0000000-0000-0000-0000-000000000003",
            FullName = "Suresh Menon",
            Email = "supervisor3@buildtrack.in",
            Phone = "+91 9876500004",
            Role = "supervisor",
            EmployeeCode = "BT-SUP-003",
            IsActive = true
        });

        // Clients
        _clients.Add(new Client
        {
            Id = "c0000000-0000-0000-0000-000000000001",
            Name = "Dr. Rajan Nair",
            Phone = "+91 9876543210",
            Email = "rajan.nair@example.com",
            Address = "Plot 42, Riverview Enclave, Kadavanthra, Kochi, Kerala",
            Notes = "Residential luxury villa client"
        });

        _clients.Add(new Client
        {
            Id = "c0000000-0000-0000-0000-000000000002",
            Name = "Greenfield Developers Pvt Ltd",
            Phone = "+91 9845012345",
            Email = "contact@greenfield.in",
            Address = "Level 2, Commercial Boulevard, Indiranagar, Bengaluru, Karnataka",
            Notes = "Commercial retail plaza developer"
        });

        _clients.Add(new Client
        {
            Id = "c0000000-0000-0000-0000-000000000003",
            Name = "Ananya Rao",
            Phone = "+91 9712345678",
            Email = "ananya.rao@example.com",
            Address = "Road No 10, Jubilee Hills, Hyderabad, Telangana",
            Notes = "Modern duplex residence client"
        });

        // Projects
        _projects.Add(new Project
        {
            Id = "d0000000-0000-0000-0000-000000000001",
            Name = "Nair Residence Villa",
            ClientId = "c0000000-0000-0000-0000-000000000001",
            ClientName = "Dr. Rajan Nair",
            SiteAddress = "Plot 42, Riverview Enclave, Kochi",
            StartDate = "2026-01-10",
            ExpectedCompletionDate = "2026-11-30",
            Status = "in_progress",
            AgreedConstructionCost = 1000000.00m, // ₹10,00,000 -> 15% target profit = ₹1,50,000
            CompanyProfitPercentage = 15.0m,
            PlanningDesigningCharges = 50000.00m,
            OtherCharges = 15000.00m,
            Notes = "3500 sq ft G+1 premium residential build",
            AssignedSupervisorIds = new List<string> { "b0000000-0000-0000-0000-000000000001" },
            AssignedSupervisorNames = "Vikas Patel"
        });

        _projects.Add(new Project
        {
            Id = "d0000000-0000-0000-0000-000000000002",
            Name = "Greenfield Commercial Plaza",
            ClientId = "c0000000-0000-0000-0000-000000000002",
            ClientName = "Greenfield Developers Pvt Ltd",
            SiteAddress = "Main Road, Whitefield, Bengaluru",
            StartDate = "2026-02-01",
            ExpectedCompletionDate = "2027-04-15",
            Status = "in_progress",
            AgreedConstructionCost = 4500000.00m,
            CompanyProfitPercentage = 15.0m,
            PlanningDesigningCharges = 200000.00m,
            OtherCharges = 50000.00m,
            Notes = "Commercial retail complex",
            AssignedSupervisorIds = new List<string> { "b0000000-0000-0000-0000-000000000001" },
            AssignedSupervisorNames = "Vikas Patel"
        });

        _projects.Add(new Project
        {
            Id = "d0000000-0000-0000-0000-000000000003",
            Name = "Rao Modern Duplex",
            ClientId = "c0000000-0000-0000-0000-000000000003",
            ClientName = "Ananya Rao",
            SiteAddress = "Road No 10, Jubilee Hills, Hyderabad",
            StartDate = "2026-03-01",
            ExpectedCompletionDate = "2026-12-20",
            Status = "in_progress",
            AgreedConstructionCost = 1800000.00m,
            CompanyProfitPercentage = 15.0m,
            PlanningDesigningCharges = 75000.00m,
            OtherCharges = 20000.00m,
            Notes = "Architectural residence",
            AssignedSupervisorIds = new List<string> { "b0000000-0000-0000-0000-000000000002" },
            AssignedSupervisorNames = "Arjun Verma"
        });

        // Supervisor Projects
        _supervisorProjects.Add(new SupervisorProject
        {
            ProjectId = "d0000000-0000-0000-0000-000000000001",
            ProjectName = "Nair Residence Villa",
            SupervisorId = "b0000000-0000-0000-0000-000000000001",
            SupervisorName = "Vikas Patel"
        });

        _supervisorProjects.Add(new SupervisorProject
        {
            ProjectId = "d0000000-0000-0000-0000-000000000002",
            ProjectName = "Greenfield Commercial Plaza",
            SupervisorId = "b0000000-0000-0000-0000-000000000001",
            SupervisorName = "Vikas Patel"
        });

        _supervisorProjects.Add(new SupervisorProject
        {
            ProjectId = "d0000000-0000-0000-0000-000000000003",
            ProjectName = "Rao Modern Duplex",
            SupervisorId = "b0000000-0000-0000-0000-000000000002",
            SupervisorName = "Arjun Verma"
        });

        // Company Accounts (Bank & Cash)
        _accounts.Add(new CompanyAccount
        {
            Id = "acc-001",
            AccountName = "HDFC Bank Operating Account",
            AccountType = "bank",
            AccountNumber = "50200019283741",
            BankName = "HDFC Bank (MG Road Branch)",
            OpeningBalance = 1500000.00m,
            CurrentBalance = 2950000.00m,
            Notes = "Primary vendor and client RTGS/NEFT transaction account"
        });

        _accounts.Add(new CompanyAccount
        {
            Id = "acc-002",
            AccountName = "Head Office Petty Cash Chest",
            AccountType = "cash",
            AccountNumber = "CASH-HQ-01",
            BankName = "In-Office Safe",
            OpeningBalance = 200000.00m,
            CurrentBalance = 171500.00m,
            Notes = "Office administration and local disbursements"
        });

        // Client Payments
        _payments.Add(new ClientPayment
        {
            Id = "e0000000-0000-0000-0000-000000000001",
            ReceiptNumber = "RCP-2026-001",
            ClientId = "c0000000-0000-0000-0000-000000000001",
            ClientName = "Dr. Rajan Nair",
            ProjectId = "d0000000-0000-0000-0000-000000000001",
            ProjectName = "Nair Residence Villa",
            AccountId = "acc-001",
            AccountName = "HDFC Bank Operating Account",
            PaymentDate = "2026-01-15",
            Amount = 300000.00m,
            PaymentMethod = "neft",
            ReferenceNumber = "NEFT-SBI-4928174",
            Notes = "Advance payment for foundation work"
        });

        _payments.Add(new ClientPayment
        {
            Id = "e0000000-0000-0000-0000-000000000002",
            ReceiptNumber = "RCP-2026-002",
            ClientId = "c0000000-0000-0000-0000-000000000001",
            ClientName = "Dr. Rajan Nair",
            ProjectId = "d0000000-0000-0000-0000-000000000001",
            ProjectName = "Nair Residence Villa",
            AccountId = "acc-001",
            AccountName = "HDFC Bank Operating Account",
            PaymentDate = "2026-02-20",
            Amount = 200000.00m,
            PaymentMethod = "bank_transfer",
            ReferenceNumber = "HDFC-IMPS-829104",
            Notes = "Second milestone payment for plinth level"
        });

        _payments.Add(new ClientPayment
        {
            Id = "e0000000-0000-0000-0000-000000000003",
            ReceiptNumber = "RCP-2026-003",
            ClientId = "c0000000-0000-0000-0000-000000000002",
            ClientName = "Greenfield Developers Pvt Ltd",
            ProjectId = "d0000000-0000-0000-0000-000000000002",
            ProjectName = "Greenfield Commercial Plaza",
            AccountId = "acc-001",
            AccountName = "HDFC Bank Operating Account",
            PaymentDate = "2026-02-05",
            Amount = 1000000.00m,
            PaymentMethod = "rtgs",
            ReferenceNumber = "ICICI-RTGS-928172",
            Notes = "Initial mobilization advance"
        });

        // Supervisor Fund Transfers (Benchmark: ₹50,000 to Vikas Patel)
        _transfers.Add(new SupervisorFundTransfer
        {
            Id = "f0000000-0000-0000-0000-000000000001",
            TransferNumber = "TRF-2026-001",
            SupervisorId = "b0000000-0000-0000-0000-000000000001",
            SupervisorName = "Vikas Patel",
            AccountId = "acc-001",
            SourceAccountName = "HDFC Bank Operating Account",
            TransferDate = "2026-02-01",
            Amount = 50000.00m,
            PaymentMethod = "upi",
            ReferenceNumber = "UPI-REF-938210492",
            Notes = "Site operational advance for materials & labor"
        });

        // Benchmark Expenses (₹15,000 + ₹10,000 = ₹25,000. Remaining balance = ₹25,000!)
        var exp1 = new Expense
        {
            Id = "ba000000-0000-0000-0000-000000000001",
            ExpenseNumber = "EXP-2026-001",
            ExpenseDate = "2026-02-03",
            ExpenseType = "Construction",
            Category = "Cement & Concrete",
            Description = "Cement for foundation concrete pour",
            ClientId = "c0000000-0000-0000-0000-000000000001",
            ClientName = "Dr. Rajan Nair",
            ProjectId = "d0000000-0000-0000-0000-000000000001",
            ProjectName = "Nair Residence Villa",
            SupervisorId = "b0000000-0000-0000-0000-000000000001",
            SupervisorName = "Vikas Patel",
            PaymentSource = "SupervisorFund",
            SupplierName = "Kerala Builders Depot",
            PaymentMethod = "cash",
            TotalAmount = 15000.00m,
            Status = "verified",
            Notes = "Delivered to Nair Residence Villa site"
        };
        exp1.Items.Add(new ExpenseItem
        {
            ExpenseId = exp1.Id,
            ItemName = "UltraTech 53 Grade Cement",
            Description = "Standard OPC 53 grade cement bags",
            Quantity = 40.0m,
            Unit = "Bags",
            UnitPrice = 375.00m
        });
        _expenses.Add(exp1);

        var exp2 = new Expense
        {
            Id = "ba000000-0000-0000-0000-000000000002",
            ExpenseNumber = "EXP-2026-002",
            ExpenseDate = "2026-02-04",
            ExpenseType = "Construction",
            Category = "Daily Wage Labor & Masons",
            Description = "Masonry & excavation daily labor",
            ClientId = "c0000000-0000-0000-0000-000000000001",
            ClientName = "Dr. Rajan Nair",
            ProjectId = "d0000000-0000-0000-0000-000000000001",
            ProjectName = "Nair Residence Villa",
            SupervisorId = "b0000000-0000-0000-0000-000000000001",
            SupervisorName = "Vikas Patel",
            PaymentSource = "SupervisorFund",
            SupplierName = "Direct Site Labor Team",
            PaymentMethod = "cash",
            TotalAmount = 10000.00m,
            Status = "submitted",
            Notes = "Daily wages paid in cash for foundation trenching"
        };
        exp2.Items.Add(new ExpenseItem
        {
            ExpenseId = exp2.Id,
            ItemName = "Masonry & Excavation Labor (10 masons)",
            Description = "Full day trenching work",
            Quantity = 1.0m,
            Unit = "Lump Sum",
            UnitPrice = 10000.00m
        });
        _expenses.Add(exp2);

        // Project Cost Records
        _costRecords.Add(new ProjectCostRecord
        {
            ProjectId = "d0000000-0000-0000-0000-000000000001",
            ProjectName = "Nair Residence Villa",
            Category = "Construction",
            EstimatedAmount = 1000000.00m,
            ActualAmount = 25000.00m,
            Notes = "Initial civil structure budget"
        });

        _costRecords.Add(new ProjectCostRecord
        {
            ProjectId = "d0000000-0000-0000-0000-000000000001",
            ProjectName = "Nair Residence Villa",
            Category = "Planning",
            EstimatedAmount = 50000.00m,
            ActualAmount = 50000.00m,
            Notes = "Sanctions and architectural blueprints"
        });

        // Audit Logs
        _auditLogs.Add(new AuditLog
        {
            TableName = "supervisor_fund_transfers",
            RecordId = "f0000000-0000-0000-0000-000000000001",
            Action = "TRANSFER",
            ActorEmail = "admin@buildtrack.in",
            Details = "Issued fund advance of ₹50,000.00 to supervisor Vikas Patel",
            Timestamp = DateTime.UtcNow.AddDays(-25)
        });

        _auditLogs.Add(new AuditLog
        {
            TableName = "client_payments",
            RecordId = "e0000000-0000-0000-0000-000000000001",
            Action = "INSERT",
            ActorEmail = "admin@buildtrack.in",
            Details = "Recorded payment receipt of ₹3,00,000.00 from Dr. Rajan Nair",
            Timestamp = DateTime.UtcNow.AddDays(-20)
        });
    }

    // ==========================================
    // CLIENTS
    // ==========================================
    public Task<List<Client>> GetClientsAsync(bool includeArchived = false)
    {
        var result = includeArchived ? _clients : _clients.Where(c => !c.IsArchived).ToList();
        foreach (var c in result)
        {
            c.TotalPaymentsReceived = _payments.Where(p => p.ClientId == c.Id).Sum(p => p.Amount);
            c.TotalProjectsAgreedCost = _projects.Where(p => p.ClientId == c.Id).Sum(p => p.AgreedConstructionCost);
            c.TotalExpenses = _expenses.Where(e => e.ClientId == c.Id && e.Status != "flagged").Sum(e => e.TotalAmount);
        }
        return Task.FromResult(result);
    }

    public Task<Client> AddClientAsync(Client client)
    {
        if (string.IsNullOrWhiteSpace(client.Id)) client.Id = Guid.NewGuid().ToString();
        _clients.Add(client);
        LogAuditAsync("clients", client.Id, "INSERT", $"Added client {client.Name}");
        return Task.FromResult(client);
    }

    public Task UpdateClientAsync(Client client)
    {
        var idx = _clients.FindIndex(c => c.Id == client.Id);
        if (idx != -1) _clients[idx] = client;
        LogAuditAsync("clients", client.Id, "UPDATE", $"Updated client {client.Name}");
        return Task.CompletedTask;
    }

    public Task ArchiveClientAsync(string clientId, bool archive)
    {
        var client = _clients.FirstOrDefault(c => c.Id == clientId);
        if (client != null) client.IsArchived = archive;
        LogAuditAsync("clients", clientId, archive ? "ARCHIVE" : "UNARCHIVE", $"Toggled archive on client {client?.Name}");
        return Task.CompletedTask;
    }

    // ==========================================
    // PROJECTS
    // ==========================================
    public Task<List<Project>> GetProjectsAsync(bool includeArchived = false)
    {
        var result = includeArchived ? _projects : _projects.Where(p => !p.IsArchived).ToList();
        foreach (var p in result)
        {
            var cl = _clients.FirstOrDefault(c => c.Id == p.ClientId);
            if (cl != null) p.ClientName = cl.Name;

            var assignedSups = _supervisorProjects
                .Where(sp => sp.ProjectId == p.Id)
                .Select(sp => sp.SupervisorName)
                .ToList();
            p.AssignedSupervisorNames = string.Join(", ", assignedSups);

            p.TotalPaymentsReceived = _payments.Where(pay => pay.ProjectId == p.Id).Sum(pay => pay.Amount);
            p.TotalConstructionExpenses = _expenses.Where(e => e.ProjectId == p.Id && e.Status != "flagged" && e.ExpenseType == "Construction").Sum(e => e.TotalAmount);
            p.TotalPlanningCosts = _expenses.Where(e => e.ProjectId == p.Id && e.Status != "flagged" && (e.ExpenseType == "Planning" || e.ExpenseType == "Designing")).Sum(e => e.TotalAmount);
        }
        return Task.FromResult(result);
    }

    public Task<Project> AddProjectAsync(Project project, List<string>? assignedSupervisorIds = null)
    {
        if (string.IsNullOrWhiteSpace(project.Id)) project.Id = Guid.NewGuid().ToString();
        var client = _clients.FirstOrDefault(c => c.Id == project.ClientId);
        if (client != null) project.ClientName = client.Name;

        _projects.Add(project);

        if (assignedSupervisorIds != null)
        {
            foreach (var supId in assignedSupervisorIds)
            {
                AssignSupervisorToProjectAsync(project.Id, supId);
            }
        }

        LogAuditAsync("projects", project.Id, "INSERT", $"Created project {project.Name} with agreed cost {project.AgreedConstructionCost:C}");
        return Task.FromResult(project);
    }

    public Task UpdateProjectAsync(Project project, List<string>? assignedSupervisorIds = null)
    {
        var idx = _projects.FindIndex(p => p.Id == project.Id);
        if (idx != -1) _projects[idx] = project;

        if (assignedSupervisorIds != null)
        {
            _supervisorProjects.RemoveAll(sp => sp.ProjectId == project.Id);
            foreach (var supId in assignedSupervisorIds)
            {
                AssignSupervisorToProjectAsync(project.Id, supId);
            }
        }

        LogAuditAsync("projects", project.Id, "UPDATE", $"Updated project {project.Name}");
        return Task.CompletedTask;
    }

    public Task ArchiveProjectAsync(string projectId, bool archive)
    {
        var project = _projects.FirstOrDefault(p => p.Id == projectId);
        if (project != null) project.IsArchived = archive;
        LogAuditAsync("projects", projectId, archive ? "ARCHIVE" : "UNARCHIVE", $"Toggled archive on project {project?.Name}");
        return Task.CompletedTask;
    }

    // ==========================================
    // SUPERVISORS
    // ==========================================
    public Task<List<Profile>> GetSupervisorsAsync()
    {
        return Task.FromResult(_supervisors.Where(s => s.Role == "supervisor").ToList());
    }

    public Task<Profile> AddSupervisorAsync(Profile supervisor)
    {
        if (string.IsNullOrWhiteSpace(supervisor.Id)) supervisor.Id = Guid.NewGuid().ToString();
        supervisor.Role = "supervisor";
        _supervisors.Add(supervisor);
        LogAuditAsync("profiles", supervisor.Id, "INSERT", $"Added supervisor {supervisor.FullName} ({supervisor.EmployeeCode})");
        return Task.FromResult(supervisor);
    }

    public Task UpdateSupervisorAsync(Profile supervisor)
    {
        var idx = _supervisors.FindIndex(s => s.Id == supervisor.Id);
        if (idx != -1) _supervisors[idx] = supervisor;
        LogAuditAsync("profiles", supervisor.Id, "UPDATE", $"Updated supervisor {supervisor.FullName}");
        return Task.CompletedTask;
    }

    // ==========================================
    // SUPERVISOR ASSIGNMENTS
    // ==========================================
    public Task<List<SupervisorProject>> GetSupervisorAssignmentsAsync()
    {
        foreach (var sp in _supervisorProjects)
        {
            var p = _projects.FirstOrDefault(proj => proj.Id == sp.ProjectId);
            if (p != null) sp.ProjectName = p.Name;
            var s = _supervisors.FirstOrDefault(sup => sup.Id == sp.SupervisorId);
            if (s != null) sp.SupervisorName = s.FullName;
        }
        return Task.FromResult(_supervisorProjects.ToList());
    }

    public Task AssignSupervisorToProjectAsync(string projectId, string supervisorId)
    {
        if (!_supervisorProjects.Any(sp => sp.ProjectId == projectId && sp.SupervisorId == supervisorId))
        {
            var p = _projects.FirstOrDefault(proj => proj.Id == projectId);
            var s = _supervisors.FirstOrDefault(sup => sup.Id == supervisorId);
            _supervisorProjects.Add(new SupervisorProject
            {
                ProjectId = projectId,
                ProjectName = p?.Name ?? "Project",
                SupervisorId = supervisorId,
                SupervisorName = s?.FullName ?? "Supervisor"
            });
            LogAuditAsync("project_supervisors", projectId, "ASSIGN", $"Assigned {s?.FullName} to {p?.Name}");
        }
        return Task.CompletedTask;
    }

    public Task RemoveSupervisorFromProjectAsync(string projectId, string supervisorId)
    {
        _supervisorProjects.RemoveAll(sp => sp.ProjectId == projectId && sp.SupervisorId == supervisorId);
        LogAuditAsync("project_supervisors", projectId, "UNASSIGN", $"Unassigned supervisor {supervisorId} from project {projectId}");
        return Task.CompletedTask;
    }

    // ==========================================
    // COMPANY ACCOUNTS
    // ==========================================
    public Task<List<CompanyAccount>> GetCompanyAccountsAsync()
    {
        // Recalculate balances dynamically from transactions
        foreach (var acc in _accounts)
        {
            var paymentsIn = _payments.Where(p => p.AccountId == acc.Id).Sum(p => p.Amount);
            var transfersOut = _transfers.Where(t => t.AccountId == acc.Id).Sum(t => t.Amount);
            var returnsIn = _returns.Where(r => r.AccountId == acc.Id).Sum(r => r.Amount);
            var expensesOut = _expenses.Where(e => e.PaymentSource == "CompanyAccount" && e.AccountId == acc.Id).Sum(e => e.TotalAmount);

            acc.CurrentBalance = acc.OpeningBalance + paymentsIn - transfersOut + returnsIn - expensesOut;
        }
        return Task.FromResult(_accounts.ToList());
    }

    public Task<CompanyAccount> AddCompanyAccountAsync(CompanyAccount account)
    {
        if (string.IsNullOrWhiteSpace(account.Id)) account.Id = Guid.NewGuid().ToString();
        account.CurrentBalance = account.OpeningBalance;
        _accounts.Add(account);
        LogAuditAsync("company_accounts", account.Id, "INSERT", $"Created account {account.AccountName} with opening balance {account.OpeningBalance:C}");
        return Task.FromResult(account);
    }

    public Task UpdateCompanyAccountAsync(CompanyAccount account)
    {
        var idx = _accounts.FindIndex(a => a.Id == account.Id);
        if (idx != -1) _accounts[idx] = account;
        LogAuditAsync("company_accounts", account.Id, "UPDATE", $"Updated account {account.AccountName}");
        return Task.CompletedTask;
    }

    // ==========================================
    // CLIENT PAYMENTS
    // ==========================================
    public Task<List<ClientPayment>> GetClientPaymentsAsync(string? clientId = null, string? projectId = null)
    {
        var query = _payments.AsEnumerable();
        if (!string.IsNullOrWhiteSpace(clientId)) query = query.Where(p => p.ClientId == clientId);
        if (!string.IsNullOrWhiteSpace(projectId)) query = query.Where(p => p.ProjectId == projectId);

        foreach (var pay in query)
        {
            var cl = _clients.FirstOrDefault(c => c.Id == pay.ClientId);
            if (cl != null) pay.ClientName = cl.Name;
            var prj = _projects.FirstOrDefault(p => p.Id == pay.ProjectId);
            if (prj != null) pay.ProjectName = prj.Name;
            var acc = _accounts.FirstOrDefault(a => a.Id == pay.AccountId);
            if (acc != null) pay.AccountName = acc.AccountName;
        }

        return Task.FromResult(query.OrderByDescending(p => p.PaymentDate).ToList());
    }

    public Task<ClientPayment> AddClientPaymentAsync(ClientPayment payment)
    {
        if (string.IsNullOrWhiteSpace(payment.Id)) payment.Id = Guid.NewGuid().ToString();
        if (string.IsNullOrWhiteSpace(payment.ReceiptNumber))
            payment.ReceiptNumber = $"RCP-{DateTime.UtcNow:yyyyMMdd}-{_payments.Count + 1:D3}";

        _payments.Insert(0, payment);
        LogAuditAsync("client_payments", payment.Id, "INSERT", $"Recorded payment receipt of {payment.Amount:C} from client {payment.ClientName}");
        return Task.FromResult(payment);
    }

    // ==========================================
    // SUPERVISOR FUND TRANSFERS
    // ==========================================
    public Task<List<SupervisorFundTransfer>> GetSupervisorFundTransfersAsync(string? supervisorId = null)
    {
        var query = _transfers.AsEnumerable();
        if (!string.IsNullOrWhiteSpace(supervisorId)) query = query.Where(t => t.SupervisorId == supervisorId);

        foreach (var trf in query)
        {
            var s = _supervisors.FirstOrDefault(sup => sup.Id == trf.SupervisorId);
            if (s != null) trf.SupervisorName = s.FullName;
            var acc = _accounts.FirstOrDefault(a => a.Id == trf.AccountId);
            if (acc != null) trf.SourceAccountName = acc.AccountName;
        }

        return Task.FromResult(query.OrderByDescending(t => t.TransferDate).ToList());
    }

    public Task<SupervisorFundTransfer> AddSupervisorFundTransferAsync(SupervisorFundTransfer transfer)
    {
        if (string.IsNullOrWhiteSpace(transfer.Id)) transfer.Id = Guid.NewGuid().ToString();
        if (string.IsNullOrWhiteSpace(transfer.TransferNumber))
            transfer.TransferNumber = $"TRF-{DateTime.UtcNow:yyyyMMdd}-{_transfers.Count + 1:D3}";

        _transfers.Insert(0, transfer);
        LogAuditAsync("supervisor_fund_transfers", transfer.Id, "INSERT", $"Issued fund advance of {transfer.Amount:C} to supervisor {transfer.SupervisorName}");
        return Task.FromResult(transfer);
    }

    // ==========================================
    // EXPENSES & PURCHASES
    // ==========================================
    public Task<List<Expense>> GetExpensesAsync(string? projectId = null, string? supervisorId = null)
    {
        var query = _expenses.AsEnumerable();
        if (!string.IsNullOrWhiteSpace(projectId)) query = query.Where(e => e.ProjectId == projectId);
        if (!string.IsNullOrWhiteSpace(supervisorId)) query = query.Where(e => e.SupervisorId == supervisorId);

        foreach (var exp in query)
        {
            var cl = _clients.FirstOrDefault(c => c.Id == exp.ClientId);
            if (cl != null) exp.ClientName = cl.Name;
            var prj = _projects.FirstOrDefault(p => p.Id == exp.ProjectId);
            if (prj != null) exp.ProjectName = prj.Name;
            var sup = _supervisors.FirstOrDefault(s => s.Id == exp.SupervisorId);
            if (sup != null) exp.SupervisorName = sup.FullName;
        }

        return Task.FromResult(query.OrderByDescending(e => e.ExpenseDate).ToList());
    }

    public Task<Expense> AddExpenseAsync(Expense expense)
    {
        if (string.IsNullOrWhiteSpace(expense.Id)) expense.Id = Guid.NewGuid().ToString();
        if (string.IsNullOrWhiteSpace(expense.ExpenseNumber))
            expense.ExpenseNumber = $"EXP-{DateTime.UtcNow:yyyyMMdd}-{_expenses.Count + 1:D3}";

        if (expense.Items.Count > 0)
        {
            expense.TotalAmount = expense.Items.Sum(i => i.LineTotal);
        }

        _expenses.Insert(0, expense);
        LogAuditAsync("expenses", expense.Id, "INSERT", $"Recorded expense {expense.ExpenseNumber}: {expense.Description} for {expense.TotalAmount:C}");
        return Task.FromResult(expense);
    }

    public Task UpdateExpenseStatusAsync(string expenseId, string status)
    {
        var exp = _expenses.FirstOrDefault(e => e.Id == expenseId);
        if (exp != null) exp.Status = status;
        LogAuditAsync("expenses", expenseId, "UPDATE_STATUS", $"Updated status to {status}");
        return Task.CompletedTask;
    }

    // ==========================================
    // FUND RETURNS & ADJUSTMENTS
    // ==========================================
    public Task<List<SupervisorFundReturn>> GetSupervisorFundReturnsAsync(string? supervisorId = null)
    {
        var query = _returns.AsEnumerable();
        if (!string.IsNullOrWhiteSpace(supervisorId)) query = query.Where(r => r.SupervisorId == supervisorId);

        foreach (var r in query)
        {
            var sup = _supervisors.FirstOrDefault(s => s.Id == r.SupervisorId);
            if (sup != null) r.SupervisorName = sup.FullName;
            var acc = _accounts.FirstOrDefault(a => a.Id == r.AccountId);
            if (acc != null) r.DestinationAccountName = acc.AccountName;
        }

        return Task.FromResult(query.OrderByDescending(r => r.ReturnDate).ToList());
    }

    public Task<SupervisorFundReturn> AddSupervisorFundReturnAsync(SupervisorFundReturn fundReturn)
    {
        if (string.IsNullOrWhiteSpace(fundReturn.Id)) fundReturn.Id = Guid.NewGuid().ToString();
        if (string.IsNullOrWhiteSpace(fundReturn.ReturnNumber))
            fundReturn.ReturnNumber = $"RET-{DateTime.UtcNow:yyyyMMdd}-{_returns.Count + 1:D3}";

        _returns.Insert(0, fundReturn);
        LogAuditAsync("supervisor_fund_returns", fundReturn.Id, "INSERT", $"Supervisor {fundReturn.SupervisorName} returned {fundReturn.Amount:C}");
        return Task.FromResult(fundReturn);
    }

    public Task<List<FundAdjustment>> GetFundAdjustmentsAsync(string? supervisorId = null)
    {
        var query = _adjustments.AsEnumerable();
        if (!string.IsNullOrWhiteSpace(supervisorId)) query = query.Where(a => a.SupervisorId == supervisorId);

        foreach (var adj in query)
        {
            var sup = _supervisors.FirstOrDefault(s => s.Id == adj.SupervisorId);
            if (sup != null) adj.SupervisorName = sup.FullName;
        }

        return Task.FromResult(query.OrderByDescending(a => a.AdjustmentDate).ToList());
    }

    public Task<FundAdjustment> AddFundAdjustmentAsync(FundAdjustment adjustment)
    {
        if (string.IsNullOrWhiteSpace(adjustment.Id)) adjustment.Id = Guid.NewGuid().ToString();
        _adjustments.Insert(0, adjustment);
        LogAuditAsync("fund_adjustments", adjustment.Id, "INSERT", $"Adjusted funds for {adjustment.SupervisorName}: {adjustment.AdjustmentType} {adjustment.Amount:C} ({adjustment.Reason})");
        return Task.FromResult(adjustment);
    }

    // ==========================================
    // PROJECT COST RECORDS
    // ==========================================
    public Task<List<ProjectCostRecord>> GetProjectCostRecordsAsync(string? projectId = null)
    {
        var query = _costRecords.AsEnumerable();
        if (!string.IsNullOrWhiteSpace(projectId)) query = query.Where(c => c.ProjectId == projectId);

        foreach (var cr in query)
        {
            var prj = _projects.FirstOrDefault(p => p.Id == cr.ProjectId);
            if (prj != null) cr.ProjectName = prj.Name;

            // Compute actuals dynamically from matching expenses
            cr.ActualAmount = _expenses
                .Where(e => e.ProjectId == cr.ProjectId && e.Status != "flagged" && e.ExpenseType.Equals(cr.Category, StringComparison.OrdinalIgnoreCase))
                .Sum(e => e.TotalAmount);
        }

        return Task.FromResult(query.ToList());
    }

    public Task<ProjectCostRecord> AddProjectCostRecordAsync(ProjectCostRecord record)
    {
        if (string.IsNullOrWhiteSpace(record.Id)) record.Id = Guid.NewGuid().ToString();
        _costRecords.Add(record);
        LogAuditAsync("project_cost_records", record.Id, "INSERT", $"Added cost estimate of {record.EstimatedAmount:C} for {record.Category}");
        return Task.FromResult(record);
    }

    // ==========================================
    // AUDIT LOGS & SETTINGS
    // ==========================================
    public Task<List<AuditLog>> GetAuditLogsAsync()
    {
        return Task.FromResult(_auditLogs.OrderByDescending(l => l.Timestamp).ToList());
    }

    public Task LogAuditAsync(string tableName, string recordId, string action, string? details = null)
    {
        _auditLogs.Insert(0, new AuditLog
        {
            TableName = tableName,
            RecordId = recordId,
            Action = action,
            Details = details,
            ActorEmail = "admin@buildtrack.in",
            Timestamp = DateTime.UtcNow
        });
        return Task.CompletedTask;
    }

    public Task<CompanySettings> GetCompanySettingsAsync()
    {
        return Task.FromResult(_settings);
    }

    public Task SaveCompanySettingsAsync(CompanySettings settings)
    {
        _settings = settings;
        LogAuditAsync("company_settings", "settings", "UPDATE", $"Updated company settings for {settings.CompanyName}");
        return Task.CompletedTask;
    }

    // ==========================================
    // DASHBOARD & FUND SUMMARIES
    // ==========================================
    public async Task<DashboardMetrics> GetDashboardMetricsAsync()
    {
        var projects = await GetProjectsAsync();
        var accounts = await GetCompanyAccountsAsync();
        var summaries = await GetSupervisorFundSummariesAsync();

        var metrics = new DashboardMetrics
        {
            TotalClients = _clients.Count(c => !c.IsArchived),
            TotalProjects = projects.Count,
            ActiveProjects = projects.Count(p => p.Status == "in_progress" || p.Status == "active"),
            CompletedProjects = projects.Count(p => p.Status == "completed"),
            TotalConstructionCost = projects.Sum(p => p.AgreedConstructionCost),
            CalculatedCompanyProfit = projects.Sum(p => p.CalculatedCompanyProfit),
            TotalPaymentsReceived = _payments.Sum(p => p.Amount),
            TotalProjectExpenses = _expenses.Where(e => e.Status != "flagged").Sum(e => e.TotalAmount),
            CashAccountBalance = accounts.Where(a => a.AccountType == "cash").Sum(a => a.CurrentBalance),
            BankAccountBalance = accounts.Where(a => a.AccountType == "bank").Sum(a => a.CurrentBalance),
            OutstandingSupervisorFunds = summaries.Sum(s => s.CurrentBalance)
        };

        return metrics;
    }

    public Task<List<SupervisorFundSummary>> GetSupervisorFundSummariesAsync()
    {
        var list = new List<SupervisorFundSummary>();
        var supervisors = _supervisors.Where(s => s.Role == "supervisor").ToList();

        foreach (var sup in supervisors)
        {
            var transfers = _transfers.Where(t => t.SupervisorId == sup.Id).Sum(t => t.Amount);
            var expenses = _expenses.Where(e => e.SupervisorId == sup.Id && e.PaymentSource == "SupervisorFund" && e.Status != "flagged").Sum(e => e.TotalAmount);
            var returns = _returns.Where(r => r.SupervisorId == sup.Id).Sum(r => r.Amount);
            var adjustments = _adjustments.Where(a => a.SupervisorId == sup.Id).Sum(a => a.EffectiveAmount);

            list.Add(new SupervisorFundSummary
            {
                SupervisorId = sup.Id,
                SupervisorName = sup.FullName,
                EmployeeCode = sup.EmployeeCode ?? "BT-SUP",
                TotalTransfers = transfers,
                TotalExpenses = expenses,
                TotalReturns = returns,
                TotalAdjustments = adjustments
            });
        }

        return Task.FromResult(list);
    }
}

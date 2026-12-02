using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using BuildTrack.Admin.Models;
using BuildTrack.Admin.Services;

namespace BuildTrack.Admin.ViewModels;

public partial class MainViewModel : BaseViewModel
{
    private readonly ISupabaseService _supabase;
    private readonly IAuthService _auth;

    // ViewModels for all modules
    public DashboardViewModel DashboardVM { get; }
    public ClientsViewModel ClientsVM { get; }
    public ProjectsViewModel ProjectsVM { get; }
    public SupervisorsViewModel SupervisorsVM { get; }
    public SupervisorAssignmentsViewModel AssignmentsVM { get; }
    public CompanyAccountsViewModel AccountsVM { get; }
    public ClientPaymentsViewModel PaymentsVM { get; }
    public SupervisorFundTransfersViewModel TransfersVM { get; }
    public ExpensesViewModel ExpensesVM { get; }
    public FundReturnsViewModel ReturnsVM { get; }
    public FundAdjustmentsViewModel AdjustmentsVM { get; }
    public ProjectCostManagementViewModel CostManagementVM { get; }
    public FinancialReportsViewModel ReportsVM { get; }
    public AuditLogsViewModel AuditLogsVM { get; }
    public CompanySettingsViewModel SettingsVM { get; }
    public LoginViewModel LoginVM { get; }

    [ObservableProperty]
    private bool _isAuthenticated = false;

    [ObservableProperty]
    private BaseViewModel _currentViewModel;

    [ObservableProperty]
    private string _activePageTitle = "Dashboard & Overview";

    [ObservableProperty]
    private string _activeItem = "Dashboard";

    [ObservableProperty]
    private bool _isSidebarCollapsed = false;

    [ObservableProperty]
    private Profile? _currentUser;

    public event Action? LogoutRequested;

    public MainViewModel(ISupabaseService supabase, IAuthService auth)
    {
        _supabase = supabase;
        _auth = auth;

        LoginVM = new LoginViewModel(auth);
        DashboardVM = new DashboardViewModel(supabase);
        ClientsVM = new ClientsViewModel(supabase);
        ProjectsVM = new ProjectsViewModel(supabase);
        SupervisorsVM = new SupervisorsViewModel(supabase);
        AssignmentsVM = new SupervisorAssignmentsViewModel(supabase);
        AccountsVM = new CompanyAccountsViewModel(supabase);
        PaymentsVM = new ClientPaymentsViewModel(supabase);
        TransfersVM = new SupervisorFundTransfersViewModel(supabase);
        ExpensesVM = new ExpensesViewModel(supabase);
        ReturnsVM = new FundReturnsViewModel(supabase);
        AdjustmentsVM = new FundAdjustmentsViewModel(supabase);
        CostManagementVM = new ProjectCostManagementViewModel(supabase);
        ReportsVM = new FinancialReportsViewModel(supabase);
        AuditLogsVM = new AuditLogsViewModel(supabase);
        SettingsVM = new CompanySettingsViewModel(supabase);

        _currentViewModel = DashboardVM;
        CurrentUser = _auth.CurrentUser;
        IsAuthenticated = _auth.IsAuthenticated;

        LoginVM.LoginSucceeded += async () =>
        {
            CurrentUser = _auth.CurrentUser;
            IsAuthenticated = true;
            ActiveItem = "Dashboard";
            ActivePageTitle = "Dashboard & Financial Overview";
            CurrentViewModel = DashboardVM;
            await DashboardVM.LoadAsync();
        };

        LogoutRequested += () =>
        {
            IsAuthenticated = false;
            CurrentUser = null;
        };
    }

    [RelayCommand]
    public override async Task LoadAsync()
    {
        CurrentUser = _auth.CurrentUser;
        await CurrentViewModel.LoadAsync();
    }

    [RelayCommand]
    public void ToggleSidebar()
    {
        IsSidebarCollapsed = !IsSidebarCollapsed;
    }

    [RelayCommand]
    public async Task NavigateAsync(string destination)
    {
        ActiveItem = destination;
        switch (destination)
        {
            case "Dashboard":
                ActivePageTitle = "Dashboard & Financial Overview";
                CurrentViewModel = DashboardVM;
                break;
            case "Clients":
                ActivePageTitle = "Client Directory & Statements";
                CurrentViewModel = ClientsVM;
                break;
            case "Projects":
                ActivePageTitle = "Project Management & Target 15% Profit";
                CurrentViewModel = ProjectsVM;
                break;
            case "Supervisors":
                ActivePageTitle = "Supervisor Management & Fund Balances";
                CurrentViewModel = SupervisorsVM;
                break;
            case "SupervisorAssignments":
                ActivePageTitle = "Supervisor Project Site Assignments";
                CurrentViewModel = AssignmentsVM;
                break;
            case "CompanyAccounts":
                ActivePageTitle = "Company Accounts (Cash & Bank)";
                CurrentViewModel = AccountsVM;
                break;
            case "ClientPayments":
                ActivePageTitle = "Client Payments & Receipts";
                CurrentViewModel = PaymentsVM;
                break;
            case "SupervisorFundTransfers":
                ActivePageTitle = "Supervisor Fund Transfers (Treasury Advances)";
                CurrentViewModel = TransfersVM;
                break;
            case "Expenses":
                ActivePageTitle = "Expenses & Site Purchases";
                CurrentViewModel = ExpensesVM;
                break;
            case "FundReturns":
                ActivePageTitle = "Supervisor Cash Returns";
                CurrentViewModel = ReturnsVM;
                break;
            case "FundAdjustments":
                ActivePageTitle = "Supervisor Fund Adjustments";
                CurrentViewModel = AdjustmentsVM;
                break;
            case "CostManagement":
                ActivePageTitle = "Project Cost Management & Budgeting";
                CurrentViewModel = CostManagementVM;
                break;
            case "Reports":
                ActivePageTitle = "Interactive Financial Reports & CSV Export";
                CurrentViewModel = ReportsVM;
                break;
            case "AuditLogs":
                ActivePageTitle = "System Audit Logs & Security Trails";
                CurrentViewModel = AuditLogsVM;
                break;
            case "Settings":
                ActivePageTitle = "Company Settings & Supabase Configuration";
                CurrentViewModel = SettingsVM;
                break;
            case "Logout":
                await _auth.LogoutAsync();
                LogoutRequested?.Invoke();
                return;
        }

        await CurrentViewModel.LoadAsync();
    }
}

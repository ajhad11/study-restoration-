using System.Collections.ObjectModel;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using BuildTrack.Admin.Models;
using BuildTrack.Admin.Services;

namespace BuildTrack.Admin.ViewModels;

public partial class ProjectsViewModel : BaseViewModel
{
    private readonly ISupabaseService _supabase;
    private List<Project> _allProjects = new();

    [ObservableProperty]
    private ObservableCollection<Project> _projects = new();

    [ObservableProperty]
    private ObservableCollection<Client> _clients = new();

    [ObservableProperty]
    private ObservableCollection<Profile> _supervisors = new();

    [ObservableProperty]
    private Project? _selectedProject;

    [ObservableProperty]
    private string _searchQuery = string.Empty;

    [ObservableProperty]
    private string _selectedStatusFilter = "all";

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
    private string _formClientId = string.Empty;

    [ObservableProperty]
    private string _formSiteAddress = string.Empty;

    [ObservableProperty]
    private string _formStartDate = DateTime.UtcNow.ToString("yyyy-MM-dd");

    [ObservableProperty]
    private string _formExpectedEndDate = DateTime.UtcNow.AddMonths(9).ToString("yyyy-MM-dd");

    [ObservableProperty]
    private string _formStatus = "in_progress";

    [ObservableProperty]
    private decimal _formAgreedCost = 1000000.00m;

    [ObservableProperty]
    private decimal _formProfitPercentage = 15.0m;

    [ObservableProperty]
    private decimal _formPlanningCharges = 0m;

    [ObservableProperty]
    private decimal _formOtherCharges = 0m;

    [ObservableProperty]
    private string _formNotes = string.Empty;

    [ObservableProperty]
    private ObservableCollection<string> _formSelectedSupervisorIds = new();

    // Details tab collections
    [ObservableProperty]
    private ObservableCollection<ClientPayment> _projectPayments = new();

    [ObservableProperty]
    private ObservableCollection<Expense> _projectConstructionExpenses = new();

    [ObservableProperty]
    private ObservableCollection<Expense> _projectPlanningExpenses = new();

    [ObservableProperty]
    private ObservableCollection<Expense> _projectDesigningExpenses = new();

    [ObservableProperty]
    private ObservableCollection<Expense> _projectAdditionalExpenses = new();

    [ObservableProperty]
    private ObservableCollection<ExpenseItem> _projectPurchaseItems = new();

    public ProjectsViewModel(ISupabaseService supabase)
    {
        _supabase = supabase;
    }

    [RelayCommand]
    public override async Task LoadAsync()
    {
        IsLoading = true;
        try
        {
            var clientsList = await _supabase.GetClientsAsync();
            Clients = new ObservableCollection<Client>(clientsList);

            var supList = await _supabase.GetSupervisorsAsync();
            Supervisors = new ObservableCollection<Profile>(supList);

            _allProjects = await _supabase.GetProjectsAsync();
            ApplyFilter();

            if (Projects.Count > 0 && SelectedProject == null)
            {
                SelectedProject = Projects[0];
            }
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Failed to load projects: {ex.Message}";
        }
        finally
        {
            IsLoading = false;
        }
    }

    partial void OnSearchQueryChanged(string value) => ApplyFilter();
    partial void OnSelectedStatusFilterChanged(string value) => ApplyFilter();

    private void ApplyFilter()
    {
        var q = SearchQuery.Trim().ToLowerInvariant();
        var status = SelectedStatusFilter;

        var filtered = _allProjects.AsEnumerable();

        if (status != "all")
        {
            filtered = filtered.Where(p => p.Status.Equals(status, StringComparison.OrdinalIgnoreCase));
        }

        if (!string.IsNullOrWhiteSpace(q))
        {
            filtered = filtered.Where(p => p.Name.ToLowerInvariant().Contains(q) ||
                                           p.ClientName.ToLowerInvariant().Contains(q) ||
                                           (p.SiteAddress?.ToLowerInvariant().Contains(q) ?? false));
        }

        Projects = new ObservableCollection<Project>(filtered.ToList());
    }

    partial void OnSelectedProjectChanged(Project? value)
    {
        if (value != null)
        {
            _ = LoadProjectDetailsAsync(value.Id);
        }
    }

    private async Task LoadProjectDetailsAsync(string projectId)
    {
        var payments = await _supabase.GetClientPaymentsAsync(projectId: projectId);
        ProjectPayments = new ObservableCollection<ClientPayment>(payments);

        var expenses = await _supabase.GetExpensesAsync(projectId: projectId);
        ProjectConstructionExpenses = new ObservableCollection<Expense>(expenses.Where(e => e.ExpenseType == "Construction"));
        ProjectPlanningExpenses = new ObservableCollection<Expense>(expenses.Where(e => e.ExpenseType == "Planning"));
        ProjectDesigningExpenses = new ObservableCollection<Expense>(expenses.Where(e => e.ExpenseType == "Designing"));
        ProjectAdditionalExpenses = new ObservableCollection<Expense>(expenses.Where(e => e.ExpenseType == "Additional" || e.ExpenseType == "General"));

        var allItems = expenses.SelectMany(e => e.Items).ToList();
        ProjectPurchaseItems = new ObservableCollection<ExpenseItem>(allItems);
    }

    [RelayCommand]
    public void OpenAddForm()
    {
        IsEditing = false;
        FormId = Guid.NewGuid().ToString();
        FormName = string.Empty;
        FormClientId = Clients.FirstOrDefault()?.Id ?? string.Empty;
        FormSiteAddress = string.Empty;
        FormStartDate = DateTime.UtcNow.ToString("yyyy-MM-dd");
        FormExpectedEndDate = DateTime.UtcNow.AddMonths(9).ToString("yyyy-MM-dd");
        FormStatus = "in_progress";
        FormAgreedCost = 1000000.00m;
        FormProfitPercentage = 15.0m;
        FormPlanningCharges = 0m;
        FormOtherCharges = 0m;
        FormNotes = string.Empty;
        FormSelectedSupervisorIds.Clear();
        IsFormVisible = true;
    }

    [RelayCommand]
    public void OpenEditForm(Project? proj)
    {
        if (proj == null) return;
        IsEditing = true;
        FormId = proj.Id;
        FormName = proj.Name;
        FormClientId = proj.ClientId;
        FormSiteAddress = proj.SiteAddress ?? string.Empty;
        FormStartDate = proj.StartDate ?? DateTime.UtcNow.ToString("yyyy-MM-dd");
        FormExpectedEndDate = proj.ExpectedCompletionDate ?? DateTime.UtcNow.AddMonths(9).ToString("yyyy-MM-dd");
        FormStatus = proj.Status;
        FormAgreedCost = proj.AgreedConstructionCost;
        FormProfitPercentage = proj.CompanyProfitPercentage;
        FormPlanningCharges = proj.PlanningDesigningCharges;
        FormOtherCharges = proj.OtherCharges;
        FormNotes = proj.Notes ?? string.Empty;
        FormSelectedSupervisorIds = new ObservableCollection<string>(proj.AssignedSupervisorIds);
        IsFormVisible = true;
    }

    [RelayCommand]
    public void CloseForm()
    {
        IsFormVisible = false;
    }

    [RelayCommand]
    public async Task SaveProjectAsync()
    {
        if (string.IsNullOrWhiteSpace(FormName) || string.IsNullOrWhiteSpace(FormClientId))
        {
            ErrorMessage = "Project Name and Client are required.";
            return;
        }

        IsLoading = true;
        try
        {
            var project = new Project
            {
                Id = FormId,
                Name = FormName.Trim(),
                ClientId = FormClientId,
                SiteAddress = string.IsNullOrWhiteSpace(FormSiteAddress) ? null : FormSiteAddress.Trim(),
                StartDate = FormStartDate,
                ExpectedCompletionDate = FormExpectedEndDate,
                Status = FormStatus,
                AgreedConstructionCost = FormAgreedCost,
                CompanyProfitPercentage = FormProfitPercentage,
                PlanningDesigningCharges = FormPlanningCharges,
                OtherCharges = FormOtherCharges,
                Notes = string.IsNullOrWhiteSpace(FormNotes) ? null : FormNotes.Trim()
            };

            if (IsEditing)
            {
                await _supabase.UpdateProjectAsync(project, FormSelectedSupervisorIds.ToList());
                SuccessMessage = "Project updated successfully.";
            }
            else
            {
                await _supabase.AddProjectAsync(project, FormSelectedSupervisorIds.ToList());
                SuccessMessage = "Project created successfully.";
            }

            IsFormVisible = false;
            await LoadAsync();
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Error saving project: {ex.Message}";
        }
        finally
        {
            IsLoading = false;
        }
    }
}

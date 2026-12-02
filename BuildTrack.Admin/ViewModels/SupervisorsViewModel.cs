using System.Collections.ObjectModel;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using BuildTrack.Admin.Models;
using BuildTrack.Admin.Services;

namespace BuildTrack.Admin.ViewModels;

public partial class SupervisorsViewModel : BaseViewModel
{
    private readonly ISupabaseService _supabase;
    private List<Profile> _allSupervisors = new();

    [ObservableProperty]
    private ObservableCollection<Profile> _supervisors = new();

    [ObservableProperty]
    private Profile? _selectedSupervisor;

    [ObservableProperty]
    private SupervisorFundSummary? _selectedSupervisorSummary;

    [ObservableProperty]
    private string _searchQuery = string.Empty;

    // Supervisor Details collections
    [ObservableProperty]
    private ObservableCollection<SupervisorProject> _assignedProjects = new();

    [ObservableProperty]
    private ObservableCollection<SupervisorFundTransfer> _transfersHistory = new();

    [ObservableProperty]
    private ObservableCollection<SupervisorFundReturn> _returnsHistory = new();

    [ObservableProperty]
    private ObservableCollection<Expense> _expensesHistory = new();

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
    private string _formEmail = string.Empty;

    [ObservableProperty]
    private string _formPhone = string.Empty;

    [ObservableProperty]
    private string _formCode = string.Empty;

    [ObservableProperty]
    private bool _formIsActive = true;

    public SupervisorsViewModel(ISupabaseService supabase)
    {
        _supabase = supabase;
    }

    [RelayCommand]
    public override async Task LoadAsync()
    {
        IsLoading = true;
        try
        {
            _allSupervisors = await _supabase.GetSupervisorsAsync();
            ApplyFilter();

            if (Supervisors.Count > 0 && SelectedSupervisor == null)
            {
                SelectedSupervisor = Supervisors[0];
            }
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Failed to load supervisors: {ex.Message}";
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
            ? _allSupervisors
            : _allSupervisors.Where(s => s.FullName.ToLowerInvariant().Contains(q) ||
                                         s.Email.ToLowerInvariant().Contains(q) ||
                                         (s.EmployeeCode?.ToLowerInvariant().Contains(q) ?? false)).ToList();

        Supervisors = new ObservableCollection<Profile>(filtered);
    }

    partial void OnSelectedSupervisorChanged(Profile? value)
    {
        if (value != null)
        {
            _ = LoadSupervisorDetailsAsync(value.Id);
        }
    }

    private async Task LoadSupervisorDetailsAsync(string supervisorId)
    {
        var summaries = await _supabase.GetSupervisorFundSummariesAsync();
        SelectedSupervisorSummary = summaries.FirstOrDefault(s => s.SupervisorId == supervisorId);

        var assignments = await _supabase.GetSupervisorAssignmentsAsync();
        AssignedProjects = new ObservableCollection<SupervisorProject>(assignments.Where(a => a.SupervisorId == supervisorId));

        var transfers = await _supabase.GetSupervisorFundTransfersAsync(supervisorId: supervisorId);
        TransfersHistory = new ObservableCollection<SupervisorFundTransfer>(transfers);

        var returns = await _supabase.GetSupervisorFundReturnsAsync(supervisorId: supervisorId);
        ReturnsHistory = new ObservableCollection<SupervisorFundReturn>(returns);

        var expenses = await _supabase.GetExpensesAsync(supervisorId: supervisorId);
        ExpensesHistory = new ObservableCollection<Expense>(expenses);
    }

    [RelayCommand]
    public void OpenAddForm()
    {
        IsEditing = false;
        FormId = Guid.NewGuid().ToString();
        FormName = string.Empty;
        FormEmail = string.Empty;
        FormPhone = string.Empty;
        FormCode = $"BT-SUP-{_allSupervisors.Count + 1:D3}";
        FormIsActive = true;
        IsFormVisible = true;
    }

    [RelayCommand]
    public void OpenEditForm(Profile? sup)
    {
        if (sup == null) return;
        IsEditing = true;
        FormId = sup.Id;
        FormName = sup.FullName;
        FormEmail = sup.Email;
        FormPhone = sup.Phone ?? string.Empty;
        FormCode = sup.EmployeeCode ?? string.Empty;
        FormIsActive = sup.IsActive;
        IsFormVisible = true;
    }

    [RelayCommand]
    public void CloseForm()
    {
        IsFormVisible = false;
    }

    [RelayCommand]
    public async Task SaveSupervisorAsync()
    {
        if (string.IsNullOrWhiteSpace(FormName) || string.IsNullOrWhiteSpace(FormEmail))
        {
            ErrorMessage = "Full Name and Login Email are required.";
            return;
        }

        IsLoading = true;
        try
        {
            var supervisor = new Profile
            {
                Id = FormId,
                FullName = FormName.Trim(),
                Email = FormEmail.Trim(),
                Phone = string.IsNullOrWhiteSpace(FormPhone) ? null : FormPhone.Trim(),
                EmployeeCode = string.IsNullOrWhiteSpace(FormCode) ? null : FormCode.Trim(),
                Role = "supervisor",
                IsActive = FormIsActive
            };

            if (IsEditing)
            {
                await _supabase.UpdateSupervisorAsync(supervisor);
                SuccessMessage = "Supervisor updated successfully.";
            }
            else
            {
                await _supabase.AddSupervisorAsync(supervisor);
                SuccessMessage = "Supervisor registered successfully.";
            }

            IsFormVisible = false;
            await LoadAsync();
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Error saving supervisor: {ex.Message}";
        }
        finally
        {
            IsLoading = false;
        }
    }
}

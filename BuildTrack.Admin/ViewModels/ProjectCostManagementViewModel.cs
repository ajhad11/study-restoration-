using System.Collections.ObjectModel;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using BuildTrack.Admin.Models;
using BuildTrack.Admin.Services;

namespace BuildTrack.Admin.ViewModels;

public partial class ProjectCostManagementViewModel : BaseViewModel
{
    private readonly ISupabaseService _supabase;

    [ObservableProperty]
    private ObservableCollection<Project> _projects = new();

    [ObservableProperty]
    private Project? _selectedProject;

    [ObservableProperty]
    private ObservableCollection<ProjectCostRecord> _costRecords = new();

    [ObservableProperty]
    private decimal _totalEstimatedCost;

    [ObservableProperty]
    private decimal _totalActualCost;

    [ObservableProperty]
    private decimal _totalVariance;

    // Form fields
    [ObservableProperty]
    private bool _isFormVisible;

    [ObservableProperty]
    private string _formCategory = "Construction";

    [ObservableProperty]
    private decimal _formEstimatedAmount;

    [ObservableProperty]
    private string _formNotes = string.Empty;

    public ProjectCostManagementViewModel(ISupabaseService supabase)
    {
        _supabase = supabase;
    }

    [RelayCommand]
    public override async Task LoadAsync()
    {
        IsLoading = true;
        try
        {
            var pList = await _supabase.GetProjectsAsync();
            Projects = new ObservableCollection<Project>(pList);

            if (Projects.Count > 0 && SelectedProject == null)
            {
                SelectedProject = Projects[0];
            }
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Failed to load cost management: {ex.Message}";
        }
        finally
        {
            IsLoading = false;
        }
    }

    partial void OnSelectedProjectChanged(Project? value)
    {
        if (value != null)
        {
            _ = LoadProjectCostsAsync(value.Id);
        }
    }

    private async Task LoadProjectCostsAsync(string projectId)
    {
        var records = await _supabase.GetProjectCostRecordsAsync(projectId: projectId);
        CostRecords = new ObservableCollection<ProjectCostRecord>(records);

        TotalEstimatedCost = CostRecords.Sum(r => r.EstimatedAmount);
        TotalActualCost = CostRecords.Sum(r => r.ActualAmount);
        TotalVariance = TotalEstimatedCost - TotalActualCost;
    }

    [RelayCommand]
    public void OpenAddForm()
    {
        if (SelectedProject == null)
        {
            ErrorMessage = "Select a project first.";
            return;
        }
        FormCategory = "Construction";
        FormEstimatedAmount = 100000.00m;
        FormNotes = string.Empty;
        IsFormVisible = true;
    }

    [RelayCommand]
    public void CloseForm()
    {
        IsFormVisible = false;
    }

    [RelayCommand]
    public async Task SaveCostRecordAsync()
    {
        if (SelectedProject == null || FormEstimatedAmount <= 0)
        {
            ErrorMessage = "Please select a project and specify a positive estimated amount.";
            return;
        }

        IsLoading = true;
        try
        {
            var rec = new ProjectCostRecord
            {
                Id = Guid.NewGuid().ToString(),
                ProjectId = SelectedProject.Id,
                ProjectName = SelectedProject.Name,
                Category = FormCategory,
                EstimatedAmount = FormEstimatedAmount,
                Notes = string.IsNullOrWhiteSpace(FormNotes) ? null : FormNotes.Trim()
            };

            await _supabase.AddProjectCostRecordAsync(rec);
            SuccessMessage = $"Cost estimate of {rec.EstimatedAmount:C} for {rec.Category} saved.";
            IsFormVisible = false;
            await LoadProjectCostsAsync(SelectedProject.Id);
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Error saving cost estimate: {ex.Message}";
        }
        finally
        {
            IsLoading = false;
        }
    }
}

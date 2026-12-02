using System.Collections.ObjectModel;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using BuildTrack.Admin.Models;
using BuildTrack.Admin.Services;

namespace BuildTrack.Admin.ViewModels;

public partial class SupervisorAssignmentsViewModel : BaseViewModel
{
    private readonly ISupabaseService _supabase;

    [ObservableProperty]
    private ObservableCollection<SupervisorProject> _assignments = new();

    [ObservableProperty]
    private ObservableCollection<Project> _projects = new();

    [ObservableProperty]
    private ObservableCollection<Profile> _supervisors = new();

    [ObservableProperty]
    private string _selectedProjectId = string.Empty;

    [ObservableProperty]
    private string _selectedSupervisorId = string.Empty;

    public SupervisorAssignmentsViewModel(ISupabaseService supabase)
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

            var sList = await _supabase.GetSupervisorsAsync();
            Supervisors = new ObservableCollection<Profile>(sList);

            var aList = await _supabase.GetSupervisorAssignmentsAsync();
            Assignments = new ObservableCollection<SupervisorProject>(aList);

            if (Projects.Count > 0 && string.IsNullOrEmpty(SelectedProjectId))
                SelectedProjectId = Projects[0].Id;
            if (Supervisors.Count > 0 && string.IsNullOrEmpty(SelectedSupervisorId))
                SelectedSupervisorId = Supervisors[0].Id;
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Error loading assignments: {ex.Message}";
        }
        finally
        {
            IsLoading = false;
        }
    }

    [RelayCommand]
    public async Task AssignAsync()
    {
        if (string.IsNullOrEmpty(SelectedProjectId) || string.IsNullOrEmpty(SelectedSupervisorId))
        {
            ErrorMessage = "Please select both Project and Supervisor.";
            return;
        }

        IsLoading = true;
        try
        {
            await _supabase.AssignSupervisorToProjectAsync(SelectedProjectId, SelectedSupervisorId);
            SuccessMessage = "Supervisor assigned to project site.";
            await LoadAsync();
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Assignment failed: {ex.Message}";
        }
        finally
        {
            IsLoading = false;
        }
    }

    [RelayCommand]
    public async Task RemoveAsync(SupervisorProject? assignment)
    {
        if (assignment == null) return;
        IsLoading = true;
        try
        {
            await _supabase.RemoveSupervisorFromProjectAsync(assignment.ProjectId, assignment.SupervisorId);
            SuccessMessage = "Assignment removed.";
            await LoadAsync();
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Failed to remove assignment: {ex.Message}";
        }
        finally
        {
            IsLoading = false;
        }
    }
}

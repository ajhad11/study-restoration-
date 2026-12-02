using CommunityToolkit.Mvvm.ComponentModel;

namespace BuildTrack.Admin.ViewModels;

public abstract partial class BaseViewModel : ObservableObject
{
    [ObservableProperty]
    private bool _isLoading;

    [ObservableProperty]
    private string? _errorMessage;

    [ObservableProperty]
    private string? _successMessage;

    public virtual Task LoadAsync() => Task.CompletedTask;
}

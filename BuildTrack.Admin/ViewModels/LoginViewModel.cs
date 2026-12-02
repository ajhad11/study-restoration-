using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using BuildTrack.Admin.Services;

namespace BuildTrack.Admin.ViewModels;

public partial class LoginViewModel : BaseViewModel
{
    private readonly IAuthService _authService;
    public event Action? LoginSucceeded;

    [ObservableProperty]
    private string _email = "admin@buildtrack.in";

    [ObservableProperty]
    private string _password = "BuildTrack@123";

    public LoginViewModel(IAuthService authService)
    {
        _authService = authService;
    }

    [RelayCommand]
    public async Task LoginAsync()
    {
        ErrorMessage = null;
        if (string.IsNullOrWhiteSpace(Email) || string.IsNullOrWhiteSpace(Password))
        {
            ErrorMessage = "Please enter both Email and Password.";
            return;
        }

        IsLoading = true;
        try
        {
            var success = await _authService.LoginAsync(Email.Trim(), Password);
            if (success)
            {
                LoginSucceeded?.Invoke();
            }
            else
            {
                ErrorMessage = "Invalid credentials. Use admin@buildtrack.in / BuildTrack@123.";
            }
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Login failed: {ex.Message}";
        }
        finally
        {
            IsLoading = false;
        }
    }
}

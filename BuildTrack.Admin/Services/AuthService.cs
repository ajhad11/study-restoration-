using BuildTrack.Admin.Models;

namespace BuildTrack.Admin.Services;

public class AuthService : IAuthService
{
    private readonly ISupabaseService _supabaseService;
    public bool IsAuthenticated { get; private set; } = false;
    public Profile? CurrentUser { get; private set; }

    public AuthService(ISupabaseService supabaseService)
    {
        _supabaseService = supabaseService;
    }

    public async Task<bool> LoginAsync(string email, string password)
    {
        // Admin credentials check
        // Accepts production admin 'admin@buildtrack.in' with default password 'BuildTrack@123'
        if ((email.Equals("admin@buildtrack.in", StringComparison.OrdinalIgnoreCase) ||
             email.Equals("admin@buildtrack.demo", StringComparison.OrdinalIgnoreCase) ||
             email.Equals("admin", StringComparison.OrdinalIgnoreCase)) &&
            (password == "BuildTrack@123" || password == "admin123" || password == "admin"))
        {
            CurrentUser = new Profile
            {
                Id = "a0000000-0000-0000-0000-000000000001",
                FullName = "Ramesh Sharma (Director / Admin)",
                Email = "admin@buildtrack.in",
                Role = "admin",
                EmployeeCode = "BT-ADM-001",
                Phone = "+91 98765 00001",
                IsActive = true
            };
            IsAuthenticated = true;
            await _supabaseService.LogAuditAsync("auth.users", CurrentUser.Id, "LOGIN", $"Admin {CurrentUser.FullName} logged into Windows Admin Dashboard");
            return true;
        }

        return false;
    }

    public async Task LogoutAsync()
    {
        if (CurrentUser != null)
        {
            await _supabaseService.LogAuditAsync("auth.users", CurrentUser.Id, "LOGOUT", $"User {CurrentUser.FullName} logged out");
        }
        CurrentUser = null;
        IsAuthenticated = false;
    }
}

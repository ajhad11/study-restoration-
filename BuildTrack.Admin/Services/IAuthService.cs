using BuildTrack.Admin.Models;

namespace BuildTrack.Admin.Services;

public interface IAuthService
{
    bool IsAuthenticated { get; }
    Profile? CurrentUser { get; }
    Task<bool> LoginAsync(string email, string password);
    Task LogoutAsync();
}

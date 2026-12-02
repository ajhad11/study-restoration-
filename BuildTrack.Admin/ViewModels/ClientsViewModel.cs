using System.Collections.ObjectModel;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using BuildTrack.Admin.Models;
using BuildTrack.Admin.Services;

namespace BuildTrack.Admin.ViewModels;

public partial class ClientsViewModel : BaseViewModel
{
    private readonly ISupabaseService _supabase;
    private List<Client> _allClients = new();

    [ObservableProperty]
    private ObservableCollection<Client> _clients = new();

    [ObservableProperty]
    private Client? _selectedClient;

    [ObservableProperty]
    private string _searchQuery = string.Empty;

    // Form fields
    [ObservableProperty]
    private bool _isEditing;

    [ObservableProperty]
    private string _formId = string.Empty;

    [ObservableProperty]
    private string _formName = string.Empty;

    [ObservableProperty]
    private string _formPhone = string.Empty;

    [ObservableProperty]
    private string _formEmail = string.Empty;

    [ObservableProperty]
    private string _formAddress = string.Empty;

    [ObservableProperty]
    private string _formNotes = string.Empty;

    [ObservableProperty]
    private bool _isFormVisible;

    // Client Details Tab Collections
    [ObservableProperty]
    private ObservableCollection<Project> _clientProjects = new();

    [ObservableProperty]
    private ObservableCollection<ClientPayment> _clientPayments = new();

    [ObservableProperty]
    private ObservableCollection<Expense> _clientExpenses = new();

    public ClientsViewModel(ISupabaseService supabase)
    {
        _supabase = supabase;
    }

    [RelayCommand]
    public override async Task LoadAsync()
    {
        IsLoading = true;
        try
        {
            _allClients = await _supabase.GetClientsAsync();
            ApplyFilter();
            if (Clients.Count > 0 && SelectedClient == null)
            {
                SelectedClient = Clients[0];
            }
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Failed to load clients: {ex.Message}";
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
            ? _allClients
            : _allClients.Where(c => c.Name.ToLowerInvariant().Contains(q) ||
                                     (c.Phone?.ToLowerInvariant().Contains(q) ?? false) ||
                                     (c.Email?.ToLowerInvariant().Contains(q) ?? false)).ToList();

        Clients = new ObservableCollection<Client>(filtered);
    }

    partial void OnSelectedClientChanged(Client? value)
    {
        if (value != null)
        {
            _ = LoadClientDetailsAsync(value.Id);
        }
    }

    private async Task LoadClientDetailsAsync(string clientId)
    {
        var allProjects = await _supabase.GetProjectsAsync();
        ClientProjects = new ObservableCollection<Project>(allProjects.Where(p => p.ClientId == clientId));

        var allPayments = await _supabase.GetClientPaymentsAsync(clientId: clientId);
        ClientPayments = new ObservableCollection<ClientPayment>(allPayments);

        var allExpenses = await _supabase.GetExpensesAsync();
        ClientExpenses = new ObservableCollection<Expense>(allExpenses.Where(e => e.ClientId == clientId));
    }

    [RelayCommand]
    public void OpenAddForm()
    {
        IsEditing = false;
        FormId = Guid.NewGuid().ToString();
        FormName = string.Empty;
        FormPhone = string.Empty;
        FormEmail = string.Empty;
        FormAddress = string.Empty;
        FormNotes = string.Empty;
        IsFormVisible = true;
    }

    [RelayCommand]
    public void OpenEditForm(Client? client)
    {
        if (client == null) return;
        IsEditing = true;
        FormId = client.Id;
        FormName = client.Name;
        FormPhone = client.Phone ?? string.Empty;
        FormEmail = client.Email ?? string.Empty;
        FormAddress = client.Address ?? string.Empty;
        FormNotes = client.Notes ?? string.Empty;
        IsFormVisible = true;
    }

    [RelayCommand]
    public void CloseForm()
    {
        IsFormVisible = false;
    }

    [RelayCommand]
    public async Task SaveClientAsync()
    {
        if (string.IsNullOrWhiteSpace(FormName))
        {
            ErrorMessage = "Client name is required.";
            return;
        }

        IsLoading = true;
        try
        {
            var client = new Client
            {
                Id = FormId,
                Name = FormName.Trim(),
                Phone = string.IsNullOrWhiteSpace(FormPhone) ? null : FormPhone.Trim(),
                Email = string.IsNullOrWhiteSpace(FormEmail) ? null : FormEmail.Trim(),
                Address = string.IsNullOrWhiteSpace(FormAddress) ? null : FormAddress.Trim(),
                Notes = string.IsNullOrWhiteSpace(FormNotes) ? null : FormNotes.Trim()
            };

            if (IsEditing)
            {
                await _supabase.UpdateClientAsync(client);
                SuccessMessage = "Client updated successfully.";
            }
            else
            {
                await _supabase.AddClientAsync(client);
                SuccessMessage = "Client registered successfully.";
            }

            IsFormVisible = false;
            await LoadAsync();
        }
        catch (Exception ex)
        {
            ErrorMessage = $"Error saving client: {ex.Message}";
        }
        finally
        {
            IsLoading = false;
        }
    }
}

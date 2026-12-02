using System.IO;
using System.Text.Json;

namespace BuildTrack.Admin.Core.Config;

public class SupabaseConfig
{
    public static string DefaultUrl { get; set; } = "https://qtlysyvfumvzhajevyot.supabase.co";
    public static string DefaultAnonKey { get; set; } = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InF0bHlzeXZmdW12emhhamV2eW90Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTIzNzM1MzUsImV4cCI6MjEwNzk0OTUzNX0.nZ6o5AWKfqHPohmImtUt6QiHERFb3fFtM2kZts-IMk4";
    public static string StorageBucket { get; set; } = "receipts";

    public static string Url { get; set; } = DefaultUrl;
    public static string AnonKey { get; set; } = DefaultAnonKey;

    public static bool IsConfigured => !string.IsNullOrWhiteSpace(Url) &&
                                       !string.IsNullOrWhiteSpace(AnonKey) &&
                                       Url.StartsWith("http") &&
                                       !Url.Contains("your-project");

    public static void Load()
    {
        try
        {
            const string configPath = "appsettings.json";
            if (File.Exists(configPath))
            {
                var json = File.ReadAllText(configPath);
                using var doc = JsonDocument.Parse(json);
                if (doc.RootElement.TryGetProperty("Supabase", out var supabaseSection))
                {
                    if (supabaseSection.TryGetProperty("Url", out var urlEl))
                    {
                        var urlVal = urlEl.GetString();
                        if (!string.IsNullOrWhiteSpace(urlVal)) Url = urlVal;
                    }
                    if (supabaseSection.TryGetProperty("AnonKey", out var keyEl))
                    {
                        var keyVal = keyEl.GetString();
                        if (!string.IsNullOrWhiteSpace(keyVal)) AnonKey = keyVal;
                    }
                    if (supabaseSection.TryGetProperty("StorageBucket", out var bucketEl))
                    {
                        var bucketVal = bucketEl.GetString();
                        if (!string.IsNullOrWhiteSpace(bucketVal)) StorageBucket = bucketVal;
                    }
                }
            }
        }
        catch
        {
            // Ignore config read error, defaults are in place
        }
    }

    public static void Save(string url, string anonKey)
    {
        Url = url;
        AnonKey = anonKey;
        try
        {
            var configObj = new
            {
                Supabase = new
                {
                    Url = url,
                    AnonKey = anonKey,
                    StorageBucket = StorageBucket
                }
            };
            var json = JsonSerializer.Serialize(configObj, new JsonSerializerOptions { WriteIndented = true });
            File.WriteAllText("appsettings.json", json);
        }
        catch
        {
            // Best effort save
        }
    }
}

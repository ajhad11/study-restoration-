using System;
using System.Reflection;
class Program {
    static void Main() {
        var asm = Assembly.Load("Supabase.Postgrest");
        foreach (var t in asm.GetExportedTypes()) {
            if (t.Name.Contains("Model") || t.Name.Contains("Table") || t.Name.Contains("Column")) {
                Console.WriteLine($"{t.Namespace}.{t.Name}");
            }
        }
    }
}

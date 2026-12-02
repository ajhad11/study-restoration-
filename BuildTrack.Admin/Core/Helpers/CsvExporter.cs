using System.IO;
using System.Text;
using Microsoft.Win32;

namespace BuildTrack.Admin.Core.Helpers;

public static class CsvExporter
{
    public static bool ExportToCsv(string defaultFileName, string headerRow, IEnumerable<string> rows)
    {
        var saveFileDialog = new SaveFileDialog
        {
            FileName = defaultFileName,
            DefaultExt = ".csv",
            Filter = "CSV documents (.csv)|*.csv"
        };

        if (saveFileDialog.ShowDialog() == true)
        {
            var sb = new StringBuilder();
            sb.AppendLine(headerRow);
            foreach (var row in rows)
            {
                sb.AppendLine(row);
            }
            File.WriteAllText(saveFileDialog.FileName, sb.ToString(), Encoding.UTF8);
            return true;
        }
        return false;
    }
}

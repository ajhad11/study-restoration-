using System.Globalization;

namespace BuildTrack.Admin.Core.Helpers;

public static class CurrencyHelper
{
    private static readonly CultureInfo IndiaCulture = new CultureInfo("en-IN");

    public static string FormatInr(decimal amount)
    {
        return string.Format(IndiaCulture, "₹{0:N2}", amount);
    }

    public static string FormatInr(double amount)
    {
        return string.Format(IndiaCulture, "₹{0:N2}", amount);
    }
}

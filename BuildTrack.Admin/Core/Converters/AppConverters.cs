using System.Globalization;
using System.Windows;
using System.Windows.Data;
using System.Windows.Media;
using BuildTrack.Admin.Core.Helpers;

namespace BuildTrack.Admin.Core.Converters;

public class CurrencyConverter : IValueConverter
{
    public object Convert(object? value, Type targetType, object? parameter, CultureInfo culture)
    {
        if (value is decimal dec) return CurrencyHelper.FormatInr(dec);
        if (value is double dbl) return CurrencyHelper.FormatInr(dbl);
        if (value is int i) return CurrencyHelper.FormatInr((decimal)i);
        if (decimal.TryParse(value?.ToString(), out var parsed)) return CurrencyHelper.FormatInr(parsed);
        return "₹0.00";
    }

    public object ConvertBack(object? value, Type targetType, object? parameter, CultureInfo culture) => throw new NotImplementedException();
}

public class BooleanToVisibilityConverter : IValueConverter
{
    public object Convert(object? value, Type targetType, object? parameter, CultureInfo culture)
    {
        return value is true ? Visibility.Visible : Visibility.Collapsed;
    }

    public object ConvertBack(object? value, Type targetType, object? parameter, CultureInfo culture) => throw new NotImplementedException();
}

public class InverseBooleanToVisibilityConverter : IValueConverter
{
    public object Convert(object? value, Type targetType, object? parameter, CultureInfo culture)
    {
        return value is true ? Visibility.Collapsed : Visibility.Visible;
    }

    public object ConvertBack(object? value, Type targetType, object? parameter, CultureInfo culture) => throw new NotImplementedException();
}

public class StatusToColorConverter : IValueConverter
{
    public object Convert(object? value, Type targetType, object? parameter, CultureInfo culture)
    {
        var status = value?.ToString()?.ToLower() ?? "";
        return status switch
        {
            "active" or "in_progress" or "verified" or "paid" => new SolidColorBrush((Color)ColorConverter.ConvertFromString("#22C55E")),
            "completed" => new SolidColorBrush((Color)ColorConverter.ConvertFromString("#1677FF")),
            "on_hold" or "submitted" or "pending" => new SolidColorBrush((Color)ColorConverter.ConvertFromString("#F59E0B")),
            "flagged" or "archived" => new SolidColorBrush((Color)ColorConverter.ConvertFromString("#EF4444")),
            _ => new SolidColorBrush((Color)ColorConverter.ConvertFromString("#6B7280"))
        };
    }

    public object ConvertBack(object? value, Type targetType, object? parameter, CultureInfo culture) => throw new NotImplementedException();
}

public class NullToVisibilityConverter : IValueConverter
{
    public object Convert(object? value, Type targetType, object? parameter, CultureInfo culture)
    {
        return string.IsNullOrWhiteSpace(value?.ToString()) ? Visibility.Collapsed : Visibility.Visible;
    }

    public object ConvertBack(object? value, Type targetType, object? parameter, CultureInfo culture) => throw new NotImplementedException();
}

public class NegativeBalanceBrushConverter : IValueConverter
{
    public object Convert(object? value, Type targetType, object? parameter, CultureInfo culture)
    {
        if (value is decimal val)
        {
            return val < 0
                ? new SolidColorBrush((Color)ColorConverter.ConvertFromString("#EF4444")) // Red if negative
                : new SolidColorBrush((Color)ColorConverter.ConvertFromString("#22C55E")); // Green if positive
        }
        return new SolidColorBrush((Color)ColorConverter.ConvertFromString("#172033"));
    }

    public object ConvertBack(object? value, Type targetType, object? parameter, CultureInfo culture) => throw new NotImplementedException();
}

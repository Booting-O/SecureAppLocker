using System;
using System.Globalization;
using System.IO;
using System.Text.Json;

namespace SecureAppLocker.Core
{
    public static class AppLanguage
    {
        public const string ChineseSimplified = "zh-CN";
        public const string English = "en-US";

        private static string SettingsFilePath => Path.Combine(
            Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
            "SecureAppLocker",
            "settings.json");

        public static string? GetSavedLanguage()
        {
            try
            {
                if (!File.Exists(SettingsFilePath))
                    return null;

                using var doc = JsonDocument.Parse(File.ReadAllText(SettingsFilePath));
                if (doc.RootElement.TryGetProperty("Language", out var language) &&
                    language.ValueKind == JsonValueKind.String)
                {
                    string? value = language.GetString();
                    return string.IsNullOrWhiteSpace(value) ? null : value;
                }
            }
            catch
            {
            }

            return null;
        }

        public static void SaveLanguage(string? language)
        {
            string? directory = Path.GetDirectoryName(SettingsFilePath);
            if (!string.IsNullOrEmpty(directory) && !Directory.Exists(directory))
            {
                Directory.CreateDirectory(directory);
            }

            File.WriteAllText(
                SettingsFilePath,
                JsonSerializer.Serialize(new { Language = language ?? string.Empty }));
        }

        public static string Resolve()
        {
            string? saved = GetSavedLanguage();
            if (saved == ChineseSimplified || saved == English)
                return saved;

            return CultureInfo.CurrentUICulture.Name.StartsWith("zh", StringComparison.OrdinalIgnoreCase)
                ? ChineseSimplified
                : English;
        }
    }
}

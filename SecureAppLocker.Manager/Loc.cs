using Microsoft.Windows.ApplicationModel.Resources;

namespace SecureAppLocker.Manager
{
    internal static class Loc
    {
        private static ResourceLoader? _loader;

        public static string T(string key, string fallback)
        {
            try
            {
                _loader ??= new ResourceLoader();
                string value = _loader.GetString(key);
                return string.IsNullOrEmpty(value) ? fallback : value;
            }
            catch
            {
                return fallback;
            }
        }
    }
}

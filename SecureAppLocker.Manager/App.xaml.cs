using System;
using Microsoft.UI.Xaml;
using Microsoft.Windows.Globalization;
using SecureAppLocker.Core;

namespace SecureAppLocker.Manager
{
	public partial class App : Application
	{
		private MainWindow? _mainWindow;

		public App()
		{
			ApplicationLanguages.PrimaryLanguageOverride = AppLanguage.Resolve();
			this.InitializeComponent();
		}

		protected override void OnLaunched(LaunchActivatedEventArgs args)
		{
			base.OnLaunched(args);

			_mainWindow = new MainWindow();
			_mainWindow.Activate();
		}
	}
}

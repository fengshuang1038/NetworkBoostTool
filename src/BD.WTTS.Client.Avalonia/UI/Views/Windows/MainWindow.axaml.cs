using BD.WTTS.Plugins.Abstractions;
using static BD.WTTS.Startup;

namespace BD.WTTS.UI.Views.Windows;

public sealed partial class MainWindow : ReactiveAppWindow<MainWindowViewModel>
{
    public MainWindow()
    {
        InitializeComponent();
        ClosingBehavior = WindowClosingBehavior.OwnerWindowOnly;
#if WINDOWS
        PropertyChanged += OnWindowActivityChanged;
        SteamConnectService.LargeInventoryReplaced += OnLargeInventoryReplaced;
        Closed += (_, _) =>
        {
            inventoryChecksClosed = true;
            PropertyChanged -= OnWindowActivityChanged;
            SteamConnectService.LargeInventoryReplaced -= OnLargeInventoryReplaced;
            pendingInventoryRelease?.Dispose();
        };
#endif
        if (!AppSplashScreen.IsInitialized)
            SplashScreen = new AppSplashScreen();
        else
            DataContext ??= IViewModelManager.Instance.MainWindow;

#if DEBUG
        if (Design.IsDesignMode)
            Design.SetDataContext(this, IViewModelManager.Instance.MainWindow!);
#endif
    }

#if WINDOWS
    IDisposable? pendingInventoryRelease;
    bool inventoryChecksClosed;

    [StructLayout(LayoutKind.Sequential)]
    struct LastInputInfo
    {
        public uint Size;
        public uint Tick;
    }

    [LibraryImport("user32.dll")]
    private static partial int GetLastInputInfo(ref LastInputInfo info);

    static uint? LastInputTick()
    {
        var input = new LastInputInfo { Size = 2 * sizeof(uint) };
        return GetLastInputInfo(ref input) != 0 ? input.Tick : null;
    }

    void OnLargeInventoryReplaced()
    {
        // The reader finishes on a worker. Sample only the session's last input
        // timestamp at the two ends of a single quiet interval after a large reload.
        Avalonia.Threading.Dispatcher.UIThread.Post(() =>
        {
            if (inventoryChecksClosed)
                return;
            var visible = IsVisible && WindowState != WindowState.Minimized;
            if (!visible || !IsActive)
            {
                // A previous check may have run before a background reload finished.
                if (pendingInventoryRelease == null)
                    ScheduleInventoryRelease(visible);
                return;
            }
            if (LastInputTick() is not { } tick)
                return;
            pendingInventoryRelease?.Dispose();
            ScheduleInventoryRelease(visible: true, inputTick: tick);
        }, Avalonia.Threading.DispatcherPriority.SystemIdle);
    }

    void OnWindowActivityChanged(object? sender, AvaloniaPropertyChangedEventArgs args)
    {
        if (args.Property != IsVisibleProperty && args.Property != WindowStateProperty && args.Property != IsActiveProperty)
            return;

        pendingInventoryRelease?.Dispose();
        pendingInventoryRelease = null;
        var visible = IsVisible && WindowState != WindowState.Minimized;
        if (visible && IsActive)
            return;

        ScheduleInventoryRelease(visible);
    }

    void ScheduleInventoryRelease(bool visible, uint? inputTick = null)
    {
        // A game can take focus while the library stays on another monitor.
        // Focus changes replace the timer. Any new input cancels foreground work.
        var foreground = inputTick.HasValue;
        pendingInventoryRelease = Avalonia.Threading.DispatcherTimer.RunOnce(() =>
        {
            pendingInventoryRelease = null;
            if (foreground != (IsActive && IsVisible && WindowState != WindowState.Minimized) ||
                (foreground && LastInputTick() != inputTick) ||
                App.Instance.ApplicationLifetime is not Avalonia.Controls.ApplicationLifetimes.IClassicDesktopStyleApplicationLifetime desktop ||
                desktop.Windows.Any(window => window != this && window.IsVisible && window.WindowState != WindowState.Minimized))
                return;
            SteamConnectService.ReleaseIdleInventoryMemory(visible, foreground);
        }, SteamConnectService.InventoryCheckDelay(visible, foreground), Avalonia.Threading.DispatcherPriority.SystemIdle);
    }
#endif

    protected override void OnClosing(WindowClosingEventArgs e)
    {
        if (GeneralSettings.TrayIcon.Value &&
            e.CloseReason is WindowCloseReason.WindowClosing or WindowCloseReason.Undefined)
        {
            e.Cancel = true;
            Hide();
        }
        base.OnClosing(e);

        if ((!e.Cancel || !IsVisible) && Steamworks.SteamClient.IsValid)
        {
            Steamworks.SteamFriends.ClearRichPresence();
        }
    }

    internal bool SetStartDefaultPageName()
    {
        if (NavigationService.Instance.CurrnetPage != null)
            return false;

        var mw2 = IViewModelManager.Instance.MainWindow2;
        if (mw2 == null)
            return false;

        // 纯加速模式：启动即进入加速页，不再显示欢迎/首页
        var pageType = mw2.TabItems.OfType<MenuTabItemViewModel>()
            .Select(static x => x.PageType)
            .FirstOrDefault(static x => x != null && x != typeof(SettingsPage));
        INavigationService.Instance.Navigate(pageType ?? typeof(SettingsPage));
        return true;
    }
}

public sealed class AppSplashScreen : IApplicationSplashScreen
{
    public static bool IsInitialized = false;
    readonly object initializationSync = new();
    Task? initializationTask;


    //public WindowViewModel? ViewModel { get; }

    public string? AppName { get; }

    public IImage? AppIcon { get; }

    public object? SplashScreenContent => new SplashScreen();

    int IApplicationSplashScreen.MinimumShowTime =>
#if DEBUG
        1000;
#else
        0;
#endif

    Task IApplicationSplashScreen.RunTasks(CancellationToken token)
    {
        lock (initializationSync)
            return initializationTask ??= RunTasksCore(token);
    }

    Task RunTasksCore(CancellationToken token)
    {
        return Task.Run(
            async () =>
            {
                if (!AppSplashScreen.IsInitialized)
                {
#if STARTUP_WATCH_TRACE || DEBUG
                    WatchTrace.Start();
#endif

                    var s = Instance;
                    if (s.IsMainProcess)
                    {
                        VersionTracking2.Track();
#if STARTUP_WATCH_TRACE || DEBUG
                        WatchTrace.Record("VersionTracking2.Track");
#endif

                        Migrations.Up();
#if STARTUP_WATCH_TRACE || DEBUG
                        WatchTrace.Record("Migrations.Up");
#endif

                        // 仅在主进程中启动 IPC 服务端
                        IPCMainProcessService.Instance.Run();
#if STARTUP_WATCH_TRACE || DEBUG
                        WatchTrace.Record("IPC.StartServer");
#endif
                    }


                    var mainWindow = App.Instance.MainWindow;
                    mainWindow.ThrowIsNull();

#if DEBUG
                    IViewModelManager.Instance.InitViewModels(Array.Empty<TabItemViewModel>(),
                        ImmutableArray.Create<TabItemViewModel>(new MenuTabItemViewModel("Debug")
                        {
                            PageType = typeof(DebugPage),
                            IsResourceGet = false,
                            IconKey = "avares://BD.WTTS.Client.Avalonia/UI/Assets/Icons/bug.ico",
                        }));
#else
                    IViewModelManager.Instance.InitViewModels(Array.Empty<TabItemViewModel>(),
                        ImmutableArray<TabItemViewModel>.Empty);
#endif
                    IViewModelManager.Instance.MainWindow.ThrowIsNull();

                    await Dispatcher.UIThread.InvokeAsync(() =>
                    {
                        mainWindow.DataContext = IViewModelManager.Instance.MainWindow;
                        s.InitSettingSubscribe();
                        if (mainWindow is MainWindow mainWindow1)
                        {
                            mainWindow1.SetStartDefaultPageName();
                        }
                    });
#if STARTUP_WATCH_TRACE || DEBUG
                    WatchTrace.Record("InitMainWindowViewModel");
#endif

#if STARTUP_WATCH_TRACE || DEBUG
                    WatchTrace.Stop();
#endif
                    s.OnStartup();
                    var initialization = IViewModelManager.Instance.MainWindow.Initialize();
                    if (await Task.WhenAny(initialization, Task.Delay(TimeSpan.FromSeconds(3), token)) == initialization)
                    {
                        await initialization;
                    }
                    else
                    {
                        token.ThrowIfCancellationRequested();
                        _ = ObserveInitializationAsync(initialization);
                    }

                    App.Instance.CompositeDisposable.Add(IViewModelManager.Instance.MainWindow);
                    App.Instance.CompositeDisposable.Add(SteamConnectService.Current.Dispose);

                    IsInitialized = true;
                }
            }, cancellationToken: token);
    }

    static async Task ObserveInitializationAsync(Task initialization)
    {
        try
        {
            await initialization;
        }
        catch (Exception ex)
        {
            Log.Error(nameof(AppSplashScreen), ex, "Main window initialization failed after the splash screen closed.");
        }
    }
}

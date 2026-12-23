using Avalonia.Controls;
using FluentAvalonia.UI.Navigation;

namespace BD.WTTS.UI.Views.Pages;

public sealed partial class MainView : ReactiveUserControl<MainWindowViewModel>
{
    public MainView()
    {
        InitializeComponent();

#if DEBUG
        if (Design.IsDesignMode)
            Design.SetDataContext(this, IViewModelManager.Instance.MainWindow!);
#endif
    }

    protected override void OnAttachedToVisualTree(VisualTreeAttachmentEventArgs e)
    {
        base.OnAttachedToVisualTree(e);

        var top = TopLevel.GetTopLevel(this);
        if (top != null)
            AvaloniaToastServiceImpl.Instance.SetSnackbarManager(top);
        NavigationService.Instance.SetFrame(FrameView);
    }

    protected override void OnDetachedFromVisualTree(VisualTreeAttachmentEventArgs e)
    {
        NavigationService.Instance.DetachFrame(FrameView);
        base.OnDetachedFromVisualTree(e);
    }
}

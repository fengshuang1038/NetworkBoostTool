namespace BD.WTTS.UI.Views.Pages;

public partial class AboutPage : ReactiveUserControl<AboutPageViewModel>
{
    public AboutPage()
    {
        InitializeComponent();
        this.SetViewModel<AboutPageViewModel>();
    }
}

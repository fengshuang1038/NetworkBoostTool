using ReactiveUI;

namespace BD.WTTS.UI.ViewModels;

[MP2Obj]
public sealed partial class AboutPageViewModel : TabItemViewModel
{
    protected override bool IsSingleInstance => true;

    public override string Name => Strings.About;

    public const string RepositoryUrl = "https://github.com/BeyondDimension/SteamTools";

    [IgnoreDataMember, MPIgnore, MP2Ignore, N_JsonIgnore, S_JsonIgnore]
    public ICommand OpenRepositoryCommand { get; } = ReactiveCommand.CreateFromTask(async () =>
    {
        await Browser2.OpenAsync(RepositoryUrl);
    });
}

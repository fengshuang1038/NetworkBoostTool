#if WINDOWS
using static BD.WTTS.Services.IJumpListService;

// ReSharper disable once CheckNamespace
namespace BD.WTTS.Services.Implementation;

/// <inheritdoc cref="IJumpListService"/>
internal sealed class JumpListServiceImpl : IJumpListService
{
    ValueTask IJumpListService.AddJumpItemsAsync(IEnumerable<(string title, string applicationPath, string iconResourcePath, string arguments, string description, string customCategory)> items)
    {
        try
        {
            DesktopJumpList.Apply(items);
        }
        catch (Exception ex)
        {
            Log.Error(TAG, ex, "Could not update the desktop Jump List.");
        }

        return default;
    }
}
#endif

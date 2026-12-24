// ReSharper disable once CheckNamespace
namespace BD.WTTS;

partial class Startup // RunSelfProcess
{
    public static Process? RunSelfProcess(string arguments)
    {
        var psi = new ProcessStartInfo
        {
            Arguments = arguments,
#if LINUX
            // 改名遗留：原为 "Steam++.sh"，脚本已更名为 "<产品名>.sh"
            FileName = Path.Combine(AppContext.BaseDirectory, $"{AssemblyInfo.APP_DIRECTORY_NAME}.sh"),
            UseShellExecute = true,
#else
            FileName = Environment.ProcessPath!,
            UseShellExecute = false,
#endif
        };
        var process = Process.Start(psi);
        return process;
    }
}
using System.Reflection;
using BD.WTTS.Services.Implementation;

namespace BD.WTTS.UnitTest;

public sealed class AcceleratorIpcPathTest
{
    [Test]
    public void AllowsOnlyTheMainProgramAndItsAcceleratorInBothDirections()
    {
        // 被测实现按平台区分可执行文件名：
        //   Windows -> "Network Boost Tool.exe" / "Network Boost Tool.Accelerator.exe"
        //   其他平台 -> "Network Boost Tool" / "Network Boost Tool.Accelerator"（无扩展名）
        // 这里必须与实现保持一致，否则在非 Windows 上会因为文件名不匹配而误判为"不允许"。
        var mainName = OperatingSystem.IsWindows() ? "Network Boost Tool.exe" : "Network Boost Tool";
        var acceleratorName = OperatingSystem.IsWindows() ? "Network Boost Tool.Accelerator.exe" : "Network Boost Tool.Accelerator";

        var main = Path.GetFullPath(Path.Combine("test-app", mainName));
        var packaged = Path.Combine(Path.GetDirectoryName(main)!, "modules", "Accelerator", acceleratorName);
        var debug = Path.GetFullPath(Path.Combine("test-project", "bin", acceleratorName));
        var unrelated = Path.GetFullPath(Path.Combine("other", acceleratorName));
        var method = typeof(IPCSubProcessServiceImpl).GetMethod("IsAllowedPeerPath", BindingFlags.Static | BindingFlags.NonPublic);

        Assert.That(method, Is.Not.Null, "The IPC path validator must accept explicit paths for verification.");
        bool Allowed(string local, string peer) => (bool)method!.Invoke(null, new object?[] { local, peer, debug })!;

        Assert.Multiple(() =>
        {
            Assert.That(Allowed(main, main), Is.True);
            Assert.That(Allowed(main, packaged), Is.True);
            Assert.That(Allowed(packaged, main), Is.True);
            Assert.That(Allowed(main, debug), Is.True);
            Assert.That(Allowed(debug, main), Is.True);
            Assert.That(Allowed(main, unrelated), Is.False);
            Assert.That(Allowed(unrelated, main), Is.False);
        });
    }
}

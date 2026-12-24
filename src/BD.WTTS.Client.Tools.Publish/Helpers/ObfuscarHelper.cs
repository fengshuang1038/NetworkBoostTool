namespace BD.WTTS.Client.Tools.Publish.Helpers;

static class ObfuscarHelper
{
    const string configFileName = "Obfuscar.xml";

    const string outputDirName = "Obfuscar";

    /// <summary>
    /// 定位待混淆的 AppHost 可执行文件。
    /// <para>
    /// 原实现硬编码为 "Steam++.exe"，是改名前遗留的错误假设：改名后 AppHost 项目的
    /// AssemblyName 已变为 "Network Boost Tool"，实际产物是 "Network Boost Tool.exe"，
    /// 沿用旧值会导致混淆阶段找不到文件。
    /// </para>
    /// </summary>
    static string ResolveModulePath(string dirPath)
    {
        var expected = Path.Combine(dirPath, $"{AssemblyInfo.APP_DIRECTORY_NAME}.exe");
        if (File.Exists(expected))
        {
            return expected;
        }
        // 兜底：目录内唯一的可执行文件
        var fallback = Directory.Exists(dirPath)
            ? Directory.EnumerateFiles(dirPath, "*.exe").FirstOrDefault()
            : null;
        return fallback ?? expected;
    }

    static void WriteConfig(string dirPath, string modulePath)
    {
        // Obfuscar 3.x 起不再支持 $(...) 形式的变量替换，Module 的文件路径必须是绝对路径，
        // 因此这里的路径全部改为在运行时拼装的绝对路径。
        var outPath = Path.GetFullPath(Path.Combine(dirPath, outputDirName));
        var keyFile = Path.GetFullPath(Path.Combine(ProjectUtils.ProjPath, "WattToolkit.snk"));
        var xml =
$"""
<?xml version='1.0'?>
<Obfuscator>
  <!-- 输入的工作路径，采用如约定的 Windows 下的路径表示法，如以下表示当前工作路径 -->
  <!-- 推荐使用当前工作路径，因为 DLL 的混淆过程，需要找到 DLL 的所有依赖。刚好当前工作路径下，基本都能满足条件 -->
  <!-- Obfuscar 3.x 不支持 $(...) 变量替换，以下路径均为绝对路径 -->
  <Var name="InPath" value="{Path.GetFullPath(dirPath)}" />
  <!-- 混淆之后的输出路径 -->
  <Var name="OutPath" value="{outPath}" />
  <!-- 以下的都是细节的配置，配置如何进行混淆 -->

  <!-- 使用 KeepPublicApi 配置是否保持公开的 API 不进行混淆签名，如公开的类型公开的方法等等，就不进行混淆签名了 -->
  <!-- 语法的写法就是 name 表示某个开关，而 value 表示值 -->
  <!-- 对于大部分的库来说，设置公开的 API 不进行混淆是符合预期的 -->
  <Var name="KeepPublicApi" value="false" />
  <!-- 设置 HidePrivateApi 为 true 表示，对于私有的 API 进行隐藏，隐藏也就是混淆的意思 -->
  <!-- 可以通过后续的配置，设置混淆的方式，例如使用 ABC 字符替换，或者使用不可见的 Unicode 代替 -->
  <Var name="HidePrivateApi" value="true" />
  <!-- 设置 HideStrings 为 true 可以设置是否将使用的字符串进行二次编码 -->
  <!-- 由于进行二次编码，将会稍微伤一点点性能，二次编码需要在运行的时候，调用 Encoding 进行转换为字符串 -->
  <Var name="HideStrings" value="false" />
  <!-- 设置 UseUnicodeNames 为 true 表示使用不可见的 Unicode 字符代替原有的命名，通过此配置，可以让反编译看到的类和命名空间和成员等内容都是不可见的字符 -->
  <Var name="UseUnicodeNames" value="false" />
  <Var name="UseKoreanNames" value="true" />
  <!-- 是否复用命名，设置为 true 的时候，将会复用命名，如在不同的类型里面，对字段进行混淆，那么不同类型的字段可以是重名的 -->
  <!-- 设置为 false 的时候，全局将不会有重复的命名 -->
  <Var name="ReuseNames" value="true" />
  <!-- 配置是否需要重命名字段，默认配置了 HidePrivateApi 为 true 将都会打开重命名字段，因此这个配置的存在只是用来配置为 false 表示不要重命名字段 -->
  <Var name="RenameFields" value="true" />
  <!-- 是否需要重新生成调试信息，生成 PDB 符号文件 -->
  <Var name="RegenerateDebugInfo" value="false" />
  <Var name="OptimizeMethods" value="true" />
  <Var name="SuppressIldasm" value="true" />
  <!-- AppHost 使用 WattToolkit.snk 强名称签名，混淆后需要用同一密钥重新签名 -->
  <Var name="KeyFile" value="{keyFile}" />
  <!-- 需要进行混淆的程序集 -->
  <Module file="{Path.GetFullPath(modulePath)}" />
</Obfuscator>
""";

        File.WriteAllBytes(Path.Combine(dirPath, configFileName), Encoding.UTF8.GetBytes(xml));
    }

    public static void Start(string dirPath)
    {
        var modulePath = ResolveModulePath(dirPath);
        WriteConfig(dirPath, modulePath);

        var cliHome = Environment.GetEnvironmentVariable("DOTNET_CLI_HOME");
        if (string.IsNullOrEmpty(cliHome))
            cliHome = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
        var obfuscar = Path.GetFullPath(Path.Combine(cliHome, ".dotnet", "tools", "obfuscar.console.exe"));
        if (!File.Exists(obfuscar))
            DotNetCLIHelper.StartProcessAndWaitForExit(ProjectUtils.ProjPath, "tool install --global Obfuscar.GlobalTool");

        var psi = new ProcessStartInfo
        {
            FileName = obfuscar,
            UseShellExecute = false,
            Arguments = configFileName,
            WorkingDirectory = dirPath,
        };
        ProcessHelper.StartAndWaitForExit(psi);

        var oldFilePath = modulePath;
        var newFilePath = Path.Combine(dirPath, outputDirName, Path.GetFileName(modulePath));
        if (!File.Exists(newFilePath))
        {
            throw new FileNotFoundException($"混淆后的文件不存在：{newFilePath}");
        }
        File.Delete(oldFilePath);
        File.Move(newFilePath, oldFilePath);
    }
}

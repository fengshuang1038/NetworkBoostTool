#if WINDOWS
using System.Security.Cryptography;

// ReSharper disable once CheckNamespace
namespace BD.WTTS.Services.Implementation;

/// <summary>
/// 基于 DPAPI (ProtectedData) 的数据保护提供者。
/// 用于替代原先的 WinRT <c>Windows.Security.Cryptography.DataProtection</c> 实现，
/// 以便彻底移除 WinRT 投影依赖。
/// </summary>
sealed class WindowsDataProtectionProvider : ILocalDataProtectionProvider.IDataProtectionProvider
{
    public Task<byte[]> ProtectAsync(byte[] data)
        => Task.FromResult(ProtectedData.Protect(data, null, DataProtectionScope.LocalMachine));

    public Task<byte[]> UnprotectAsync(byte[] data)
        => Task.FromResult(ProtectedData.Unprotect(data, null, DataProtectionScope.LocalMachine));
}
#endif

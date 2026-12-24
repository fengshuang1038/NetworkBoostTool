# Network Boost Tool —— 发布包体积优化脚本

用于在 `dotnet publish` 之后对发布产物做裁剪，把 ZIP 体积从 139.2 MB 压到 73.5 MB（累计 -47%）。

## 使用顺序

见 `build_nbt.sh`（仓库根目录），对应步骤：

| 脚本 | 作用 | 节省 |
| --- | --- | --- |
| `merge_reverse_proxy_deps.py` | 把反向代理子进程的依赖合并到程序根目录（子进程不再自带一份 .NET 运行时） | 约 30 MB |
| `strip_diagnostics.py` | 删除仅用于崩溃转储的诊断组件（createdump / mscordaccore / mscordbi） | 约 15 MB |
| `trim_package.py` | 按 `trim_list.txt` 清单裁剪无用程序集（YARP 用不到的 MVC/Blazor/SignalR 等） | 约 30 MB |
| `trim_language_resources.py` | 裁剪非中英文语言资源（卫星资源程序集） | 约 340 KB |

## 裁剪安全性

`trim_list.txt` 中每一项均经过三重验证：

1. 源码零引用（`grep` 全仓无引用）
2. `MetadataLoadContext` 引用闭包检查（无新增断裂）
3. 运行时探针：在真实「主程序 + 反代合并」产物上逐个 `Assembly.LoadFrom` + `GetTypes()`，
   区分致命缺失（`FileNotFoundException` / `FileLoadException`）与可选依赖（`ReflectionTypeLoadException`）

此外，代理链路已做端到端实测：在与裁剪产物程序集集合**完全一致**的运行时上，
跑通与生产同款的 `AddHttpForwarder()` + `IHttpForwarder.SendAsync` + SNI 动态签发叶证书，
5/5 全部通过；同一 harness 在未裁剪的完整运行时上结果完全一致，确认裁剪无回归。

## 明确不裁剪的项及原因

- `System.Private.Xml` 家族 —— `System.Private.DataContractSerialization` 依赖它
- `System.Linq.Expressions` / `System.Data.Common` / `System.Text.RegularExpressions` —— 间接依赖风险
- `Avalonia.Desktop.dll` / `Avalonia.dll` —— 平台后端必需
- `msquic.dll` —— HTTP/3，保守保留
- `av_libglesv2.dll` —— ANGLE，保留避免黑屏
- `dtls_native.so` —— DNS/测速，保留

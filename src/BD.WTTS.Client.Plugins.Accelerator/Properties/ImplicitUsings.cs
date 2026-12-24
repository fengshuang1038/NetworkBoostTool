// C# 10 定义全局 using

#pragma warning disable IDE0079 // 请删除不必要的忽略
#pragma warning disable IDE0005
#pragma warning disable SA1209 // Using alias directives should be placed after other using directives
#pragma warning disable SA1211 // Using alias directives should be ordered alphabetically by alias name

// 上游遗留：曾使用 global using Mobius; 指向旧命名空间。
// 项目已完成 Mobius -> BD.WTTS / BD.Common 的命名空间迁移，该别名不再对应任何真实类型，
// 在非 Windows 目标框架（net11.0）下会直接导致 CS0246 编译失败，故移除。


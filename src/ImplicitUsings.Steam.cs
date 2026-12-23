// C# 10 定义全局 using

#pragma warning disable IDE0079 // 请删除不必要的忽略
#pragma warning disable IDE0005
#pragma warning disable SA1209 // Using alias directives should be placed after other using directives
#pragma warning disable SA1211 // Using alias directives should be ordered alphabetically by alias name

// 二改版：已移除 SteamKit2 依赖，不再全局引入 SteamKit2 命名空间与其类型别名。
global using BD.SteamClient.Services;
global using BD.SteamClient.Enums;
global using BD.SteamClient.Models;
global using SteamUser = BD.SteamClient.Models.SteamUser;
global using SteamApps = BD.SteamClient.Models.SteamApps;

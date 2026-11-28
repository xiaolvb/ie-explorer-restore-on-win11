# 一键恢复：让 Windows 11 上的 Internet Explorer 打开本体，而不是跳转 Edge

在 Windows 11（实测 26H2 / Build 26300）上，直接双击 `iexplore.exe` 会被系统在约 0.3 秒内接管：IE 进程被关闭，导航请求转交给已运行的 Edge 去开标签页。常规"注册表激活"手段实测全部无效。本项目用 IE 自带的 `-Embedding` 入口绕开该检查，得到完整的 IE 本体界面。

## 使用方法

右键 `一键恢复.ps1` → 使用 PowerShell 运行（无需管理员权限）：

```powershell
powershell -ExecutionPolicy Bypass -File .\一键恢复.ps1
```

脚本会做两件事：

1. 登记自定义协议 `HKCU\Software\Classes\iehome`，命令固定为 `iexplore.exe <起始页> -Embedding`
2. 在桌面和开始菜单各写一个 `Internet Explorer.url` 入口，指向 `iehome:open`

之后双击桌面或开始菜单里的 **Internet Explorer**，打开的就是 IE 本体窗口。

## 换起始页

编辑注册表 `HKEY_CURRENT_USER\Software\Classes\iehome\shell\open\command` 的默认值：

```
"C:\Program Files (x86)\Internet Explorer\iexplore.exe" https://www.bing.com/ -Embedding
```

把中间的网址换掉即可，**结尾的 ` -Embedding` 必须保留**，否则又会被转给 Edge。

## 已知瑕疵

首次打开时地址栏末尾会带上 `%20-Embedding`（IE 把启动参数拼进了网址），不影响浏览，在地址栏输入新网址后即恢复干净。

## 为什么不直接"激活"IE（实测记录）

| 尝试的方法 | 结果 |
| --- | --- |
| 直接运行 `iexplore.exe` | IE 进程启动后约 0.3 秒被关闭，导航交给已在运行的 Edge 主进程 |
| 把 `iexplore.exe` 复制到临时目录运行 | 同样被重定向，说明拦截与安装路径无关 |
| `FEATURE_BROWSER_EMULATION\iexplore.exe = 11001` | 无效 |
| HKCU 覆盖 Edge 重定向组件 CLSID `{1FD49718-1D00-4B19-AF5F-070AF6D5D54C}` | 无效 |
| IE 加载项禁用标记 `HKCU\...\Ext\Settings\{CLSID}\Flags = 1` | 无效 |
| 关闭 IE 的"启用浏览器扩展" | 无效 |
| 检查 `iexplore.exe` / `ieframe.dll` / `iertutil.dll` / `ieproxy.dll` 内嵌 `microsoft-edge`、`ie_to_edge` 字符串 | 均为 0 处，重定向不来自这些程序内部 |
| 检查 AppCompat shim、全库检索 `IEToEdge` 配置项 | 无针对 `iexplore.exe` 的 shim，无相关配置值 |
| **`iexplore.exe <网址> -Embedding`** | **成功：得到完整、可见的 IE 本体窗口（窗口类 `IEFrame`）** |

补充：32 位 IE 会从 `HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Explorer\Browser Helper Objects\{1FD49718-…}` 加载 `ie_to_edge_bho.dll`，但禁用它并不能恢复 IE 正常启动，说明拦截发生在更底层。

## 关于 IE 程序文件

IE 不是绿色软件：`iexplore.exe` 依赖系统目录里的 `ieframe.dll`、`iertutil.dll` 等组件，单独拷贝过去也跑不起来；而且它是随 Windows 一起发布的受版权保护的组件，本仓库不再分发。仓库只提供"入口 + 配置"的做法，IE 本体直接使用系统自带的。

## 回滚

```powershell
Remove-Item 'HKCU:\Software\Classes\iehome' -Recurse -Force
Remove-Item (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Internet Explorer.url') -Force
Remove-Item (Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Internet Explorer.url') -Force
```

## 环境

- 系统：Windows 11 家庭版 26H2（Build 26300）
- IE：11.00.26100.1（`C:\Program Files (x86)\Internet Explorer\iexplore.exe`）
- Edge：156.0.4314.42
- 记录日期：2026-11-15

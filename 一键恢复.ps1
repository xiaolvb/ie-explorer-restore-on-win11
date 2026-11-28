# 一键恢复：让 Windows 11 上的 Internet Explorer 打开本体，而不是跳转 Edge
# 免管理员权限。用法：powershell -ExecutionPolicy Bypass -File .\一键恢复.ps1
# 文件必须保存为 UTF-8 with BOM，否则 Windows PowerShell 5.1 会把中文按 GBK 读取导致输出乱码。
# 回滚见 README.md

$ErrorActionPreference = 'Stop'

$exe = Join-Path ${env:ProgramFiles(x86)} 'Internet Explorer\iexplore.exe'
if (-not (Test-Path -LiteralPath $exe)) {
    throw "未找到 Internet Explorer：$exe"
}

$startUrl = 'https://www.bing.com/'

# 1) 登记自定义协议 iehome，命令固定为 iexplore + 网址 + -Embedding
$proto = 'HKCU:\Software\Classes\iehome'
New-Item -Path "$proto\shell\open\command" -Force | Out-Null
Set-ItemProperty  -LiteralPath $proto -Name '(default)' -Value 'URL:IE 本体启动'
New-ItemProperty  -LiteralPath $proto -Name 'URL Protocol' -Value '' -PropertyType String -Force | Out-Null
Set-ItemProperty  -LiteralPath "$proto\shell\open\command" -Name '(default)' `
                  -Value "`"$exe`" $startUrl -Embedding"
Write-Host "已登记协议 iehome: -> $exe $startUrl -Embedding"

# 2) 在桌面和开始菜单各写一个 .url 入口
$content = "[InternetShortcut]`r`nURL=iehome:open`r`nIconFile=$exe`r`nIconIndex=0`r`n"
$targets = @(
    (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Internet Explorer.url'),
    (Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Internet Explorer.url')
)

foreach ($t in $targets) {
    try {
        [IO.File]::WriteAllText($t, $content, (New-Object Text.UTF8Encoding($false)))
        Write-Host "已创建入口：$t"
    } catch {
        Write-Host "写入失败：$t -> $($_.Exception.Message)"
    }
}

Write-Host ''
Write-Host '完成。双击桌面或开始菜单里的 “Internet Explorer” 即可打开 IE 本体。'
Write-Host '提示：首次打开地址栏可能带 %20-Embedding 后缀，不影响使用，重新输入网址即可。'

$ErrorActionPreference='Stop'
[Console]::OutputEncoding=[Text.Encoding]::UTF8
function Get-Sha256([string]$path){
  $sha=[Security.Cryptography.SHA256]::Create()
  try{
    $fs=[IO.File]::OpenRead($path)
    try{ return [BitConverter]::ToString($sha.ComputeHash($fs)).Replace('-','').ToLowerInvariant() }
    finally{ $fs.Dispose() }
  } finally{ $sha.Dispose() }
}
$src=Join-Path $env:CODEX_BUNDLE_DIR 'codex.exe'
$want='69d0b85808aac67e80670ac1ef90f608957f8fb0460ecbb3c88c16d100c39403'
if(!(Test-Path $src)){throw "找不到安装文件: $src"}
$got=(Get-Sha256 $src)
if($got -ne $want){throw "SHA-256 校验失败`n期望: $want`n实际: $got"}
$dir=Join-Path $env:LOCALAPPDATA 'Programs\Codex'
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$dst=Join-Path $dir 'codex.exe'
if(Test-Path $dst){
  if((Get-Sha256 $dst) -ne $want){
    $bak="$dst.bak.$([DateTime]::Now.ToString('yyyyMMdd-HHmmss'))"
    Move-Item -Force $dst $bak
    Write-Host "已备份旧文件: $bak"
  }
}
Copy-Item -Force $src $dst
$p=[Environment]::GetEnvironmentVariable('Path','User')
$need=$dir.TrimEnd('\')
$has=$p -split ';' | Where-Object { $_.TrimEnd('\') -ieq $need }
if(!$has){
  $np=if([string]::IsNullOrEmpty($p)){$dir}else{$p.TrimEnd(';')+';'+$dir}
  [Environment]::SetEnvironmentVariable('Path',$np,'User')
  Write-Host "已加入用户 PATH: $dir"
}else{Write-Host "PATH 中已存在: $dir"}
$wsh=New-Object -ComObject WScript.Shell
$desktop=[Environment]::GetFolderPath('Desktop')
if($desktop -and !(Test-Path $desktop)){New-Item -ItemType Directory -Force -Path $desktop | Out-Null}
$startMenu=Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'

# 检测桌面版（MSIX 包 OpenAI.Codex_*!App）是否已安装，与 codex app 自身的判断逻辑一致
$msix=$false
try{
  $hit=Get-StartApps | Where-Object { $_.AppID -like 'OpenAI.Codex_*!App' } | Select-Object -First 1
  if($hit){$msix=$true}
}catch{$msix=$false}

foreach($lnk in @($desktop,$startMenu)){
  try{
    # 1) CLI/TUI 入口：直接跑 codex.exe，不依赖任何商店组件
    $sc=$wsh.CreateShortcut((Join-Path $lnk 'Codex CLI.lnk'))
    $sc.TargetPath=$dst
    $sc.WorkingDirectory=$dir
    $sc.IconLocation="$dst,0"
    $sc.Description='Codex CLI（终端 TUI）'
    $sc.Save()
    # 2) 桌面版入口：仅在 MSIX 桌面版确实存在时才创建，否则是死链接
    if($msix){
      $sc2=$wsh.CreateShortcut((Join-Path $lnk 'Codex 桌面版.lnk'))
      $sc2.TargetPath=$dst
      $sc2.Arguments='app'
      $sc2.WorkingDirectory=$dir
      $sc2.IconLocation="$dst,0"
      $sc2.Description='Codex 桌面版'
      $sc2.Save()
    }
    Write-Host "已创建快捷方式: $lnk"
  }catch{Write-Host "跳过快捷方式: $lnk"}
}

Write-Host ""
Write-Host "安装完成：$dst"
Write-Host "新开一个终端窗口后可用命令："
Write-Host "  codex            启动终端 TUI"
Write-Host "  codex app        打开桌面版工作区（需已安装 MSIX 桌面版）"
Write-Host "  codex --version  查看版本"
if($msix){
  Write-Host ""
  Write-Host "检测到已安装 Codex 桌面版，已创建「Codex 桌面版」快捷方式。"
}else{
  Write-Host ""
  Write-Host "未检测到 Codex 桌面版（MSIX）。本安装包只提供 CLI/TUI，不含图形界面。"
  Write-Host "如需图形桌面版：https://apps.microsoft.com/detail/9plm9xgg6vks"
  Write-Host "（这是 OpenAI 官方唯一分发渠道，命令行安装：winget install --id 9PLM9XGG6VKS -s msstore）"
}

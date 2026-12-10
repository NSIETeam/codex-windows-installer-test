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
foreach($lnk in @($desktop,(Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'))){
  try{
    $sc=$wsh.CreateShortcut((Join-Path $lnk 'Codex App.lnk'))
    $sc.TargetPath=$dst
    $sc.Arguments='app'
    $sc.WorkingDirectory=$dir
    $sc.IconLocation="$dst,0"
    $sc.Description='Codex 桌面应用'
    $sc.Save()
    Write-Host "已创建快捷方式: $lnk"
  }catch{Write-Host "跳过快捷方式: $lnk"}
}
Write-Host "`n安装完成。重新打开终端后运行: codex app"
Write-Host "也可以直接双击桌面上的 Codex App 快捷方式。"

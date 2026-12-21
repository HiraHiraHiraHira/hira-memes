param(
  [string]$Message = ""
)

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

function Get-RealExt([string]$filePath) {
  $fs = [IO.File]::OpenRead($filePath)
  $buf = New-Object byte[] 12
  $n = $fs.Read($buf, 0, 12)
  $fs.Close()
  if ($n -ge 6 -and $buf[0] -eq 0x47 -and $buf[1] -eq 0x49 -and $buf[2] -eq 0x46) { return ".gif" }
  if ($n -ge 8 -and $buf[0] -eq 0x89 -and $buf[1] -eq 0x50 -and $buf[2] -eq 0x4E -and $buf[3] -eq 0x47) { return ".png" }
  if ($n -ge 3 -and $buf[0] -eq 0xFF -and $buf[1] -eq 0xD8 -and $buf[2] -eq 0xFF) { return ".jpg" }
  if ($n -ge 12 -and $buf[0] -eq 0x52 -and $buf[1] -eq 0x49 -and $buf[2] -eq 0x46 -and $buf[3] -eq 0x46 -and $buf[8] -eq 0x57 -and $buf[9] -eq 0x45 -and $buf[10] -eq 0x42 -and $buf[11] -eq 0x50) { return ".webp" }
  return $null
}

$fixed = 0
$removedDup = 0
$dirs = Get-ChildItem -Directory | Where-Object { $_.Name -notlike ".*" }

foreach ($dir in $dirs) {
  $seen = @{}
  $files = Get-ChildItem -Path $dir.FullName -File | Where-Object { $_.Name -ne ".gitkeep" } | Sort-Object Name
  foreach ($f in $files) {
    $real = Get-RealExt $f.FullName
    if (-not $real) {
      Write-Host "[跳过非图片] $($dir.Name)/$($f.Name)" -ForegroundColor Yellow
      continue
    }

    $hash = (Get-FileHash -Path $f.FullName -Algorithm SHA256).Hash
    if ($seen.ContainsKey($hash)) {
      Write-Host "[删除重复图] $($dir.Name)/$($f.Name) (与 $($seen[$hash]) 内容相同)" -ForegroundColor DarkYellow
      Remove-Item -Path $f.FullName -Force
      $removedDup++
      continue
    }

    $current = $f
    if ($real -ne $f.Extension.ToLower()) {
      $candidate = Join-Path $dir.FullName "$($f.BaseName)$real"
      if (Test-Path $candidate) {
        $candidate = Join-Path $dir.FullName "$($f.BaseName)-$($hash.Substring(0,6))$real"
      }
      Move-Item -Path $f.FullName -Destination $candidate
      $current = Get-Item $candidate
      Write-Host "[修正后缀] $($dir.Name)/$($f.Name) -> $($current.Name)" -ForegroundColor Cyan
      $fixed++
    }
    $seen[$hash] = $current.Name
  }
}

git add -A
$status = git status -s
if (-not $status) {
  Write-Host "没有需要同步的变更。" -ForegroundColor Green
  exit 0
}

Write-Host "`n即将提交以下变更：" -ForegroundColor Green
$status | ForEach-Object { Write-Host "  $_" }

if ([string]::IsNullOrWhiteSpace($Message)) {
  $ts = Get-Date -Format "yyyy-MM-dd HH:mm"
  $Message = "chore(memes): 更新表情包素材 ($ts)"
}

git commit -m $Message
git push origin main
Write-Host "`n同步完成！(修正后缀: $fixed, 清理同目录重复: $removedDup)" -ForegroundColor Green

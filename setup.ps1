$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
  throw 'Flutter belum tersedia di PATH. Jalankan flutter doctor terlebih dahulu.'
}
# Platform Android dan Web dibuat menggunakan Flutter SDK yang terpasang.
if (-not (Test-Path 'android/app/src/main/AndroidManifest.xml') -or -not (Test-Path 'web/index.html')) {
  $temp = Join-Path ([System.IO.Path]::GetTempPath()) ('ppbl12_' + [guid]::NewGuid().ToString('N'))
  try {
    flutter create --no-pub --platforms=android,web --project-name sipustaka_mobile_707012400038 $temp
    if ($LASTEXITCODE -ne 0) { throw 'flutter create gagal' }
    foreach ($item in @('android','web','.metadata','.gitignore')) {
      if (-not (Test-Path $item)) { Copy-Item (Join-Path $temp $item) -Destination $PSScriptRoot -Recurse }
    }
  } finally {
    if (Test-Path $temp) { Remove-Item $temp -Recurse -Force }
  }
}
$manifest = Join-Path $PSScriptRoot 'android/app/src/main/AndroidManifest.xml'
$xml = Get-Content $manifest -Raw
if ($xml -notmatch 'android.permission.INTERNET') {
  $xml = $xml -replace '<application', ('<uses-permission android:name="android.permission.INTERNET" />' + [Environment]::NewLine + '    <application')
}
if ($xml -notmatch 'android:usesCleartextTraffic=') {
  $xml = $xml -replace '<application', '<application android:usesCleartextTraffic="true"'
}
$xml = $xml -replace 'android:label="[^"]*"', 'android:label="SiPustaka"'
[System.IO.File]::WriteAllText($manifest, $xml, [System.Text.UTF8Encoding]::new($false))
flutter pub get
if ($LASTEXITCODE -ne 0) { throw 'flutter pub get gagal' }
Write-Host 'Siap. Jalankan: flutter run -d chrome'

# Builds a ready-to-host copy of the app in the "site" folder.
# Run it from this folder:  .\make-site.ps1
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$out = Join-Path $here "site"
New-Item -ItemType Directory -Force $out | Out-Null

$page = Get-Content (Join-Path $here "index.html") -Raw -Encoding UTF8
$full = "<!doctype html>`n<html lang=`"en`">`n<head>`n<meta name=`"viewport`" content=`"width=device-width,initial-scale=1,viewport-fit=cover`">`n</head>`n<body>`n" + $page + "`n</body>`n</html>`n"
[System.IO.File]::WriteAllText((Join-Path $out "index.html"), $full, (New-Object System.Text.UTF8Encoding $false))

foreach ($f in "words.js", "plurals.js", "verbs.js", "saetze.js", "topics.js", "art.js", "weave.js", "app.js") { Copy-Item (Join-Path $here $f) $out -Force }
Write-Host "Done. Upload the 'site' folder to any static host."

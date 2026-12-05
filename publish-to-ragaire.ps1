# Publishes the app to the ragaire site.
#
#   .\publish-to-ragaire.ps1 -Test                    test page: ragaire.pages.dev/grammatika-test/
#   .\publish-to-ragaire.ps1                          real page: ragaire.pages.dev/grammatika/
#   .\publish-to-ragaire.ps1 -Message "Add A1.2"      your own commit message
#
# Hygiene: build features on their own branch and publish them with -Test.
# The real page only publishes from the main branch, so a test build can never
# overwrite it by accident. The test page keeps its own saved progress.
#
# How it works: builds the app into .\site, then makes a temporary checkout of
# ragaire's main branch (a git worktree), so whatever you're doing in ragaire
# itself (other branches, unsaved files) is never touched. It copies the build
# into that checkout's grammatika\ (or grammatika-test\) folder, commits, pushes
# to main, and deletes the temporary checkout. Cloudflare deploys in about a minute.
param(
  [switch]$Test,
  [string]$Ragaire = "C:\Users\User\ragaire",
  [string]$Message = ""
)
$ErrorActionPreference = "Stop"
# Git prints normal progress to stderr; don't let PowerShell treat that as an error.
# Only a non-zero exit code counts as a failure.
function Invoke-Git {
  $old = $ErrorActionPreference; $ErrorActionPreference = "Continue"
  try { git @args 2>&1 | ForEach-Object { "$_" } } finally { $ErrorActionPreference = $old }
  if ($LASTEXITCODE -ne 0) { throw "git $($args -join ' ') failed" }
}

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$folder = if ($Test) { "grammatika-test" } else { "grammatika" }
$branch = (git -C $here rev-parse --abbrev-ref HEAD).Trim()

if (-not $Test -and $branch -ne "main") {
  throw "The real page only publishes from 'main' (you're on '$branch'). Use -Test to publish this branch to the test page, or merge into main first."
}
if (-not $Message) { $Message = "Update $folder (German trainer) from $branch" }

& (Join-Path $here "make-site.ps1")

$wt = Join-Path $env:TEMP "ragaire-publish"
if (Test-Path $wt) { git -C $Ragaire worktree remove --force $wt 2>$null; Remove-Item -Recurse -Force $wt -ErrorAction SilentlyContinue }
git -C $Ragaire worktree prune

Invoke-Git -C $Ragaire fetch origin main
Invoke-Git -C $Ragaire worktree add --detach $wt origin/main
try {
  $dest = Join-Path $wt $folder
  if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
  Copy-Item (Join-Path $here "site") $dest -Recurse

  Invoke-Git -C $wt add $folder
  git -C $wt diff --cached --quiet
  if ($LASTEXITCODE -eq 0) { Write-Host "Nothing changed since the last publish."; return }

  Invoke-Git -C $wt commit -m $Message
  Invoke-Git -C $wt push origin HEAD:main
  Write-Host "Pushed. Live in about a minute at https://ragaire.pages.dev/$folder/"
}
finally {
  git -C $Ragaire worktree remove --force $wt
}

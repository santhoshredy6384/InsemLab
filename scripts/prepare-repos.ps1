#!/usr/bin/env pwsh
# Prepare upstream repositories locally by cloning or pulling latest
$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $MyInvocation.MyCommand.Definition
Set-Location $root

$repos = @(
    @{url = 'https://github.com/santhoshredy6384/InsemBackend.git'; dir = 'hospital_backend'},
    @{url = 'https://github.com/santhoshredy6384/InsemFrontend.git'; dir = 'hospital_frontend'}
)

foreach ($r in $repos) {
    if (Test-Path $r.dir) {
        Write-Host "Updating $($r.dir)..."
        Push-Location $r.dir
        try {
            & git pull --rebase
        } catch {
            Write-Warning "git pull failed for $($r.dir): $_"
        }
        Pop-Location
    } else {
        Write-Host "Cloning $($r.url) into $($r.dir)..."
        try {
            & git clone $r.url $r.dir
        } catch {
            Write-Warning "git clone failed for $($r.url): $_"
        }
    }
}

Write-Host "Done."

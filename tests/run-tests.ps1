param(
    [string]$MakeNsisPath = '',
    [string]$AnsiPluginDll = '',
    [string]$UnicodePluginDll = '',
    [ValidateSet('ANSI', 'Unicode')]
    [string[]]$Variants = @('ANSI', 'Unicode'),
    [switch]$Destructive
)

$ErrorActionPreference = 'Stop'

$pluginDllName = 'SimpleFC.dll'
$testScriptName = 'SimpleFCTest.nsi'
$buildDirectoryName = 'build'
$cleanupTimeoutSeconds = 15
$cleanupRetryMilliseconds = 500
$allVariants = @(
    @{ Name = 'ANSI';    UnicodeBuild = 0; PluginDll = $AnsiPluginDll;    DefaultPluginDll = 'output\ansi\SimpleFC.dll' },
    @{ Name = 'Unicode'; UnicodeBuild = 1; PluginDll = $UnicodePluginDll; DefaultPluginDll = 'output\unicode\SimpleFC.dll' }
)
$makeNsisRelativePath = 'NSIS\makensis.exe'
$programFilesDirectories = @(${env:ProgramFiles(x86)}, $env:ProgramFiles)

$testsDirectory = $PSScriptRoot
$repositoryRoot = Split-Path $testsDirectory -Parent
$buildDirectory = Join-Path $testsDirectory $buildDirectoryName

function Resolve-MakeNsis {
    if ($MakeNsisPath -ne '') {
        if (-not (Test-Path $MakeNsisPath)) { throw "makensis not found: $MakeNsisPath" }
        return $MakeNsisPath
    }

    $fromPath = Get-Command 'makensis.exe' -ErrorAction SilentlyContinue
    if ($fromPath) { return $fromPath.Source }

    foreach ($directory in $programFilesDirectories) {
        if (-not $directory) { continue }
        $candidate = Join-Path $directory $makeNsisRelativePath
        if (Test-Path $candidate) { return $candidate }
    }

    throw 'makensis.exe not found. Install NSIS 3 or pass -MakeNsisPath.'
}

function Resolve-PluginDll($variant) {
    $path = $variant.PluginDll
    if ($path -eq '') { $path = Join-Path $repositoryRoot $variant.DefaultPluginDll }
    if (-not (Test-Path $path)) { throw "$($variant.Name) plugin not found: $path. Build it with Delphi or pass -$($variant.Name)PluginDll." }
    return (Resolve-Path $path).Path
}

function Remove-PreviousResult($path) {
    $deadline = (Get-Date).AddSeconds($cleanupTimeoutSeconds)
    while (Test-Path $path) {
        try {
            Remove-Item $path -Recurse -Force -ErrorAction Stop
        }
        catch {
            if ((Get-Date) -gt $deadline) { throw "Cannot remove $path because it is still in use. Is a previous test run still active?" }
            Start-Sleep -Milliseconds $cleanupRetryMilliseconds
        }
    }
}

$makeNsis = Resolve-MakeNsis

if (-not (Test-Path $buildDirectory)) { New-Item -ItemType Directory -Path $buildDirectory | Out-Null }

$failedVariants = @()

foreach ($variant in ($allVariants | Where-Object { $Variants -contains $_.Name })) {
    $pluginDll = Resolve-PluginDll $variant
    $pluginDirectory = Join-Path $buildDirectory "plugins-$($variant.Name)"
    $testExe = Join-Path $buildDirectory "SimpleFCTest-$($variant.Name).exe"
    $logFile = Join-Path $buildDirectory "SimpleFCTest-$($variant.Name).log"

    foreach ($previousResult in @($pluginDirectory, $testExe, $logFile)) {
        Remove-PreviousResult $previousResult
    }
    New-Item -ItemType Directory -Path $pluginDirectory | Out-Null
    Copy-Item $pluginDll (Join-Path $pluginDirectory $pluginDllName)

    & $makeNsis /V2 "/DPLUGIN_DIR=$pluginDirectory" "/DUNICODE_BUILD=$($variant.UnicodeBuild)" "/DOUT_FILE=$testExe" (Join-Path $testsDirectory $testScriptName)
    if ($LASTEXITCODE -ne 0) { throw "Building the $($variant.Name) test installer failed." }

    Write-Host ''
    Write-Host "=== $($variant.Name): $pluginDll"

    $arguments = @('/S', "/LOG=`"$logFile`"")
    if ($Destructive) { $arguments += '/DESTRUCTIVE' }

    $process = Start-Process -FilePath $testExe -ArgumentList $arguments -Verb RunAs -Wait -PassThru

    if (Test-Path $logFile) {
        foreach ($line in Get-Content $logFile) {
            if ($line.StartsWith('FAIL')) { Write-Host $line -ForegroundColor Red }
            elseif ($line.StartsWith('SKIP')) { Write-Host $line -ForegroundColor Yellow }
            elseif ($line.StartsWith('SUMMARY')) { Write-Host $line -ForegroundColor Cyan }
            else { Write-Host $line }
        }
    }
    else {
        Write-Host "No log written: $logFile" -ForegroundColor Red
    }

    if ($process.ExitCode -ne 0 -or -not (Test-Path $logFile)) { $failedVariants += $variant.Name }
}

Write-Host ''
if ($failedVariants.Count -gt 0) {
    Write-Host "Tests failed: $($failedVariants -join ', ')" -ForegroundColor Red
    exit 1
}

Write-Host 'All tests passed.' -ForegroundColor Green
exit 0

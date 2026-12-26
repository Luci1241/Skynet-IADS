param(
    [Parameter(Mandatory=$true)]
    [string]$version
)
$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$rootDir = Split-Path -Parent $scriptDir
$srcDir = Join-Path $rootDir "skynet-iads-source"
$outFile = Join-Path $rootDir "demo-missions\skynet-iads-compiled.lua"

$sources = @(
    "$srcDir\skynet-iads-supported-types.lua",
    "$srcDir\highdigitsams\skynet-iads-high-digit-sams-suported-types.lua",
    "$srcDir\sampack_s300\skynet-iads-sampack-s300-suported-types.lua",
    "$srcDir\currenthill\skynet-iads-currenthill-china-suported-types.lua",
    "$srcDir\currenthill\skynet-iads-currenthill-germany-suported-types.lua",
    "$srcDir\currenthill\skynet-iads-currenthill-russia-suported-types.lua",
    "$srcDir\currenthill\skynet-iads-currenthill-uk-suported-types.lua",
    "$srcDir\currenthill\skynet-iads-currenthill-us-suported-types.lua",
    # WP-4 slot: "$srcDir\currenthill\skynet-iads-currenthill-turkey-suported-types.lua",
    "$srcDir\skynet-iads-logger.lua",
    "$srcDir\skynet-iads.lua",
    "$srcDir\skynet-mooose-a2a-dispatcher-connector.lua",
    "$srcDir\skynet-iads-table-delegator.lua",
    "$srcDir\skynet-iads-abstract-dcs-object-wrapper.lua",
    "$srcDir\skynet-iads-abstract-element.lua",
    "$srcDir\skynet-iads-abstract-radar-element.lua",
    "$srcDir\skynet-iads-awacs-radar.lua",
    "$srcDir\skynet-iads-command-center.lua",
    "$srcDir\skynet-iads-contact.lua",
    "$srcDir\skynet-iads-early-warning-radar.lua",
    "$srcDir\skynet-iads-jammer.lua",
    "$srcDir\skynet-iads-sam-search-radar.lua",
    "$srcDir\skynet-iads-sam-site.lua",
    "$srcDir\skynet-iads-sam-tracking-radar.lua",
    "$srcDir\syknet-iads-sam-launcher.lua",
    "$srcDir\skynet-iads-harm-detection.lua"
)

$timestamp = (Get-Date).ToUniversalTime().ToString("dd.MM.yyyy HHmm") + "Z"
$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine("env.info(`"--- SKYNET VERSION: $version | BUILD TIME: $timestamp ---`")")
foreach ($s in $sources) {
    if (-not (Test-Path $s)) {
        throw "Missing Skynet source file: $s"
    }
    [void]$sb.AppendLine([System.IO.File]::ReadAllText($s, [System.Text.Encoding]::UTF8))
}

[System.IO.File]::WriteAllText($outFile, $sb.ToString(), (New-Object System.Text.UTF8Encoding($false)))
Write-Host "Built $outFile ($($sb.Length) chars) for version $version"

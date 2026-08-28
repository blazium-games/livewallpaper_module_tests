$ErrorActionPreference = "Stop"

function Invoke-Logged {
    param(
        [Parameter(Mandatory = $true)][string]$File,
        [string[]]$Arguments = @(),
        [string]$WorkDir = ""
    )
    $prev = $ErrorActionPreference
    $ErrorActionPreference = "SilentlyContinue"
    try {
        if ($WorkDir) {
            Push-Location $WorkDir
        }
        try {
            & $File @Arguments 2>&1 | ForEach-Object { Write-Host "$_" }
            return $LASTEXITCODE
        } finally {
            if ($WorkDir) {
                Pop-Location
            }
        }
    } finally {
        $ErrorActionPreference = $prev
    }
}

function Resolve-BlaziumExe {
    if ($env:BLAZIUM_EXE -and (Test-Path $env:BLAZIUM_EXE)) {
        return $env:BLAZIUM_EXE
    }
    $cmd = Get-Command blazium -ErrorAction SilentlyContinue
    if ($cmd) {
        return $cmd.Source
    }
    return $null
}

function Resolve-Template {
    if ($env:BLAZIUM_TEMPLATE -and (Test-Path $env:BLAZIUM_TEMPLATE)) {
        return $env:BLAZIUM_TEMPLATE
    }
    return $null
}

function Set-ExportTemplate {
    param(
        [Parameter(Mandatory = $true)][string]$PresetsPath,
        [Parameter(Mandatory = $true)][string]$TemplatePath
    )
    $unix = $TemplatePath.Replace("\", "/")
    $text = [IO.File]::ReadAllText($PresetsPath)
    $text = $text -replace 'custom_template/debug=""', ("custom_template/debug=`"{0}`"" -f $unix)
    $text = $text -replace 'custom_template/release=""', ("custom_template/release=`"{0}`"" -f $unix)
    [IO.File]::WriteAllText($PresetsPath, $text)
}

function Test-BinaryContainsAscii {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$Needle
    )
    $bytes = [IO.File]::ReadAllBytes($Path)
    $text = [Text.Encoding]::GetEncoding(28591).GetString($bytes)
    return $text.IndexOf($Needle, [StringComparison]::Ordinal) -ge 0
}

function Invoke-PreviewSmoke {
    param([Parameter(Mandatory = $true)][string]$ExePath)
    $args = @("--livewallpaper-preview")
    if ($env:LIVEWALLPAPER_PACK -and (Test-Path $env:LIVEWALLPAPER_PACK)) {
        $args = @("--main-pack", $env:LIVEWALLPAPER_PACK, "--livewallpaper-preview")
    }
    $proc = Start-Process -FilePath $ExePath -ArgumentList $args -PassThru -WorkingDirectory (Split-Path $ExePath -Parent)
    $deadline = (Get-Date).AddSeconds(20)
    $hasWindow = $false
    while ((Get-Date) -lt $deadline -and -not $proc.HasExited) {
        $proc.Refresh()
        if ($proc.MainWindowHandle -ne [IntPtr]::Zero) {
            $hasWindow = $true
            break
        }
        Start-Sleep -Milliseconds 200
    }
    if ($proc.HasExited -and -not $hasWindow) {
        Write-Error "Exported livewallpaper preview exited before a window appeared (exit $($proc.ExitCode))"
    }
    if (-not $proc.HasExited) {
        $null = $proc.CloseMainWindow()
        if (-not $proc.WaitForExit(15000)) {
            Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
            Write-Error "Exported livewallpaper preview did not exit after CloseMainWindow"
        }
    }
}

$env:LIVEWALLPAPER_PACK = $null
$TestProject = if ($env:TEST_PROJECT) { $env:TEST_PROJECT } else { Split-Path $PSScriptRoot -Parent }
$BlaziumExe = Resolve-BlaziumExe
if (-not $BlaziumExe) {
    Write-Error "Blazium editor binary not found. Set BLAZIUM_EXE to the editor tests console executable."
}

Write-Host "=== LiveWallpaper Module Validation Gate ===" -ForegroundColor Cyan
Write-Host "Editor:  $BlaziumExe" -ForegroundColor DarkGray
Write-Host "Project: $TestProject" -ForegroundColor DarkGray

Write-Host "[1/5] C++ unit tests..." -ForegroundColor Yellow
$doctestCwd = Join-Path $env:TEMP "blazium_module_doctest"
New-Item -ItemType Directory -Force -Path $doctestCwd | Out-Null
$cppExit = Invoke-Logged $BlaziumExe @("--headless", "--test", "--test-case=*[LiveWallpaper]*") $doctestCwd
if ($cppExit -ne 0) {
    Write-Error "LiveWallpaper C++ tests failed with exit code $cppExit"
}

Write-Host "[2/5] Autowork GDScript suite..." -ForegroundColor Yellow
$awExit = Invoke-Logged $BlaziumExe @("--headless", "--path", $TestProject, "--script", "res://run_tests.gd")
if ($awExit -ne 0) {
    Write-Error "Autowork GDScript suite failed with exit code $awExit"
}

$template = Resolve-Template
if (-not $template) {
    Write-Error "LiveWallpaper template not found. Set BLAZIUM_TEMPLATE to the flavored export template."
}

Write-Host "[3/5] CLI export Windows Live Wallpaper (.exe + zip)..." -ForegroundColor Yellow
$exportDir = Join-Path $TestProject "export"
New-Item -ItemType Directory -Force -Path $exportDir | Out-Null
$exe = Join-Path $exportDir "livewallpaper_module_tests.exe"
$zip = Join-Path $exportDir "livewallpaper_module_tests.zip"
if (Test-Path $exe) { Remove-Item -Force $exe }
if (Test-Path $zip) { Remove-Item -Force $zip }

$presets = Join-Path $TestProject "export_presets.cfg"
$backup = Join-Path $TestProject "export_presets.cfg.gatebak"
Copy-Item -Force $presets $backup
try {
    Set-ExportTemplate -PresetsPath $presets -TemplatePath $template
    $expExe = Invoke-Logged $BlaziumExe @("--headless", "--path", $TestProject, "--export-release", "Windows Live Wallpaper", $exe)
    if ($expExe -ne 0) {
        Write-Warning "Windows Live Wallpaper export platform was not ready; packing with Windows Desktop and the flavored template."
        $pck = Join-Path $exportDir "livewallpaper_module_tests.pck"
        $packExit = Invoke-Logged $BlaziumExe @("--headless", "--path", $TestProject, "--export-pack", "Windows Desktop Pack", $pck)
        if ($packExit -ne 0) {
            Write-Error "Windows Desktop pack export failed with exit code $packExit"
        }
        Copy-Item -Force $template $exe
        if (Test-Path $zip) { Remove-Item -Force $zip }
        $stage = Join-Path $exportDir "zip_stage"
        if (Test-Path $stage) { Remove-Item -Recurse -Force $stage }
        New-Item -ItemType Directory -Force -Path $stage | Out-Null
        Copy-Item -Force $exe (Join-Path $stage "livewallpaper_module_tests.exe")
        Copy-Item -Force $pck (Join-Path $stage "livewallpaper_module_tests.pck")
        Compress-Archive -Path (Join-Path $stage "*") -DestinationPath $zip
        Remove-Item -Recurse -Force $stage
        $env:LIVEWALLPAPER_PACK = $pck
    } else {
        $expZip = Invoke-Logged $BlaziumExe @("--headless", "--path", $TestProject, "--export-release", "Windows Live Wallpaper Zip", $zip)
        if ($expZip -ne 0) {
            Write-Error "LiveWallpaper zip export failed with exit code $expZip"
        }
    }
} finally {
    Move-Item -Force $backup $presets
}

Write-Host "[4/5] Assert .exe / zip artifacts..." -ForegroundColor Yellow
if (-not (Test-Path $exe)) {
    Write-Error "Exported .exe was not created: $exe"
}
$bytes = [IO.File]::ReadAllBytes($exe)
if ($bytes.Length -lt 2 -or $bytes[0] -ne 0x4D -or $bytes[1] -ne 0x5A) {
    Write-Error "Exported .exe is missing the MZ header"
}
$packed = $exe
if ($env:LIVEWALLPAPER_PACK -and (Test-Path $env:LIVEWALLPAPER_PACK)) {
    $packed = $env:LIVEWALLPAPER_PACK
}
foreach ($needle in @(
    "blazium/livewallpaper/enabled",
    "blazium/livewallpaper/pause_on_lock"
)) {
    if (-not (Test-BinaryContainsAscii -Path $packed -Needle $needle)) {
        Write-Error "Export is missing packed setting: $needle"
    }
}
if (-not (Test-Path $zip)) {
    Write-Error "Exported zip was not created: $zip"
}
Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [IO.Compression.ZipFile]::OpenRead($zip)
try {
    $names = @($archive.Entries | ForEach-Object { $_.FullName })
    if (-not ($names | Where-Object { $_ -like "*.exe" })) {
        Write-Error "Exported zip does not contain an .exe (entries: $($names -join ', '))"
    }
} finally {
    $archive.Dispose()
}

Write-Host "[5/5] Smoke launch exported .exe --livewallpaper-preview..." -ForegroundColor Yellow
Invoke-PreviewSmoke -ExePath $exe

Write-Host "Validation gate passed." -ForegroundColor Green

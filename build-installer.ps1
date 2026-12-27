param(
    [ValidateSet('msi', 'exe')]
    [string]$Type = 'msi',
    [string]$AppName = 'Student Records',
    [string]$AppVersion = '1.0.0',
    [string]$Vendor = 'MRS - Polytechnic Faculty, University of Zenica',
    [string]$Icon = ''
)

$ErrorActionPreference = 'Stop'
$projectRoot = $PSScriptRoot

if ($env:OS -ne 'Windows_NT') {
    throw 'Windows .msi/.exe installers must be built on Windows.'
}
if ([string]::IsNullOrWhiteSpace($Icon)) {
    $Icon = Join-Path $projectRoot 'installer\student-records.ico'
}
if (-not (Test-Path -LiteralPath $Icon -PathType Leaf) -or
    [IO.Path]::GetExtension($Icon).ToLowerInvariant() -ne '.ico') {
    throw "A valid Windows .ico file is required: $Icon"
}

$jpackage = Get-Command jpackage.exe -ErrorAction Stop
$jpackageVersion = (& $jpackage.Source --version | Out-String).Trim()
if ($LASTEXITCODE -ne 0 -or $jpackageVersion -notmatch '^25(\.|$)') {
    throw "This exercise requires jpackage from JDK 25; found: $jpackageVersion"
}

$wix = Get-Command wix.exe -ErrorAction SilentlyContinue
$candle = Get-Command candle.exe -ErrorAction SilentlyContinue
$light = Get-Command light.exe -ErrorAction SilentlyContinue
if ($wix) {
    $wixVersion = (& $wix.Source --version | Out-String).Trim()
    if ($LASTEXITCODE -ne 0 -or $wixVersion -notmatch '^[45]\.\d+') {
        throw "JDK 25 requires WiX 4/5 (wix.exe) or WiX 3 (candle.exe + light.exe); found: $wixVersion"
    }
    Write-Host "WiX $wixVersion : $($wix.Source)"
} elseif ($candle -and $light) {
    Write-Host "WiX 3: $($candle.Source), $($light.Source)"
} else {
    throw 'WiX is not on PATH. Check Get-Command wix, candle, light. WiX 4/5 or 3 is required.'
}

$mavenWrapper = Join-Path $projectRoot 'mvnw.cmd'
if (-not (Test-Path -LiteralPath $mavenWrapper -PathType Leaf)) {
    throw "Maven Wrapper is missing: $mavenWrapper"
}

Push-Location $projectRoot
try {
    & $mavenWrapper -Pinstaller clean package
    if ($LASTEXITCODE -ne 0) { throw 'Maven build failed.' }

    $jarName = 'student-records-1.0.0.jar'
    $jar = Join-Path $projectRoot "target\$jarName"
    $input = Join-Path $projectRoot 'target\installer-input'
    if (-not (Test-Path -LiteralPath $jar -PathType Leaf)) {
        throw "Main JAR is missing: $jar"
    }
    if (-not (Test-Path -LiteralPath (Join-Path $input 'javafx-fxml-25.0.3-win.jar') -PathType Leaf)) {
        throw 'Windows JavaFX runtime dependencies were not copied. Run Maven on Windows.'
    }
    Copy-Item -LiteralPath $jar -Destination $input -Force

    $output = Join-Path $projectRoot 'target\installer-output'
    New-Item -ItemType Directory -Path $output -Force | Out-Null
    $options = @(
        '--type', $Type,
        '--input', $input,
        '--dest', $output,
        '--name', $AppName,
        '--app-version', $AppVersion,
        '--vendor', $Vendor,
        '--icon', (Resolve-Path -LiteralPath $Icon).Path,
        '--main-jar', $jarName,
        '--main-class', 'ba.unze.demo.Launcher',
        '--java-options', '--enable-native-access=ALL-UNNAMED',
        '--win-dir-chooser',
        '--win-menu',
        '--win-shortcut'
    )
    & $jpackage.Source @options
    if ($LASTEXITCODE -ne 0) { throw 'jpackage failed.' }

    $installers = @(Get-ChildItem -LiteralPath $output -Filter "*.$Type" -File)
    if ($installers.Count -ne 1) {
        throw "Expected one .$Type installer in $output; found: $($installers.Count)"
    }
    $dist = Join-Path $projectRoot 'dist'
    New-Item -ItemType Directory -Path $dist -Force | Out-Null
    Copy-Item -LiteralPath $installers[0].FullName -Destination $dist -Force
    Write-Host "Installer: $(Join-Path $dist $installers[0].Name)"
} finally {
    Pop-Location
}

<#
.SYNOPSIS
    Builds the Fabric 1.20.1 generator plugin for MCreator 2026.3.

.DESCRIPTION
    The build counter is persisted in build-number.txt. Every invocation of
    this script consumes one build number, including failed builds: the next
    number and the matching pluginVersion are written before Gradle starts.

    All Gradle caches are redirected to <workspace>/caches/gradle. The wrapper
    keeps the public Gradle distribution URL. When that URL is unreachable and
    reference_resources/gradle-<version>-bin.zip exists, the script temporarily
    switches the wrapper to the local archive and restores the public URL after
    the build.

.PARAMETER GradleArgs
    Additional arguments passed to Gradle after exportPlugin.
#>
[CmdletBinding()]
param(
    [switch] $NewDelivery,
    [string[]] $GradleArgs = @()
)

$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$workspaceRoot = Split-Path -Parent $repoRoot
$gradleProperties = Join-Path $repoRoot 'gradle.properties'
$buildNumberFile = Join-Path $repoRoot 'build-number.txt'
$wrapperProperties = Join-Path $repoRoot 'gradle\wrapper\gradle-wrapper.properties'

if (-not (Test-Path -LiteralPath $gradleProperties)) {
    throw "gradle.properties not found: $gradleProperties"
}

$javaHomeCandidates = @(
    (Join-Path $workspaceRoot 'caches\jdk-25'),
    (Join-Path $workspaceRoot 'jdk-25'),
    $env:JAVA_HOME
) | Where-Object { $_ -and (Test-Path -LiteralPath (Join-Path $_ 'bin\javac.exe')) }
$javaHome = $javaHomeCandidates | Select-Object -First 1
if (-not $javaHome) {
    throw 'No JDK 25 found. Set JAVA_HOME or place a JDK at <workspace>/caches/jdk-25 or <workspace>/jdk-25.'
}

$cacheRoot = Join-Path $workspaceRoot 'caches\gradle'
New-Item -ItemType Directory -Path $cacheRoot -Force | Out-Null

$env:JAVA_HOME = $javaHome
$env:GRADLE_USER_HOME = $cacheRoot

$versionLine = Select-String -LiteralPath $gradleProperties -Pattern '^pluginVersion=' | Select-Object -First 1
if ($null -eq $versionLine) {
    throw "pluginVersion is missing from $gradleProperties"
}

$currentVersion = $versionLine.Line.Substring('pluginVersion='.Length).Trim()
$pattern = '^(?<major>\d{4}\.\d+)-(?<majorVersion>\d+)\.(?<minorVersion>\d+)\.(?<patch>\d+)\.(?<build>\d+)(?<suffix>-[A-Za-z]+)?$'
$match = [regex]::Match($currentVersion, $pattern)
if (-not $match.Success) {
    throw "Unsupported pluginVersion format: $currentVersion"
}

$currentBuild = 0
if (Test-Path -LiteralPath $buildNumberFile) {
    $currentBuild = [int64](Get-Content -LiteralPath $buildNumberFile -Raw).Trim()
}
$nextBuild = $currentBuild + 1
$nextPatch = [int]$match.Groups['patch'].Value
if ($NewDelivery) {
    $nextPatch++
}
$nextVersion = '{0}-{1}.{2}.{3}.{4}{5}' -f `
    $match.Groups['major'].Value,
    $match.Groups['majorVersion'].Value,
    $match.Groups['minorVersion'].Value,
    $nextPatch,
    $nextBuild,
    $match.Groups['suffix'].Value

# Persist the consumed build number before Gradle starts. A failed build still
# consumes the number, so the next invocation always moves forward.
$updated = foreach ($line in (Get-Content -LiteralPath $gradleProperties)) {
    if ($line -match '^pluginVersion=') {
        "pluginVersion=$nextVersion"
    }
    else {
        $line
    }
}
Set-Content -LiteralPath $gradleProperties -Value $updated -Encoding ascii
Set-Content -LiteralPath $buildNumberFile -Value $nextBuild -Encoding ascii

Write-Host "[build-plugin] MCreator plugin version: $nextVersion"
if ($NewDelivery) {
    Write-Host "[build-plugin] Delivery patch bumped: $($match.Groups['patch'].Value) -> $nextPatch"
}
Write-Host "[build-plugin] JAVA_HOME: $env:JAVA_HOME"
Write-Host "[build-plugin] GRADLE_USER_HOME: $env:GRADLE_USER_HOME"

$wrapperContent = Get-Content -LiteralPath $wrapperProperties -Raw
$distributionUrlMatch = [regex]::Match($wrapperContent, '(?m)^distributionUrl=(?<url>.+)$')
if (-not $distributionUrlMatch.Success) {
    throw "distributionUrl is missing from $wrapperProperties"
}
$distributionUrl = $distributionUrlMatch.Groups['url'].Value
$gradleVersionMatch = [regex]::Match($distributionUrl, 'gradle-(?<version>\d+(?:\.\d+)+)-bin\.zip')
if (-not $gradleVersionMatch.Success) {
    throw "Unsupported Gradle distribution URL: $distributionUrl"
}
$gradleVersion = $gradleVersionMatch.Groups['version'].Value
$localGradleZip = Join-Path $workspaceRoot "reference_resources\gradle-$gradleVersion-bin.zip"

function Test-GradleDistributionUrl {
    param([string] $Url)

    try {
        $null = Invoke-WebRequest -Uri $Url -Method Head -TimeoutSec 5 -ErrorAction Stop
        return $true
    }
    catch {
        return $false
    }
}

$usingLocalGradle = $false
$gradlew = Join-Path $repoRoot 'gradlew.bat'
$gradleExitCode = 1
Push-Location $repoRoot
try {
    $publicAvailable = Test-GradleDistributionUrl $distributionUrl
    if (-not $publicAvailable) {
        if (-not (Test-Path -LiteralPath $localGradleZip)) {
            throw "Public Gradle URL is unavailable and no local fallback exists: $localGradleZip"
        }

        $localPath = (Resolve-Path -LiteralPath $localGradleZip).Path -replace '\\', '/'
        $localUrl = "file\:///$localPath"
        $updatedWrapper = foreach ($line in ($wrapperContent -split "`r?`n")) {
            if ($line -match '^distributionUrl=') {
                "distributionUrl=$localUrl"
            }
            else {
                $line
            }
        }
        Set-Content -LiteralPath $wrapperProperties -Value (($updatedWrapper -join "`r`n") + "`r`n") -Encoding ascii -NoNewline
        $usingLocalGradle = $true
        Write-Host "[build-plugin] Public Gradle URL unavailable; using local fallback: $localGradleZip"
    }

    $arguments = @(
        '-g', $cacheRoot,
        '--no-daemon',
        '--no-watch-fs',
        '--rerun-tasks',
        'exportPlugin'
    ) + $GradleArgs
    & $gradlew @arguments
    $gradleExitCode = $LASTEXITCODE
}
finally {
    if ($usingLocalGradle) {
        Set-Content -LiteralPath $wrapperProperties -Value $wrapperContent -Encoding ascii -NoNewline
    }
    Pop-Location
}

$artifact = Join-Path $repoRoot 'build\generator-fabric-1.20.1.zip'
if ($gradleExitCode -ne 0) {
    Write-Host "[build-plugin] Gradle failed with exit code $gradleExitCode"
    Write-Host "[build-plugin] Build number $nextBuild is consumed; the next build will use $($nextBuild + 1)."
    exit $gradleExitCode
}
if (-not (Test-Path -LiteralPath $artifact)) {
    throw "Expected artifact not found: $artifact"
}

$appPlugins = Join-Path $workspaceRoot 'apps\MCreator20263\plugins'
$qaArchive = 'B:\QA\Documents\我的世界Minecraft\创建的Mcreator插件\2026.3'
New-Item -ItemType Directory -Path $appPlugins -Force | Out-Null
New-Item -ItemType Directory -Path $qaArchive -Force | Out-Null
$appTarget = Join-Path $appPlugins 'generator-fabric-1.20.1.zip'
$qaTarget = Join-Path $qaArchive 'generator-fabric-1.20.1.zip'
Copy-Item -LiteralPath $artifact -Destination $appTarget -Force
Copy-Item -LiteralPath $artifact -Destination $qaTarget -Force

Write-Host "[build-plugin] Artifact: $artifact"
Write-Host ("[build-plugin] SHA-256: " + (Get-FileHash -LiteralPath $artifact -Algorithm SHA256).Hash)
Write-Host "[build-plugin] Installed: $appTarget"
Write-Host "[build-plugin] Archived: $qaTarget"

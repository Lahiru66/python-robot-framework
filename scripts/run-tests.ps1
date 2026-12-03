<#
.SYNOPSIS
    Runs the UI and API Robot Framework suites and builds one combined Allure report.

.DESCRIPTION
    1. Removes allure-results/ and allure-report/ (once, before both suites) and stops if
       either cannot be removed, so a stale report can never be mistaken for a fresh one.
    2. Runs tests/ui  -> Robot output in results/ui,  Allure results in allure-results/.
    3. Runs tests/api -> Robot output in results/api, Allure results in allure-results/.
    4. Generates the HTML report in allure-report/ using the pinned Allure CLI.
    5. Optionally serves the report in the browser (-OpenReport).

    The script stops at the first failing suite, without generating a report, and exits
    with that Robot Framework exit code (the number of failed tests).

    Robot Framework is run from .venv when it exists, otherwise from the python on PATH.
    PYTHONIOENCODING is set to utf-8 while the script runs and restored afterwards.

.PARAMETER OpenReport
    Open the generated report after it is built. The server keeps running until Ctrl+C.

.EXAMPLE
    .\scripts\run-tests.ps1
    .\scripts\run-tests.ps1 -OpenReport
#>
[CmdletBinding()]
param(
    [switch]$OpenReport
)

# Exit codes of the native commands are checked explicitly below. ErrorActionPreference is not
# set to 'Stop' because Windows PowerShell 5.1 would turn any stderr output into an error.
$AllureVersion = '3.33.0'
$ProjectRoot = Split-Path -Parent $PSScriptRoot
$VenvPython = Join-Path $ProjectRoot '.venv\Scripts\python.exe'
$Python = if (Test-Path $VenvPython) { $VenvPython } else { 'python' }

function Invoke-RobotSuite {
    param([string]$Name, [string]$SuitePath, [string]$OutputDir)

    Write-Host "`n=== Running $Name tests ($SuitePath) ===" -ForegroundColor Cyan
    & $Python -m robot --listener allure_robotframework:allure-results --outputdir $OutputDir $SuitePath
    $exitCode = $LASTEXITCODE
    if ($exitCode -ne 0) {
        Write-Host "`n$Name tests failed (Robot Framework exit code $exitCode). Stopping; no report generated." -ForegroundColor Red
        exit $exitCode
    }
    Write-Host "$Name tests passed." -ForegroundColor Green
}

$OriginalIoEncoding = $env:PYTHONIOENCODING

Push-Location $ProjectRoot
try {
    # Some shells set PYTHONIOENCODING to a value Robot Framework cannot parse
    # (for example "utf-8:surrogateescape"). Restored in the finally block.
    $env:PYTHONIOENCODING = 'utf-8'

    Write-Host '=== Cleaning allure-results and allure-report ===' -ForegroundColor Cyan
    foreach ($dir in 'allure-results', 'allure-report') {
        try {
            Remove-Item -Recurse -Force $dir -ErrorAction Stop
        }
        catch [System.Management.Automation.ItemNotFoundException] {
            # Nothing to remove.
        }
        catch {
            Write-Host "Could not remove $dir/: $($_.Exception.Message)" -ForegroundColor Red
            exit 1
        }
        if (Test-Path $dir) {
            Write-Host "$dir/ still exists after cleanup. Stopping to avoid stale results." -ForegroundColor Red
            exit 1
        }
    }

    Invoke-RobotSuite -Name 'UI' -SuitePath 'tests/ui' -OutputDir 'results/ui'
    Invoke-RobotSuite -Name 'API' -SuitePath 'tests/api' -OutputDir 'results/api'

    Write-Host "`n=== Generating Allure report (allure@$AllureVersion) ===" -ForegroundColor Cyan
    & npx --yes "allure@$AllureVersion" generate allure-results --clean -o allure-report
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Allure report generation failed (exit code $LASTEXITCODE)." -ForegroundColor Red
        exit $LASTEXITCODE
    }
    Write-Host 'Report generated: allure-report/' -ForegroundColor Green

    if ($OpenReport) {
        Write-Host "`n=== Opening Allure report (press Ctrl+C to stop the server) ===" -ForegroundColor Cyan
        & npx --yes "allure@$AllureVersion" open allure-report
        exit $LASTEXITCODE
    }
}
finally {
    if ($null -eq $OriginalIoEncoding) {
        Remove-Item Env:\PYTHONIOENCODING -ErrorAction SilentlyContinue
    }
    else {
        $env:PYTHONIOENCODING = $OriginalIoEncoding
    }
    Pop-Location
}

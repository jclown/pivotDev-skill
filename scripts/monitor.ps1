# Monitor and retry script for prd-runner (PowerShell)
# Usage: ./monitor.ps1 -FrontendLog <path> -BackendLog <path> -PivotDevDir <path>
# Continuously monitors log files and retries on failure

param(
    [Parameter(Mandatory = $true)]
    [string]$FrontendLog,

    [Parameter(Mandatory = $true)]
    [string]$BackendLog,

    [Parameter(Mandatory = $true)]
    [string]$PivotDevDir
)

function Monitor-Task {
    param(
        [string]$LogFile,
        [string]$Name,
        [string]$PivotDevDir
    )

    $retryLog = Join-Path $PivotDevDir "logs\retry_${Name}.log"
    $signalFile = Join-Path $PivotDevDir "logs\retry_signal_${Name}"
    $retries = 0

    while ($true) {
        Start-Sleep -Seconds 5

        # Check for completion signal
        if (Test-Path (Join-Path $PivotDevDir "logs\done_${Name}")) {
            "[$(Get-Date)] $Name completed" | Out-File -Append $retryLog
            return
        }

        # Check if log file contains error indicators
        if (Test-Path $LogFile) {
            $errors = Select-String -Path $LogFile -Pattern "error|fail|exception|crash" -CaseSensitive:$false -ErrorAction SilentlyContinue
            if ($errors) {
                $lastError = $errors[-1].ToString()
                $existingContent = ""
                if (Test-Path $retryLog) {
                    $existingContent = Get-Content $retryLog -Raw -ErrorAction SilentlyContinue
                }

                if (-not $existingContent.Contains($lastError)) {
                    $retries++
                    "[$(Get-Date)] $Name failed (attempt $retries): $lastError" | Out-File -Append $retryLog
                    "[$(Get-Date)] Restarting $Name..." | Out-File -Append $retryLog
                    # Signal the orchestrator to restart
                    "RETRY:$Name" | Out-File $signalFile
                }
            }
        }
    }
}

# Start monitoring both tasks as background jobs
$frontendJob = Start-Job -ScriptBlock ${function:Monitor-Task} -ArgumentList $FrontendLog, "frontend", $PivotDevDir
$backendJob = Start-Job -ScriptBlock ${function:Monitor-Task} -ArgumentList $BackendLog, "backend", $PivotDevDir

# Wait for both monitors to finish
$jobs = @($frontendJob, $backendJob)
Wait-Job -Job $jobs | Out-Null

"[$(Get-Date)] Monitoring complete" | Out-File -Append (Join-Path $PivotDevDir "logs\monitor.log")

param(
    [Parameter(Position = 0)]
    [ValidateSet('start', 'stop', 'status', 'worker')]
    [string]$Action = 'status',

    [ValidateRange(1, 86400)]
    [int]$IntervalSeconds = 60,

    [ValidateRange(0, 1000)]
    [int]$MaxPresses = 0
)

$ErrorActionPreference = 'Stop'
$stateDirectory = Join-Path $env:LOCALAPPDATA 'Shmirre'
$pidFile = Join-Path $stateDirectory 'shmirre.pid'

function Get-ShmirreProcess {
    if (-not (Test-Path -LiteralPath $pidFile)) {
        return $null
    }

    $savedPid = (Get-Content -LiteralPath $pidFile -Raw).Trim()
    if ($savedPid -notmatch '^\d+$') {
        Remove-Item -LiteralPath $pidFile -Force -ErrorAction SilentlyContinue
        return $null
    }

    $process = Get-Process -Id ([int]$savedPid) -ErrorAction SilentlyContinue
    if ($null -ne $process) {
        # Windows can reuse a PID after a worker exits unexpectedly.
        $workerCommand = (Get-CimInstance -ClassName Win32_Process -Filter "ProcessId = $savedPid").CommandLine
        $workerScript = [regex]::Escape($PSCommandPath)
        if ($workerCommand -notmatch "(?:^|\s)-File\s+`"$workerScript`"\s+worker(?:\s|$)") {
            $process = $null
        }
    }
    if ($null -eq $process) {
        Remove-Item -LiteralPath $pidFile -Force -ErrorAction SilentlyContinue
    }

    return $process
}

switch ($Action) {
    'start' {
        $existing = Get-ShmirreProcess
        if ($null -ne $existing) {
            Write-Output "Shmirre is already running (PID $($existing.Id))."
            exit 0
        }

        New-Item -ItemType Directory -Path $stateDirectory -Force | Out-Null
        $hostExecutable = (Get-Process -Id $PID).Path
        $arguments = @(
            '-NoProfile',
            '-ExecutionPolicy', 'Bypass',
            '-File', "`"$PSCommandPath`"",
            'worker',
            '-IntervalSeconds', $IntervalSeconds
        )
        $worker = Start-Process -FilePath $hostExecutable -ArgumentList $arguments -WindowStyle Hidden -PassThru
        Set-Content -LiteralPath $pidFile -Value $worker.Id -NoNewline
        Write-Output "Shmirre started (PID $($worker.Id), interval $IntervalSeconds seconds)."
    }

    'stop' {
        $existing = Get-ShmirreProcess
        if ($null -eq $existing) {
            Write-Output 'Shmirre is not running.'
            exit 0
        }

        Stop-Process -Id $existing.Id -Force
        Remove-Item -LiteralPath $pidFile -Force -ErrorAction SilentlyContinue
        Write-Output "Shmirre stopped (PID $($existing.Id))."
    }

    'status' {
        $existing = Get-ShmirreProcess
        if ($null -eq $existing) {
            Write-Output 'Shmirre is not running.'
        }
        else {
            Write-Output "Shmirre is running (PID $($existing.Id))."
        }
    }

    'worker' {
        New-Item -ItemType Directory -Path $stateDirectory -Force | Out-Null
        $shell = New-Object -ComObject WScript.Shell
        $pressCount = 0

        try {
            while ($true) {
                Start-Sleep -Seconds $IntervalSeconds
                $shell.SendKeys('{F15}')
                $pressCount++

                if ($MaxPresses -gt 0 -and $pressCount -ge $MaxPresses) {
                    break
                }
            }
        }
        finally {
            [void][System.Runtime.InteropServices.Marshal]::ReleaseComObject($shell)
            if (Test-Path -LiteralPath $pidFile) {
                $savedPid = (Get-Content -LiteralPath $pidFile -Raw).Trim()
                if ($savedPid -eq [string]$PID) {
                    Remove-Item -LiteralPath $pidFile -Force -ErrorAction SilentlyContinue
                }
            }
        }
    }
}

param(
    [int]$CurrentPID,
    [string]$LocalScriptFolder
)

$WatcherFolder = "C:\Docs\Scripts\Watcher"#Path that the files of other projects will put into in order to pause or action the deletion

do {
    # Re-evaluate pause file and current process each iteration
    $PauseFile = Test-Path "$WatcherFolder\*.pause"
    $proc = if ($CurrentPID) { Get-Process -Id $CurrentPID -ErrorAction SilentlyContinue } else { $null }

    # Pause logic: wait for new PID if pause file exists
    if ($PauseFile) {
        Start-Sleep -Seconds 2
        $NewPIDFile = Get-ChildItem "$WatcherFolder\*.pid" -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($NewPIDFile) {
            $CurrentPID = [int]$NewPIDFile.BaseName
            Remove-Item $NewPIDFile.FullName -Force -ErrorAction SilentlyContinue
        #Delete pause file after the New PID file is created/deleted
            Remove-Item -path "$WatcherFolder\*.pause" -Force -ErrorAction SilentlyContinue
            
        }
        continue
    }

    # If no pause file and process is gone, cleanup
    if (-not $PauseFile -and -not $proc) {
        Remove-Item -Path $LocalScriptFolder -Recurse -Force -ErrorAction SilentlyContinue
        break
    }

    Start-Sleep -Seconds 2
} while ($true)

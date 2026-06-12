param(
    [string]$TaskName = 'FeishuWebhookDaily',
    [string]$AtTime = '09:00',
    [string]$WorkingDir = 'D:\NEWFILE_LANGUAGE',
    [string]$PythonExe = "$PWD\.venv\Scripts\python.exe"
)

Write-Host "Registering scheduled task '$TaskName' to run daily at $AtTime..."

$pythonPath = Join-Path $WorkingDir ".venv\Scripts\python.exe"

# If virtualenv python doesn't exist, fall back to provided $PythonExe
if (-not (Test-Path $pythonPath)) {
    $pythonPath = $PythonExe
}

# Use Python executable directly as the scheduled task action with absolute script path
$scriptPath = Join-Path $WorkingDir 'feishu-webhook-demo\send_webhook.py'
$action = New-ScheduledTaskAction -Execute $pythonPath -Argument "`"$scriptPath`""
$trigger = New-ScheduledTaskTrigger -Daily -At ([datetime]::ParseExact($AtTime,'HH:mm',$null))

try {
    Register-ScheduledTask -Action $action -Trigger $trigger -TaskName $TaskName -Description 'Send Feishu webhook message daily' -Force
    Write-Host "Scheduled task '$TaskName' registered."
} catch {
    Write-Error "Failed to register scheduled task: $_"
}

Write-Host "Tip: ensure your .env is configured in $WorkingDir or set system environment variables for the task."

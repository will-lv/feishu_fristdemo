param(
    [string]$TaskName = 'FeishuWebhookDaily',
    [string]$AtTime = '09:00',
    [string]$WorkingDir = 'D:\NEWFILE_LANGUAGE',
    [string]$PythonExe = "$PWD\.venv\Scripts\python.exe"
)

Write-Host "Registering scheduled task '$TaskName' to run daily at $AtTime..."

# Build the command to run inside PowerShell (activate venv then run script)
$cmd = "Set-Location -Path '$WorkingDir'; if (Test-Path '.venv\\Scripts\\Activate.ps1') { . '.venv\\Scripts\\Activate.ps1' } ; & $PythonExe 'feishu-webhook-demo\\send_webhook.py'"

# Wrap the command for Powershell.exe -Command argument
$escaped = $cmd -replace "'", "''"
$arg = "-NoProfile -WindowStyle Hidden -Command \"& { $escaped }\""

$action = New-ScheduledTaskAction -Execute 'Powershell.exe' -Argument $arg
$trigger = New-ScheduledTaskTrigger -Daily -At ([datetime]::ParseExact($AtTime,'HH:mm',$null))

try {
    Register-ScheduledTask -Action $action -Trigger $trigger -TaskName $TaskName -Description 'Send Feishu webhook message daily' -Force
    Write-Host "Scheduled task '$TaskName' registered."
} catch {
    Write-Error "Failed to register scheduled task: $_"
}

Write-Host "Tip: ensure your .env is configured in $WorkingDir or set system environment variables for the task."

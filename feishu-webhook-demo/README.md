# Feishu Webhook Demo

快速演示如何使用飞书群自定义机器人（Webhook）发送文本消息。

Requirements


Setup

1. 在飞书群里添加“自定义机器人”，获取 `Webhook URL`，如需要签名同时记录 `SIGN_SECRET`。
2. 在本地设置环境变量：

```bash
export WEBHOOK_URL="https://open.feishu.cn/open-apis/bot/v2/hook/xxxx"
export SIGN_SECRET="your_sign_secret"  # 可选，如果机器人启用了签名
```
Environment (.env 或 环境变量)
推荐把敏感配置放入项目根目录的 `.env` 文件，并且不要提交该文件（已在 `.gitignore` 中忽略）。
可参考 `.env.example` 创建你的 `.env`：

```env
WEBHOOK_URL=https://open.feishu.cn/open-apis/bot/v2/hook/xxxx
SIGN_SECRET=your_sign_secret
MESSAGE=Hello from webhook
```

或者通过系统环境变量设置（PowerShell 示例）：

```powershell
$env:WEBHOOK_URL = "https://open.feishu.cn/open-apis/bot/v2/hook/xxxxx"
$env:SIGN_SECRET = "your_sign_secret"   # 可选
$env:MESSAGE = "测试来自本地的飞书 Webhook 消息"
```

Usage
```powershell
# 激活虚拟环境并安装依赖（首次）
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r feishu-webhook-demo\requirements.txt

# 运行脚本（可用参数覆盖 MESSAGE）
python feishu-webhook-demo\send_webhook.py
python feishu-webhook-demo\send_webhook.py "自定义消息文本"
```

说明
- `send_webhook.py` 会自动从环境变量或 `.env` 加载 `WEBHOOK_URL` 与 `SIGN_SECRET`（使用 `python-dotenv`），并在需要时计算签名后发送文本消息。

Windows 定时运行（计划任务）
- 可使用 Windows 计划任务安排脚本定期发送通知。示例 PowerShell 命令创建每天 9:00 运行的任务：

```powershell
#$action = New-ScheduledTaskAction -Execute 'Powershell.exe' -Argument '-NoProfile -WindowStyle Hidden -Command "& {cd ''D:\NEWFILE_LANGUAGE''; .\.venv\Scripts\Activate.ps1; python feishu-webhook-demo\\send_webhook.py}"'
#$trigger = New-ScheduledTaskTrigger -Daily -At 9am
#Register-ScheduledTask -Action $action -Trigger $trigger -TaskName 'FeishuWebhookDaily' -Description 'Send daily Feishu webhook message'
```

注意：计划任务中的命令需要根据你的虚拟环境路径与工作目录调整。确保 `.env` 位于仓库根或任务命令中以环境变量形式提供凭证。

Usage

```bash
python send_webhook.py "消息内容"
# 或者使用环境变量 MESSAGE
python send_webhook.py
```

说明

- `send_webhook.py` 会自动处理签名（如果提供了 `SIGN_SECRET`），并向 `WEBHOOK_URL` 发送文本消息。

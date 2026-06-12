import os
import sys
import time
import hmac
import hashlib
import base64
import json
from urllib.parse import urlparse, urlunparse, parse_qsl, urlencode

from dotenv import load_dotenv
import requests
import logging
from logging.handlers import RotatingFileHandler

# Load environment variables from .env in project root (works when run by scheduler)
repo_root = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
dotenv_path = os.path.join(repo_root, '.env')
load_dotenv(dotenv_path)

# Logging: write minimal info to a rotating log file (no secrets)
log_dir = os.path.join(repo_root, 'logs')
os.makedirs(log_dir, exist_ok=True)
log_path = os.path.join(log_dir, 'webhook.log')
handler = RotatingFileHandler(log_path, maxBytes=5 * 1024 * 1024, backupCount=3, encoding='utf-8')
formatter = logging.Formatter('%(asctime)s %(levelname)s %(message)s')
handler.setFormatter(formatter)
logger = logging.getLogger('feishu_webhook')
logger.setLevel(logging.INFO)
if not logger.handlers:
    logger.addHandler(handler)



def make_signature(secret: str):
    # 飞书签名要求使用毫秒时间戳
    timestamp = str(int(time.time() * 1000))
    string_to_sign = f"{timestamp}\n{secret}"
    hmac_code = hmac.new(secret.encode('utf-8'), string_to_sign.encode('utf-8'), digestmod=hashlib.sha256).digest()
    sign = base64.b64encode(hmac_code).decode('utf-8')
    return timestamp, sign


def append_query_params(url: str, params: dict):
    p = urlparse(url)
    q = dict(parse_qsl(p.query))
    q.update(params)
    new_query = urlencode(q)
    new = p._replace(query=new_query)
    return urlunparse(new)


def send_text(webhook_url: str, text: str, sign_secret: str = None):
    url = webhook_url
    if sign_secret:
        ts, sign = make_signature(sign_secret)
        url = append_query_params(url, {"timestamp": ts, "sign": sign})

    payload = {"msg_type": "text", "content": {"text": text}}
    resp = requests.post(url, json=payload, timeout=10)
    try:
        body = resp.json()
    except Exception:
        body = resp.text
    return resp.status_code, body


def main():
    webhook_url = os.getenv('WEBHOOK_URL')
    sign_secret = os.getenv('SIGN_SECRET')
    if len(sys.argv) > 1:
        message = ' '.join(sys.argv[1:])
    else:
        message = os.getenv('MESSAGE', 'Hello from Feishu webhook demo')

    if not webhook_url:
        print('ERROR: WEBHOOK_URL is not set')
        sys.exit(2)

    status, body = send_text(webhook_url, message, sign_secret)
    print('Status:', status)
    print('Response:', json.dumps(body, ensure_ascii=False) if isinstance(body, dict) else body)


if __name__ == '__main__':
    main()

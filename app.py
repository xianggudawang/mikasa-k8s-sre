# 文件名: app.py
from flask import Flask
import os
import socket
import time

app = Flask(__name__)

@app.route('/')
def hello():
    hostname = socket.gethostname()
    return f"""
    <h1>Python微服务 SRE演示平台</h1>
    <p>主机名: {hostname}</p>
    <p>时间: {time.strftime('%Y-%m-%d %H:%M:%S')}</p>
    <p>状态: 🟢 健康</p>
    <hr>
    <p><a href="/health">健康检查</a> | <a href="/metrics">监控指标</a></p>
    """

@app.route('/health')
def health():
    return {"status": "healthy", "timestamp": time.time()}

@app.route('/metrics')
def metrics():
    import random
    return f"""
    # HELP http_requests_total Total HTTP requests
    # TYPE http_requests_total counter
    http_requests_total{{method="GET",endpoint="/"}} {random.randint(100, 1000)}
    http_requests_total{{method="GET",endpoint="/health"}} {random.randint(10, 100)}
    """

if __name__ == "__main__":
    app.run(host='0.0.0.0', port=5000)

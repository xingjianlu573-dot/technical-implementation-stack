#!/bin/bash
set -e

if [ "$EUID" -ne 0 ]; then
  echo "【FATAL】请使用 sudo 或 root 角色运行此引擎！"
  exit 1
fi

echo "======================================================"
echo "🚀 启动全栈技术实施作品集 [Ubuntu离线全幂等版] 自动化引擎..."
echo "======================================================"

if [ -d "/media/cdrom" ]; then
    echo "[STEP 1] 发现本地离线介质，正在重构本地离线 APT 信任源..."
    mkdir -p /etc/apt/sources.list.d/bak
    mv /etc/apt/sources.list.d/*.list /etc/apt/sources.list.d/bak/ || true
    echo "deb file:///media/cdrom/ ubuntu main restricted" > /etc/apt/sources.list.d/local_offline.list
    apt-get update -qq || true
fi

echo "[STEP 2] 正在进行 Linux 内核高并发网络协议栈全幂等调优..."
cat << 'EOF2' > /etc/sysctl.d/99-prod-tuning.conf
fs.file-max = 1000000
net.ipv4.tcp_tw_reuse = 1
net.ipv4.tcp_fin_timeout = 15
net.ipv4.tcp_syncookies = 1
net.core.somaxconn = 65535
EOF2
sysctl --system

echo "正在执行文件句柄 Limits 强效安全性全幂等校验..."
if ! grep -q "655350" /etc/security/limits.conf; then
    cat << 'EOF3' >> /etc/security/limits.conf
* soft nofile 655350
* hard nofile 655350
* soft nproc 655350
* hard nproc 655350
EOF3
    echo "Limits 限制注入成功。"
else
    echo "检测到系统 Limits 配置已处于优化状态，执行跳过。"
fi

echo "[STEP 3] 正在检测本地基础设施 Docker 环境依赖状态..."
if ! [ -x "$(command -v docker)" ]; then
    if [ -f "./docker-package.tgz" ]; then
        echo "发现离线二进制包，启动本地无网静默安装流程..."
        tar -zxf docker-package.tgz
        cp docker/* /usr/bin/
        cat << 'EOF4' > /etc/systemd/system/docker.service
[Unit]
Description=Docker Application Container Engine
After=network.target
[Service]
Type=notify
ExecStart=/usr/bin/dockerd
Restart=on-failure
[Install]
WantedBy=multi-user.target
EOF4
        systemctl daemon-reload
        systemctl enable --now docker
    else
        echo "未检测到离线介质，正在尝试通过网络下载原生 Docker-CE..."
        apt-get update && apt-get install -y curl
        curl -fsSL https://get.docker.com | bash
    fi
else
    echo "Docker 环境已存在，执行跳过安装步骤。"
fi

if [ -x "$(command -v ufw)" ]; then
    ufw allow proto vrrp || true
    ufw reload || true
fi

echo "✅ 离线基础设施交付完毕！"

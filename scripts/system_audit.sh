#!/bin/bash
clear
echo "======================================================"
echo "🔍 正在对目标交付环境 [Ubuntu Server] 执行深度技术审计..."
echo "======================================================"

echo "【1/4】正在扫描核心端口（80, 443, 3306）是否被占用..."
for port in 80 443 3306; do
    if ss -lntp | grep -q ":$port "; then
        OCCUPIED_BY=$(ss -lntp | grep ":$port " | awk '{print $6}')
        echo "⚠️  [冲突警告] 端口 $port 已被占用！占用进程信息: $OCCUPIED_BY"
    else
        echo "✅ 端口 $port 处于空闲安全状态。"
    fi
done

echo "【2/4】正在审计物理主机安全隔离限制 (AppArmor)..."
if [ -d /sys/kernel/security/apparmor ]; then
    echo "⚠️  [安全警告] AppArmor 处于激活状态！可能阻断挂载，请密切查看 /var/log/syslog"
else
    echo "✅ AppArmor 符合容器化敏捷交付要求。"
fi

echo "【3/4】正在审计根分区磁盘空间与 Inode 节点负载..."
DISK_USAGE=$(df -h / | awk 'NR==2 {print $5}' | sed 's/%//')
INODE_USAGE=$(df -i / | awk 'NR==2 {print $5}' | sed 's/%//')
echo "✅ 磁盘空间负载: $DISK_USAGE% | Inode 负载: $INODE_USAGE%"

echo "【4/4】正在全自动化逆向检索网关系统级高危异常日志..."
LOG_PATH="/var/log/syslog"
if [ -f "$LOG_PATH" ]; then
    grep -E "error|fail|UFW BLOCK" "$LOG_PATH" | tail -n 3 || echo "无核心高危日志。"
fi

echo "======================================================"
echo "🎉 交付环境全量审计报告输出完毕！"
======================================================"

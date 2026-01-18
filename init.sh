#!/bin/bash
# 文件名: 00-setup.sh
# 在所有三台机器执行

# 设置主机名（分别执行）
hostnamectl set-hostname k8s-node1  # 第一台
hostnamectl set-hostname k8s-node2  # 第二台
hostnamectl set-hostname k8s-node3  # 第三台

# 配置hosts（所有机器相同）
cat >> /etc/hosts << EOF
192.168.1.10 k8s-node1
192.168.1.11 k8s-node2
192.168.1.12 k8s-node3
192.168.1.100 k8s-vip
EOF

# 关闭防火墙和swap
systemctl stop firewalld
systemctl disable firewalld
swapoff -a
sed -i '/swap/d' /etc/fstab

# 配置内核参数
cat >> /etc/sysctl.d/k8s.conf << EOF
net.bridge.bridge-nf-call-ip6tables = 1
net.bridge.bridge-nf-call-iptables = 1
EOF
sysctl --system

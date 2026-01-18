#!/bin/bash
# 文件名: 03-init.sh

# 拉取镜像
kubeadm config images pull --image-repository=registry.aliyuncs.com/google_containers

# 初始化第一个Master
kubeadm init \
  --control-plane-endpoint="192.168.1.100:6443" \
  --upload-certs \
  --pod-network-cidr=10.244.0.0/16 \
  --image-repository=registry.aliyuncs.com/google_containers

# 配置kubectl
mkdir -p $HOME/.kube
cp /etc/kubernetes/admin.conf $HOME/.kube/config
chown $(id -u):$(id -g) $HOME/.kube/config

# 保存加入命令
kubeadm token create --print-join-command > join-command.txt

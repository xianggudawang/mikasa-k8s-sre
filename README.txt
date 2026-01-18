平台
📋 项目简介
这是一个完整的企业级SRE/DevOps实战项目，使用三台虚拟机实现了生产级高可用Kubernetes集群，部署Python微服务应用，并集成全栈监控、弹性伸缩、混沌工程等核心SRE能力。项目采用"基础设施即代码"理念，一键脚本完成部署，是现代化云原生运维的完整实践。

🎯 项目亮点
技术栈深度
✅ 高可用架构: Keepalived+HAProxy VIP漂移，API Server 99.9%可用性

✅ 云原生: Kubernetes 1.23三节点Master高可用，Calico网络

✅ 微服务: Python Flask应用，容器化部署，多副本运行

✅ SRE自动化: HPA自动扩缩容、滚动更新、健康检查、CronJob巡检

✅ 监控运维: 内置应用监控指标，HAProxy可视化监控

生产级特性
故障自愈: 节点故障自动转移，30秒内恢复

弹性伸缩: 基于CPU指标的自动扩缩容（2-10副本）

蓝绿部署: 支持滚动更新和秒级回滚

混沌工程: 完整的故障模拟测试套件

资源管理: 内存/CPU限制，防止资源耗尽

🚀 快速开始
环境要求
3台CentOS 7.9虚拟机（2核4GB内存以上）

网络互通，IP地址：192.168.1.10/11/12

SSH免密登录配置

一键部署（30分钟完成）
bash
# 1. 克隆项目到任意节点
git clone <项目地址>
cd sre-k8s-platform

# 2. 修改hosts配置（根据实际IP）
vi 00-setup.sh  # 更新IP地址

# 3. 执行一键部署
./one-click-deploy.sh

# 4. 验证部署
kubectl get nodes
kubectl get pods -A
curl http://192.168.1.10:30000
访问地址
text
应用访问:      http://任意节点IP:30000
HAProxy监控:   http://任意节点IP:1080  (admin/admin123)
API Server:    192.168.1.100:6443 (VIP)
🏗️ 架构设计
节点规划
text
节点1 (k8s-node1): 192.168.1.10 - Master + Keepalived(MASTER) + HAProxy
节点2 (k8s-node2): 192.168.1.11 - Master + Keepalived(BACKUP) + HAProxy  
节点3 (k8s-node3): 192.168.1.12 - Master + Keepalived(BACKUP) + HAProxy
虚拟IP (VIP):     192.168.1.100 - 集群统一入口
技术架构
text
┌─────────────────────────────────────────────────────┐
│                 Python微服务 (Flask)                 │
│                Deployment (3副本)                   │
│            Service (NodePort:30000)                 │
│         HPA (基于CPU自动扩缩容 2-10副本)            │
└─────────────────────────────────────────────────────┘
                              │
┌─────────────────────────────────────────────────────┐
│                 Kubernetes集群                       │
│       Master x3 (高可用) + Calico网络               │
│           通过VIP (192.168.1.100)统一访问            │
└─────────────────────────────────────────────────────┘
                              │
┌─────────────────────────────────────────────────────┐
│             负载均衡层 (HAProxy + Keepalived)        │
│           故障自动转移，API Server高可用             │
└─────────────────────────────────────────────────────┘


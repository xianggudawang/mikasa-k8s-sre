#!/bin/bash
# 文件名: test-sre.sh
echo "=== SRE能力验证测试 ==="

echo "1. 验证高可用性（模拟节点故障）"
echo "当前VIP所在节点:"
ip addr show eth0 | grep 192.168.1.100 || echo "VIP不在此节点"

echo "停止k8s-node1的keepalived..."
ssh root@k8s-node1 "systemctl stop keepalived"
sleep 5

echo "验证VIP是否漂移到其他节点..."
ssh root@k8s-node2 "ip addr show eth0 | grep 192.168.1.100 && echo 'VIP已漂移到node2'"

echo "验证集群是否仍然可用..."
kubectl get nodes
kubectl get pods -n sre-demo

echo "恢复node1..."
ssh root@k8s-node1 "systemctl start keepalived"

echo ""
echo "2. 验证应用弹性（压力测试）"
echo "启动压力测试..."
ab -c 10 -n 1000 http://192.168.1.100:30000/ &

echo "观察HPA扩缩容..."
watch -n 2 'kubectl get hpa -n sre-demo && kubectl get pods -n sre-demo'

echo ""
echo "3. 验证滚动更新"
echo "更新应用镜像..."
kubectl set image deployment/python-app python-app=python-sre-app:v2 -n sre-demo --record

echo "观察更新过程..."
kubectl rollout status deployment/python-app -n sre-demo

echo "回滚测试..."
kubectl rollout undo deployment/python-app -n sre-demo
kubectl rollout status deployment/python-app -n sre-demo

echo ""
echo "4. 验证监控告警"
echo "查看监控数据..."
kubectl top pods -n sre-demo
kubectl get events -n sre-demo --sort-by='.lastTimestamp'

echo "=== 测试完成 ==="

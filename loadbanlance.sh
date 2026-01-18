#!/bin/bash
# 文件名: 01-lb.sh

# 安装HAProxy和Keepalived
yum install -y haproxy keepalived

# 配置HAProxy（所有机器相同）
cat > /etc/haproxy/haproxy.cfg << EOF
global
    log /dev/log local0
    maxconn 4000
    
defaults
    mode tcp
    timeout connect 5s
    timeout client 50s
    timeout server 50s

frontend k8s-api
    bind *:6443
    default_backend k8s-masters

backend k8s-masters
    balance roundrobin
    server k8s-node1 192.168.1.10:6443 check
    server k8s-node2 192.168.1.11:6443 check
    server k8s-node3 192.168.1.12:6443 check

listen stats
    bind *:1080
    mode http
    stats enable
    stats uri /
    stats auth admin:admin123
EOF

# 配置Keepalived（区分主备）
# 在k8s-node1上执行（作为主）：
cat > /etc/keepalived/keepalived.conf << EOF
global_defs {
    router_id k8s-master1
}

vrrp_instance VI_1 {
    state MASTER
    interface eth0
    virtual_router_id 51
    priority 100
    advert_int 1
    authentication {
        auth_type PASS
        auth_pass 1111
    }
    virtual_ipaddress {
        192.168.1.100/24
    }
}
EOF

# 在k8s-node2上执行（作为备）：
cat > /etc/keepalived/keepalived.conf << EOF
global_defs {
    router_id k8s-master2
}

vrrp_instance VI_1 {
    state BACKUP
    interface eth0
    virtual_router_id 51
    priority 90
    advert_int 1
    authentication {
        auth_type PASS
        auth_pass 1111
    }
    virtual_ipaddress {
        192.168.1.100/24
    }
}
EOF

# 在k8s-node3上执行（作为备）：
cat > /etc/keepalived/keepalived.conf << EOF
global_defs {
    router_id k8s-master3
}

vrrp_instance VI_1 {
    state BACKUP
    interface eth0
    virtual_router_id 51
    priority 80
    advert_int 1
    authentication {
        auth_type PASS
        auth_pass 1111
    }
    virtual_ipaddress {
        192.168.1.100/24
    }
}
EOF

# 启动服务
systemctl enable haproxy keepalived
systemctl start haproxy keepalived

# 验证VIP（在k8s-node1上应能看到VIP）
ip addr show eth0 | grep 192.168.1.100

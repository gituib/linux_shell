#!/bin/bash

# 网络配置模块

source "$(dirname "$0")/../utils/common.sh"
source "$(dirname "$0")/../utils/os-detect.sh"
source "$(dirname "$0")/../config/default.conf"

configure_network() {
    log "info" "开始配置网络"
    
    # 检测网络接口
    log "info" "检测网络接口..."
    interfaces=$(ip link show | grep "^[0-9]: " | cut -d' ' -f2 | tr -d :) 
    log "info" "可用网络接口: $interfaces"
    
    # 选择网络接口
    read -p "请选择要配置的网络接口 [$NETWORK_INTERFACE]: " interface
    interface=${interface:-$NETWORK_INTERFACE}
    
    # 配置静态IP
    read -p "请输入静态IP地址 [$STATIC_IP]: " ip
    ip=${ip:-$STATIC_IP}
    
    read -p "请输入子网掩码 [$NETMASK]: " netmask
    netmask=${netmask:-$NETMASK}
    
    read -p "请输入网关地址 [$GATEWAY]: " gateway
    gateway=${gateway:-$GATEWAY}
    
    read -p "请输入DNS服务器 (空格分隔) [$DNS_SERVERS]: " dns
    dns=${dns:-$DNS_SERVERS}
    
    # 验证IP地址
    if ! validate_ip "$ip"; then
        error_exit "无效的IP地址"
    fi
    
    if ! validate_ip "$gateway"; then
        error_exit "无效的网关地址"
    fi
    
    # 根据操作系统类型配置网络
    os=$(detect_os)
    log "info" "当前操作系统: $os"
    
    case $os in
        "Ubuntu"|"Debian")
            configure_network_debian "$interface" "$ip" "$netmask" "$gateway" "$dns"
            ;;
        "CentOS"|"Red Hat Enterprise Linux"|"Fedora")
            configure_network_rhel "$interface" "$ip" "$netmask" "$gateway" "$dns"
            ;;
        *)
            error_exit "不支持的操作系统: $os"
            ;;
    esac
    
    # 重启网络服务
    log "info" "重启网络服务..."
    case $os in
        "Ubuntu"|"Debian")
            sudo systemctl restart networking
            ;;
        "CentOS"|"Red Hat Enterprise Linux"|"Fedora")
            sudo systemctl restart network
            ;;
    esac
    
    # 测试网络连接
    log "info" "测试网络连接..."
    if ping -c 3 8.8.8.8 >/dev/null 2>&1; then
        log "success" "网络连接测试成功"
    else
        log "error" "网络连接测试失败"
    fi
    
    log "success" "网络配置完成"
}

configure_network_debian() {
    local interface=$1
    local ip=$2
    local netmask=$3
    local gateway=$4
    local dns=$5
    
    local config_file="/etc/network/interfaces"
    
    # 备份配置文件
    backup_file "$config_file"
    
    # 编写新配置
    cat > "$config_file" << EOF
# This file describes the network interfaces available on your system
# and how to activate them. For more information, see interfaces(5).

source /etc/network/interfaces.d/*

# The loopback network interface
auto lo
iface lo inet loopback

# The primary network interface
auto $interface
iface $interface inet static
    address $ip
    netmask $netmask
    gateway $gateway
    dns-nameservers $dns
EOF
    
    log "info" "已配置Debian网络: $interface"
}

configure_network_rhel() {
    local interface=$1
    local ip=$2
    local netmask=$3
    local gateway=$4
    local dns=$5
    
    local config_file="/etc/sysconfig/network-scripts/ifcfg-$interface"
    
    # 备份配置文件
    backup_file "$config_file"
    
    # 编写新配置
    cat > "$config_file" << EOF
TYPE=Ethernet
PROXY_METHOD=none
BROWSER_ONLY=no
BOOTPROTO=static
DEFROUTE=yes
IPV4_FAILURE_FATAL=no
IPV6INIT=yes
IPV6_AUTOCONF=yes
IPV6_DEFROUTE=yes
IPV6_FAILURE_FATAL=no
IPV6_ADDR_GEN_MODE=stable-privacy
NAME=$interface
UUID=$(uuidgen)
DEVICE=$interface
ONBOOT=yes
IPADDR=$ip
NETMASK=$netmask
GATEWAY=$gateway
DNS1=$(echo $dns | cut -d' ' -f1)
EOF
    
    # 配置DNS
    local dns_file="/etc/resolv.conf"
    backup_file "$dns_file"
    
    cat > "$dns_file" << EOF
nameserver $dns
EOF
    
    log "info" "已配置RHEL网络: $interface"
}

# 主函数
if [ "$1" = "configure" ]; then
    configure_network
else
    echo "用法: $0 configure"
    exit 1
fi
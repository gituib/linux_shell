#!/bin/bash

# 防火墙配置模块

source "$(dirname "$0")/../utils/common.sh"
source "$(dirname "$0")/../utils/os-detect.sh"
source "$(dirname "$0")/../config/default.conf"

configure_firewall() {
    log "info" "开始配置防火墙"
    
    # 检测防火墙工具
    firewall=$(detect_firewall)
    log "info" "检测到防火墙工具: $firewall"
    
    # 安装防火墙工具（如果需要）
    if [ "$firewall" = "none" ]; then
        log "info" "未检测到防火墙工具，正在安装..."
        package_manager=$(detect_package_manager)
        
        case $(detect_os) in
            "Ubuntu"|"Debian")
                sudo $package_manager update && sudo $package_manager install -y ufw
                firewall="ufw"
                ;;
            "CentOS"|"Red Hat Enterprise Linux"|"Fedora")
                sudo $package_manager install -y firewalld
                firewall="firewalld"
                ;;
            *)
                sudo $package_manager install -y iptables
                firewall="iptables"
                ;;
        esac
        
        log "info" "已安装防火墙工具: $firewall"
    fi
    
    # 配置防火墙规则
    read -p "请输入要开放的端口 (空格分隔) [$OPEN_PORTS]: " ports
    ports=${ports:-$OPEN_PORTS}
    
    # 根据防火墙类型配置
    case $firewall in
        "ufw")
            configure_ufw "$ports"
            ;;
        "firewalld")
            configure_firewalld "$ports"
            ;;
        "iptables")
            configure_iptables "$ports"
            ;;
        *)
            error_exit "不支持的防火墙工具: $firewall"
            ;;
    esac
    
    # 启用防火墙
    if confirm "是否启用防火墙?" "$FIREWALL_ENABLED"; then
        case $firewall in
            "ufw")
                sudo ufw enable
                ;;
            "firewalld")
                sudo systemctl start firewalld
                sudo systemctl enable firewalld
                ;;
            "iptables")
                sudo systemctl start iptables
                sudo systemctl enable iptables
                ;;
        esac
        log "success" "防火墙已启用"
    else
        log "info" "防火墙未启用"
    fi
    
    # 查看防火墙状态
    log "info" "查看防火墙状态..."
    case $firewall in
        "ufw")
            sudo ufw status
            ;;
        "firewalld")
            sudo firewall-cmd --state
            sudo firewall-cmd --list-all
            ;;
        "iptables")
            sudo iptables -L
            ;;
    esac
    
    log "success" "防火墙配置完成"
}

configure_ufw() {
    local ports=$1
    
    log "info" "配置UFW防火墙..."
    
    # 重置UFW
    sudo ufw --force reset
    
    # 允许指定端口
    for port in $ports; do
        sudo ufw allow $port
        log "info" "已开放端口: $port"
    done
    
    # 允许SSH
    sudo ufw allow ssh
}

configure_firewalld() {
    local ports=$1
    
    log "info" "配置FirewallD防火墙..."
    
    # 重新加载FirewallD
    sudo firewall-cmd --reload
    
    # 允许指定端口
    for port in $ports; do
        sudo firewall-cmd --permanent --add-port=$port/tcp
        log "info" "已开放端口: $port"
    done
    
    # 允许SSH
    sudo firewall-cmd --permanent --add-service=ssh
    
    # 重新加载配置
    sudo firewall-cmd --reload
}

configure_iptables() {
    local ports=$1
    
    log "info" "配置iptables防火墙..."
    
    # 清空现有规则
    sudo iptables -F
    
    # 允许回环接口
    sudo iptables -A INPUT -i lo -j ACCEPT
    
    # 允许已建立的连接
    sudo iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT
    
    # 允许指定端口
    for port in $ports; do
        sudo iptables -A INPUT -p tcp --dport $port -j ACCEPT
        log "info" "已开放端口: $port"
    done
    
    # 允许SSH
    sudo iptables -A INPUT -p tcp --dport 22 -j ACCEPT
    
    # 默认拒绝所有入站连接
    sudo iptables -P INPUT DROP
    
    # 保存配置
    case $(detect_os) in
        "Ubuntu"|"Debian")
            sudo iptables-save > /etc/iptables/rules.v4
            ;;
        "CentOS"|"Red Hat Enterprise Linux"|"Fedora")
            sudo service iptables save
            ;;
    esac
}

# 主函数
if [ "$1" = "configure" ]; then
    configure_firewall
else
    echo "用法: $0 configure"
    exit 1
fi
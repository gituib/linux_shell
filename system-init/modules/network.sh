#!/bin/bash

# 网络配置模块

# 检查网络连接
check_network() {
    log_info "检查网络连接..."
    if ping -c 1 8.8.8.8 > /dev/null 2>&1; then
        log_success "网络连接正常"
        return 0
    else
        log_error "网络连接失败"
        return 1
    fi
}

# 配置静态IP
configure_static_ip() {
    log_info "配置静态IP..."
    
    read -p "请输入网络接口名称（如 eth0）: " interface
    read -p "请输入静态IP地址: " ip_address
    read -p "请输入子网掩码: " netmask
    read -p "请输入默认网关: " gateway
    
    # 备份原始配置文件
    if [ -f "/etc/network/interfaces" ]; then
        cp /etc/network/interfaces /etc/network/interfaces.bak
        log_info "已备份原始网络配置文件"
    fi
    
    # 写入新配置
    cat > /etc/network/interfaces << EOF
auto lo
iface lo inet loopback

auto $interface
iface $interface inet static
    address $ip_address
    netmask $netmask
    gateway $gateway
EOF
    
    log_success "静态IP配置完成"
}

# 配置DNS服务器
configure_dns() {
    log_info "配置DNS服务器..."
    
    read -p "请输入首选DNS服务器: " dns1
    read -p "请输入备用DNS服务器 (可选): " dns2
    
    # 备份原始配置文件
    if [ -f "/etc/resolv.conf" ]; then
        cp /etc/resolv.conf /etc/resolv.conf.bak
        log_info "已备份原始DNS配置文件"
    fi
    
    # 写入新配置
    cat > /etc/resolv.conf << EOF
nameserver $dns1
EOF
    
    if [ -n "$dns2" ]; then
        echo "nameserver $dns2" >> /etc/resolv.conf
    fi
    
    log_success "DNS配置完成"
}

# 重启网络服务
restart_network() {
    log_info "重启网络服务..."
    
    # 尝试不同的网络服务重启命令
    if command -v systemctl > /dev/null 2>&1; then
        systemctl restart networking
    elif command -v service > /dev/null 2>&1; then
        service networking restart
    else
        log_error "无法重启网络服务，请手动重启"
        return 1
    fi
    
    log_success "网络服务重启完成"
}

# 主配置函数
configure_network() {
    check_network
    
    read -p "是否配置静态IP？(y/n): " config_ip
    if [ "$config_ip" = "y" ] || [ "$config_ip" = "Y" ]; then
        configure_static_ip
    fi
    
    read -p "是否配置DNS服务器？(y/n): " config_dns
    if [ "$config_dns" = "y" ] || [ "$config_dns" = "Y" ]; then
        configure_dns
    fi
    
    read -p "是否重启网络服务？(y/n): " restart_net
    if [ "$restart_net" = "y" ] || [ "$restart_net" = "Y" ]; then
        restart_network
    fi
    
    log_success "网络配置完成"
}
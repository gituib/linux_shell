#!/bin/bash

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 日志函数
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# 检查是否以root用户运行
check_root() {
    if [ "$(id -u)" != "0" ]; then
        log_error "此脚本需要以root用户运行"
        exit 1
    fi
}

# 显示菜单
display_menu() {
    clear
    echo "========================================"
    echo "        系统初始化脚本"
    echo "========================================"
    echo ""
    echo "1. 网络配置"
    echo "2. SSH服务配置"
    echo "3. 密钥登录配置"
    echo "4. 系统更新"
    echo "5. 防火墙配置"
    echo "6. 全部执行"
    echo "0. 退出"
    echo ""
    echo "========================================"
}

# 执行网络配置
exec_network_config() {
    log_info "开始网络配置..."
    if [ -f "modules/network.sh" ]; then
        source "modules/network.sh"
        configure_network
    else
        log_error "网络配置模块不存在"
    fi
}

# 执行SSH服务配置
exec_ssh_config() {
    log_info "开始SSH服务配置..."
    if [ -f "modules/ssh.sh" ]; then
        source "modules/ssh.sh"
        configure_ssh
    else
        log_error "SSH配置模块不存在"
    fi
}

# 执行密钥登录配置
exec_keypair_config() {
    log_info "开始密钥登录配置..."
    if [ -f "modules/keypair.sh" ]; then
        source "modules/keypair.sh"
        configure_keypair
    else
        log_error "密钥登录配置模块不存在"
    fi
}

# 执行系统更新
exec_system_update() {
    log_info "开始系统更新..."
    if [ -f "modules/update.sh" ]; then
        source "modules/update.sh"
        update_system
    else
        log_error "系统更新模块不存在"
    fi
}

# 执行防火墙配置
exec_firewall_config() {
    log_info "开始防火墙配置..."
    if [ -f "modules/firewall.sh" ]; then
        source "modules/firewall.sh"
        configure_firewall
    else
        log_error "防火墙配置模块不存在"
    fi
}

# 执行全部功能
exec_all() {
    log_info "开始执行全部配置..."
    exec_network_config
    exec_ssh_config
    exec_keypair_config
    exec_system_update
    exec_firewall_config
    log_success "全部配置完成"
}

# 主函数
main() {
    check_root
    
    while true; do
        display_menu
        read -p "请选择要执行的操作: " choice
        
        case $choice in
            1)
                exec_network_config
                read -p "按Enter键返回菜单..."
                ;;
            2)
                exec_ssh_config
                read -p "按Enter键返回菜单..."
                ;;
            3)
                exec_keypair_config
                read -p "按Enter键返回菜单..."
                ;;
            4)
                exec_system_update
                read -p "按Enter键返回菜单..."
                ;;
            5)
                exec_firewall_config
                read -p "按Enter键返回菜单..."
                ;;
            6)
                exec_all
                read -p "按Enter键返回菜单..."
                ;;
            0)
                log_info "退出脚本"
                exit 0
                ;;
            *)
                log_warning "无效的选择，请重新输入"
                read -p "按Enter键继续..."
                ;;
        esac
    done
}

# 执行主函数
if [ "$0" = "$BASH_SOURCE" ]; then
    main
fi
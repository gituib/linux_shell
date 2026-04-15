#!/bin/bash

# 系统初始化主脚本

source "$(dirname "$0")/utils/common.sh"
source "$(dirname "$0")/utils/os-detect.sh"

# 显示菜单
display_menu() {
    echo_color "blue" "========================================"
    echo_color "blue" "        系统初始化脚本"
    echo_color "blue" "========================================"
    echo ""
    echo "1. 网络配置"
    echo "2. SSH服务配置"
    echo "3. 密钥登录配置"
    echo "4. 用户与权限管理"
    echo "5. 防火墙配置"
    echo "6. 系统更新与包管理"
    echo "7. 其他功能配置"
    echo "8. 退出"
    echo ""
}

# 主函数
main() {
    log "info" "系统初始化脚本启动"
    
    # 检测操作系统
    os=$(detect_os)
    os_version=$(detect_os_version)
    log "info" "当前系统: $os $os_version"
    
    while true; do
        display_menu
        
        read -p "请选择要执行的功能 (1-8): " choice
        
        case $choice in
            1)
                log "info" "执行网络配置..."
                "$(dirname "$0")/modules/network.sh" configure
                ;;
            2)
                log "info" "执行SSH服务配置..."
                "$(dirname "$0")/modules/ssh.sh" configure
                ;;
            3)
                log "info" "执行密钥登录配置..."
                "$(dirname "$0")/modules/key-auth.sh" configure
                ;;
            4)
                log "info" "执行用户与权限管理..."
                "$(dirname "$0")/modules/user.sh" manage
                ;;
            5)
                log "info" "执行防火墙配置..."
                "$(dirname "$0")/modules/firewall.sh" configure
                ;;
            6)
                log "info" "执行系统更新与包管理..."
                "$(dirname "$0")/modules/update.sh" update
                ;;
            7)
                log "info" "执行其他功能配置..."
                "$(dirname "$0")/modules/other.sh" configure
                ;;
            8)
                log "info" "退出系统初始化脚本"
                exit 0
                ;;
            *)
                log "error" "无效的选择，请重新输入"
                ;;
        esac
        
        echo ""
        read -p "按Enter键继续..." -n 1 -r
        echo ""
    done
}

# 检查是否以root权限运行
if [ "$(id -u)" -ne 0 ]; then
    log "warn" "建议以root权限运行此脚本"
    confirm "是否继续以当前用户运行?" "y" || exit 1
fi

# 运行主函数
main
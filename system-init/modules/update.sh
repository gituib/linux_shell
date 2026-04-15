#!/bin/bash

# 系统更新与包管理模块

source "$(dirname "$0")/../utils/common.sh"
source "$(dirname "$0")/../utils/os-detect.sh"
source "$(dirname "$0")/../config/default.conf"

update_system() {
    log "info" "开始系统更新与包管理"
    
    # 更新系统包
    if confirm "是否更新系统包?" "$UPDATE_PACKAGES"; then
        log "info" "更新系统包..."
        package_manager=$(detect_package_manager)
        
        case $package_manager in
            "apt")
                sudo apt-get update && sudo apt-get upgrade -y
                ;;
            "yum")
                sudo yum update -y
                ;;
            "dnf")
                sudo dnf update -y
                ;;
            *)
                error_exit "不支持的包管理器"
                ;;
        esac
        
        log "success" "系统包更新完成"
    fi
    
    # 安装常用软件包
    if confirm "是否安装常用软件包?" "$INSTALL_COMMON_PACKAGES"; then
        log "info" "安装常用软件包..."
        package_manager=$(detect_package_manager)
        
        case $package_manager in
            "apt")
                sudo apt-get install -y $COMMON_PACKAGES
                ;;
            "yum")
                sudo yum install -y $COMMON_PACKAGES
                ;;
            "dnf")
                sudo dnf install -y $COMMON_PACKAGES
                ;;
        esac
        
        log "success" "常用软件包安装完成"
    fi
    
    # 清理系统缓存
    log "info" "清理系统缓存..."
    package_manager=$(detect_package_manager)
    
    case $package_manager in
        "apt")
            sudo apt-get clean
            sudo apt-get autoclean
            ;;
        "yum")
            sudo yum clean all
            ;;
        "dnf")
            sudo dnf clean all
            ;;
    esac
    
    log "success" "系统缓存清理完成"
    
    # 优化系统性能
    if confirm "是否优化系统性能?" "y"; then
        log "info" "优化系统性能..."
        
        # 调整文件描述符限制
        if ! grep -q "* soft nofile 65536" /etc/security/limits.conf; then
            echo "* soft nofile 65536" | sudo tee -a /etc/security/limits.conf
            echo "* hard nofile 65536" | sudo tee -a /etc/security/limits.conf
        fi
        
        # 调整系统最大进程数
        if ! grep -q "* soft nproc 65536" /etc/security/limits.conf; then
            echo "* soft nproc 65536" | sudo tee -a /etc/security/limits.conf
            echo "* hard nproc 65536" | sudo tee -a /etc/security/limits.conf
        fi
        
        log "success" "系统性能优化完成"
    fi
    
    log "success" "系统更新与包管理完成"
}

# 主函数
if [ "$1" = "update" ]; then
    update_system
else
    echo "用法: $0 update"
    exit 1
fi
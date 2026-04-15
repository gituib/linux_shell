#!/bin/bash

# 用户与权限管理模块

source "$(dirname "$0")/../utils/common.sh"
source "$(dirname "$0")/../utils/os-detect.sh"
source "$(dirname "$0")/../config/default.conf"

manage_users() {
    log "info" "开始用户与权限管理"
    
    # 创建新用户
    read -p "请输入要创建的用户名 [$DEFAULT_USER]: " username
    username=${username:-$DEFAULT_USER}
    
    # 检查用户是否存在
    if id "$username" >/dev/null 2>&1; then
        log "warn" "用户 $username 已存在"
    else
        log "info" "创建用户 $username..."
        sudo useradd -m -s /bin/bash "$username"
        
        # 设置密码
        log "info" "设置用户密码..."
        sudo passwd "$username"
        
        if [ $? -eq 0 ]; then
            log "success" "用户 $username 创建成功"
        else
            log "error" "用户 $username 创建失败"
        fi
    fi
    
    # 配置sudo权限
    if confirm "是否为用户 $username 配置sudo权限?" "$DEFAULT_USER_SUDO"; then
        log "info" "配置sudo权限..."
        
        # 检查sudo组
        case $(detect_os) in
            "Ubuntu"|"Debian")
                sudo usermod -aG sudo "$username"
                ;;
            "CentOS"|"Red Hat Enterprise Linux"|"Fedora")
                sudo usermod -aG wheel "$username"
                ;;
        esac
        
        log "success" "已为用户 $username 配置sudo权限"
    fi
    
    # 管理用户组
    read -p "是否要管理用户组? (y/n) [n]: " manage_groups
    manage_groups=${manage_groups:-n}
    
    if [[ $manage_groups =~ ^[Yy]$ ]]; then
        read -p "请输入要创建的用户组名称: " groupname
        if [ -n "$groupname" ]; then
            # 检查组是否存在
            if grep -q "^$groupname:" /etc/group; then
                log "warn" "用户组 $groupname 已存在"
            else
                log "info" "创建用户组 $groupname..."
                sudo groupadd "$groupname"
                log "success" "用户组 $groupname 创建成功"
            fi
            
            # 将用户添加到组
            if confirm "是否将用户 $username 添加到组 $groupname?" "y"; then
                sudo usermod -aG "$groupname" "$username"
                log "success" "已将用户 $username 添加到组 $groupname"
            fi
        fi
    fi
    
    log "success" "用户与权限管理完成"
}

# 主函数
if [ "$1" = "manage" ]; then
    manage_users
else
    echo "用法: $0 manage"
    exit 1
fi
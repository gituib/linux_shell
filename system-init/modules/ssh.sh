#!/bin/bash

# SSH服务配置模块

source "$(dirname "$0")/../utils/common.sh"
source "$(dirname "$0")/../utils/os-detect.sh"
source "$(dirname "$0")/../config/default.conf"

configure_ssh() {
    log "info" "开始配置SSH服务"
    
    # 检测并安装SSH服务
    log "info" "检测SSH服务..."
    if ! command -v sshd >/dev/null 2>&1; then
        log "info" "SSH服务未安装，正在安装..."
        package_manager=$(detect_package_manager)
        
        case $package_manager in
            "apt")
                sudo apt-get update && sudo apt-get install -y openssh-server
                ;;
            "yum"|"dnf")
                sudo $package_manager install -y openssh-server
                ;;
            *)
                error_exit "不支持的包管理器"
                ;;
        esac
    else
        log "info" "SSH服务已安装"
    fi
    
    # 配置SSH端口
    read -p "请输入SSH端口 [$SSH_PORT]: " port
    port=${port:-$SSH_PORT}
    
    # 验证端口
    if ! validate_port "$port"; then
        error_exit "无效的端口号"
    fi
    
    # 配置是否允许root登录
    read -p "是否允许root登录 [$SSH_PERMIT_ROOT_LOGIN]: " permit_root
    permit_root=${permit_root:-$SSH_PERMIT_ROOT_LOGIN}
    
    # 配置是否允许密码认证
    read -p "是否允许密码认证 [$SSH_PASSWORD_AUTH]: " password_auth
    password_auth=${password_auth:-$SSH_PASSWORD_AUTH}
    
    # 备份SSH配置文件
    local ssh_config="/etc/ssh/sshd_config"
    backup_file "$ssh_config"
    
    # 编写新配置
    cat > "$ssh_config" << EOF
# SSH服务配置
Port $port
PermitRootLogin $permit_root
PasswordAuthentication $password_auth
ChallengeResponseAuthentication no
UsePAM yes
X11Forwarding yes
PrintMotd no
AcceptEnv LANG LC_*
Subsystem       sftp    /usr/lib/openssh/sftp-server
EOF
    
    log "info" "已更新SSH配置文件"
    
    # 重启SSH服务
    log "info" "重启SSH服务..."
    sudo systemctl restart sshd
    
    # 检查SSH服务状态
    if sudo systemctl is-active sshd >/dev/null 2>&1; then
        log "success" "SSH服务启动成功"
    else
        log "error" "SSH服务启动失败"
    fi
    
    log "success" "SSH服务配置完成"
}

# 主函数
if [ "$1" = "configure" ]; then
    configure_ssh
else
    echo "用法: $0 configure"
    exit 1
fi
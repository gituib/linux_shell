#!/bin/bash

# 密钥登录配置模块

source "$(dirname "$0")/../utils/common.sh"
source "$(dirname "$0")/../utils/os-detect.sh"

configure_key_auth() {
    log "info" "开始配置密钥登录"
    
    # 生成SSH密钥对
    read -p "请输入密钥保存路径 [~/.ssh/id_rsa]: " key_path
    key_path=${key_path:-~/.ssh/id_rsa}
    
    # 创建.ssh目录
    mkdir -p $(dirname "$key_path")
    
    # 生成密钥对
    log "info" "生成SSH密钥对..."
    ssh-keygen -t rsa -b 4096 -f "$key_path" -N ""
    
    if [ $? -eq 0 ]; then
        log "success" "密钥对生成成功: $key_path"
    else
        error_exit "密钥对生成失败"
    fi
    
    # 配置authorized_keys
    read -p "请输入要配置的用户名 [当前用户]: " user
    user=${user:-$USER}
    
    local authorized_keys="/home/$user/.ssh/authorized_keys"
    mkdir -p $(dirname "$authorized_keys")
    
    # 复制公钥到authorized_keys
    cat "$key_path.pub" >> "$authorized_keys"
    chmod 600 "$authorized_keys"
    chown $user:$user "$authorized_keys"
    
    log "info" "已配置authorized_keys文件"
    
    # 询问是否禁用密码登录
    if confirm "是否禁用密码登录?" "n"; then
        # 修改SSH配置
        local ssh_config="/etc/ssh/sshd_config"
        backup_file "$ssh_config"
        
        # 禁用密码登录
        sed -i 's/^PasswordAuthentication.*/PasswordAuthentication no/' "$ssh_config"
        
        # 重启SSH服务
        log "info" "重启SSH服务..."
        sudo systemctl restart sshd
        
        log "info" "已禁用密码登录"
    fi
    
    # 测试密钥登录
    log "info" "测试密钥登录..."
    if ssh -i "$key_path" localhost 'echo Test successful'; then
        log "success" "密钥登录测试成功"
    else
        log "warn" "密钥登录测试失败，请检查配置"
    fi
    
    log "success" "密钥登录配置完成"
    log "info" "私钥文件: $key_path"
    log "info" "公钥文件: $key_path.pub"
}

# 主函数
if [ "$1" = "configure" ]; then
    configure_key_auth
else
    echo "用法: $0 configure"
    exit 1
fi
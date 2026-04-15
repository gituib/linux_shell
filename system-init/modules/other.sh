#!/bin/bash

# 其他功能模块

source "$(dirname "$0")/../utils/common.sh"
source "$(dirname "$0")/../utils/os-detect.sh"

configure_other() {
    log "info" "开始配置其他功能"
    
    # 系统时间同步配置
    if confirm "是否配置系统时间同步?" "y"; then
        log "info" "配置系统时间同步..."
        
        # 安装ntp服务
        package_manager=$(detect_package_manager)
        
        case $package_manager in
            "apt")
                sudo apt-get update && sudo apt-get install -y ntp
                ;;
            "yum"|"dnf")
                sudo $package_manager install -y ntp
                ;;
        esac
        
        # 启动并启用ntp服务
        sudo systemctl start ntp
        sudo systemctl enable ntp
        
        # 同步时间
        sudo ntpdate pool.ntp.org
        
        log "success" "系统时间同步配置完成"
    fi
    
    # 磁盘分区与挂载
    if confirm "是否配置磁盘分区与挂载?" "n"; then
        log "info" "配置磁盘分区与挂载..."
        
        # 显示磁盘信息
        log "info" "磁盘信息:"
        sudo fdisk -l
        
        # 提示用户手动配置
        log "info" "请使用 fdisk 命令手动配置磁盘分区"
        log "info" "然后使用 mount 命令挂载分区"
        log "info" "最后更新 /etc/fstab 文件以实现开机自动挂载"
        
        log "success" "磁盘分区与挂载配置提示完成"
    fi
    
    # 系统安全加固
    if confirm "是否进行系统安全加固?" "y"; then
        log "info" "进行系统安全加固..."
        
        # 禁用不必要的服务
        log "info" "禁用不必要的服务..."
        services_to_disable="avahi-daemon bluetooth cups"
        
        for service in $services_to_disable; do
            if sudo systemctl status $service >/dev/null 2>&1; then
                sudo systemctl stop $service
                sudo systemctl disable $service
                log "info" "已禁用服务: $service"
            fi
        done
        
        # 设置密码策略
        log "info" "设置密码策略..."
        if [ -f /etc/login.defs ]; then
            sudo sed -i 's/^PASS_MAX_DAYS.*/PASS_MAX_DAYS   90/' /etc/login.defs
            sudo sed -i 's/^PASS_MIN_DAYS.*/PASS_MIN_DAYS   7/' /etc/login.defs
            sudo sed -i 's/^PASS_WARN_AGE.*/PASS_WARN_AGE   7/' /etc/login.defs
        fi
        
        log "success" "系统安全加固完成"
    fi
    
    # 自定义脚本执行
    if confirm "是否执行自定义脚本?" "n"; then
        read -p "请输入自定义脚本路径: " script_path
        
        if [ -f "$script_path" ] && [ -x "$script_path" ]; then
            log "info" "执行自定义脚本: $script_path"
            bash "$script_path"
            log "success" "自定义脚本执行完成"
        else
            log "error" "自定义脚本不存在或不可执行"
        fi
    fi
    
    log "success" "其他功能配置完成"
}

# 主函数
if [ "$1" = "configure" ]; then
    configure_other
else
    echo "用法: $0 configure"
    exit 1
fi
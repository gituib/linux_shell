#!/bin/bash

# 通用工具函数

# 日志记录函数
log() {
    local level=$1
    local message=$2
    local timestamp=$(date +"%Y-%m-%d %H:%M:%S")
    
    case $level in
        "info")
            echo -e "[INFO] $timestamp: $message"
            ;;
        "warn")
            echo -e "[WARN] $timestamp: $message"
            ;;
        "error")
            echo -e "[ERROR] $timestamp: $message"
            ;;
        "success")
            echo -e "[SUCCESS] $timestamp: $message"
            ;;
        *)
            echo -e "[UNKNOWN] $timestamp: $message"
            ;;
    esac
}

# 错误处理函数
error_exit() {
    local message=$1
    log "error" "$message"
    exit 1
}

# 颜色输出函数
echo_color() {
    local color=$1
    local message=$2
    
    case $color in
        "red")
            echo -e "\033[31m$message\033[0m"
            ;;
        "green")
            echo -e "\033[32m$message\033[0m"
            ;;
        "yellow")
            echo -e "\033[33m$message\033[0m"
            ;;
        "blue")
            echo -e "\033[34m$message\033[0m"
            ;;
        *)
            echo "$message"
            ;;
    esac
}

# 用户输入验证函数
validate_ip() {
    local ip=$1
    local regex='^([0-9]{1,3}\.){3}[0-9]{1,3}$'
    
    if [[ $ip =~ $regex ]]; then
        return 0
    else
        return 1
    fi
}

validate_port() {
    local port=$1
    
    if [[ $port =~ ^[0-9]+$ ]] && [ $port -ge 1 ] && [ $port -le 65535 ]; then
        return 0
    else
        return 1
    fi
}

# 备份文件函数
backup_file() {
    local file=$1
    local backup_file="$file.bak.$(date +"%Y%m%d%H%M%S")"
    
    if [ -f "$file" ]; then
        cp "$file" "$backup_file"
        log "info" "备份文件: $file -> $backup_file"
        return 0
    else
        log "warn" "文件不存在: $file"
        return 1
    fi
}

# 等待用户确认
confirm() {
    local message=$1
    local default=${2:-"y"}
    
    read -p "$message [${default^^}/n]: " response
    response=${response:-$default}
    
    if [[ $response =~ ^[Yy]$ ]]; then
        return 0
    else
        return 1
    fi
}
#!/bin/bash

# SSH服务配置#!/bin/bash

# SSH服务配置模块

# 检查SSH服务是否安装
check_ssh_installed() {
#!/bin/bash

# SSH服务配置模块

# 检查SSH服务是否安装
check_ssh_installed() {
    log_info "检查SSH服务是否安装..."
    if command -v sshd > /#!/bin/bash

# SSH服务配置模块

# 检查SSH服务是否安装
check_ssh_installed() {
    log_info "检查SSH服务是否安装..."
    if command -v sshd > /dev/null 2>&1; then
#!/bin/bash

# SSH服务配置模块

# 检查SSH服务是否安装
check_ssh_installed() {
    log_info "检查SSH服务是否安装..."
    if command -v sshd > /dev/null 2>&1; then
        log_success "SSH服务已安装"
        return 0
    else
        log_error#!/bin/bash

# SSH服务配置模块

# 检查SSH服务是否安装
check_ssh_installed() {
    log_info "检查SSH服务是否安装..."
    if command -v sshd > /dev/null 2>&1; then
        log_success "SSH服务已安装"
        return 0
    else
        log_error "SSH服务未安装"
        return 1
    fi
}

##!/bin/bash

# SSH服务配置模块

# 检查SSH服务是否安装
check_ssh_installed() {
    log_info "检查SSH服务是否安装..."
    if command -v sshd > /dev/null 2>&1; then
        log_success "SSH服务已安装"
        return 0
    else
        log_error "SSH服务未安装"
        return 1
    fi
}

# 安装SSH服务
install_ssh() {
    log_info "安装SSH服务..."
#!/bin/bash

# SSH服务配置模块

# 检查SSH服务是否安装
check_ssh_installed() {
    log_info "检查SSH服务是否安装..."
    if command -v sshd > /dev/null 2>&1; then
        log_success "SSH服务已安装"
        return 0
    else
        log_error "SSH服务未安装"
        return 1
    fi
}

# 安装SSH服务
install_ssh() {
    log_info "安装SSH服务..."
    
    # 检测包管理器并安装
    if command -v apt-get >#!/bin/bash

# SSH服务配置模块

# 检查SSH服务是否安装
check_ssh_installed() {
    log_info "检查SSH服务是否安装..."
    if command -v sshd > /dev/null 2>&1; then
        log_success "SSH服务已安装"
        return 0
    else
        log_error "SSH服务未安装"
        return 1
    fi
}

# 安装SSH服务
install_ssh() {
    log_info "安装SSH服务..."
    
    # 检测包管理器并安装
    if command -v apt-get > /dev/null 2>&1; then
        apt-get update && apt-get install -y#!/bin/bash

# SSH服务配置模块

# 检查SSH服务是否安装
check_ssh_installed() {
    log_info "检查SSH服务是否安装..."
    if command -v sshd > /dev/null 2>&1; then
        log_success "SSH服务已安装"
        return 0
    else
        log_error "SSH服务未安装"
        return 1
    fi
}

# 安装SSH服务
install_ssh() {
    log_info "安装SSH服务..."
    
    # 检测包管理器并安装
    if command -v apt-get > /dev/null 2>&1; then
        apt-get update && apt-get install -y openssh-server
    elif command -v yum > /dev/null 2>&1; then#!/bin/bash

# SSH服务配置模块

# 检查SSH服务是否安装
check_ssh_installed() {
    log_info "检查SSH服务是否安装..."
    if command -v sshd > /dev/null 2>&1; then
        log_success "SSH服务已安装"
        return 0
    else
        log_error "SSH服务未安装"
        return 1
    fi
}

# 安装SSH服务
install_ssh() {
    log_info "安装SSH服务..."
    
    # 检测包管理器并安装
    if command -v apt-get > /dev/null 2>&1; then
        apt-get update && apt-get install -y openssh-server
    elif command -v yum > /dev/null 2>&1; then
        yum install -y openssh-server
    elif command -v dnf > /dev
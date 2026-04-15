# 系统初始化脚本项目实现计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 创建一个模块化的系统初始化脚本集合，支持多种Linux发行版，包含网络配置、SSH服务配置、密钥登录配置等功能。

**Architecture:** 采用模块化脚本集合架构，主脚本作为入口点调用各功能模块，工具函数提供通用功能，配置文件存储默认设置。

**Tech Stack:** Bash脚本，Linux命令行工具，SSH，防火墙工具（iptables/ufw/firewalld）。

---

## 目录结构

```
system-init/
├── init.sh           # 主脚本
├── modules/          # 功能模块目录
│   ├── network.sh    # 网络配置模块
│   ├── ssh.sh        # SSH服务配置模块
│   ├── key-auth.sh   # 密钥登录配置模块
│   ├── user.sh       # 用户与权限管理模块
│   ├── firewall.sh   # 防火墙配置模块
│   ├── update.sh     # 系统更新与包管理模块
│   └── other.sh      # 其他功能模块
├── utils/            # 工具函数目录
│   ├── common.sh     # 通用工具函数
│   └── os-detect.sh  # 操作系统检测工具
└── config/           # 配置文件目录
    └── default.conf  # 默认配置文件
```

---

### Task 1: 创建项目目录结构

**Files:**
- Create: `system-init/`
- Create: `system-init/modules/`
- Create: `system-init/utils/`
- Create: `system-init/config/`

- [ ] **Step 1: 创建主目录**

```bash
mkdir -p system-init/modules system-init/utils system-init/config
```

- [ ] **Step 2: 确认目录结构**

```bash
ls -la system-init/
```
Expected: 显示创建的目录结构

- [ ] **Step 3: Commit**

```bash
git add system-init/
git commit -m "feat: create project directory structure"
```

---

### Task 2: 创建工具函数 - 操作系统检测

**Files:**
- Create: `system-init/utils/os-detect.sh`

- [ ] **Step 1: 编写操作系统检测脚本**

```bash
#!/bin/bash

# 操作系统检测工具

detect_os() {
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        OS=$NAME
        VER=$VERSION_ID
    elif type lsb_release >/dev/null 2>&1; then
        OS=$(lsb_release -si)
        VER=$(lsb_release -sr)
    elif [ -f /etc/lsb-release ]; then
        . /etc/lsb-release
        OS=$DISTRIB_ID
        VER=$DISTRIB_RELEASE
    elif [ -f /etc/debian_version ]; then
        OS=Debian
        VER=$(cat /etc/debian_version)
    elif [ -f /etc/redhat-release ]; then
        OS=$(cat /etc/redhat-release | cut -d ' ' -f 1)
        VER=$(cat /etc/redhat-release | grep -oP '\d+\.\d+')
    else
        OS=$(uname -s)
        VER=$(uname -r)
    fi
    
    echo "$OS"
}

detect_os_version() {
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        VER=$VERSION_ID
    elif type lsb_release >/dev/null 2>&1; then
        VER=$(lsb_release -sr)
    elif [ -f /etc/lsb-release ]; then
        . /etc/lsb-release
        VER=$DISTRIB_RELEASE
    elif [ -f /etc/debian_version ]; then
        VER=$(cat /etc/debian_version)
    elif [ -f /etc/redhat-release ]; then
        VER=$(cat /etc/redhat-release | grep -oP '\d+\.\d+')
    else
        VER=$(uname -r)
    fi
    
    echo "$VER"
}

# 检测包管理器
detect_package_manager() {
    if command -v apt-get >/dev/null 2>&1; then
        echo "apt"
    elif command -v yum >/dev/null 2>&1; then
        echo "yum"
    elif command -v dnf >/dev/null 2>&1; then
        echo "dnf"
    else
        echo "unknown"
    fi
}

# 检测防火墙工具
detect_firewall() {
    if command -v ufw >/dev/null 2>&1; then
        echo "ufw"
    elif command -v firewalld >/dev/null 2>&1; then
        echo "firewalld"
    elif command -v iptables >/dev/null 2>&1; then
        echo "iptables"
    else
        echo "none"
    fi
}
```

- [ ] **Step 2: 设置执行权限**

```bash
chmod +x system-init/utils/os-detect.sh
```

- [ ] **Step 3: 测试脚本**

```bash
source system-init/utils/os-detect.sh
echo "OS: $(detect_os)"
echo "Version: $(detect_os_version)"
echo "Package Manager: $(detect_package_manager)"
echo "Firewall: $(detect_firewall)"
```
Expected: 显示当前系统信息

- [ ] **Step 4: Commit**

```bash
git add system-init/utils/os-detect.sh
git commit -m "feat: add OS detection utility"
```

---

### Task 3: 创建工具函数 - 通用工具

**Files:**
- Create: `system-init/utils/common.sh`

- [ ] **Step 1: 编写通用工具函数**

```bash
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
```

- [ ] **Step 2: 设置执行权限**

```bash
chmod +x system-init/utils/common.sh
```

- [ ] **Step 3: 测试脚本**

```bash
source system-init/utils/common.sh
log "info" "测试信息日志"
log "warn" "测试警告日志"
log "error" "测试错误日志"
log "success" "测试成功日志"
echo_color "red" "红色文本"
echo_color "green" "绿色文本"
validate_ip "192.168.1.1" && echo "IP有效" || echo "IP无效"
validate_port "22" && echo "端口有效" || echo "端口无效"
```
Expected: 显示各种测试输出

- [ ] **Step 4: Commit**

```bash
git add system-init/utils/common.sh
git commit -m "feat: add common utility functions"
```

---

### Task 4: 创建配置文件

**Files:**
- Create: `system-init/config/default.conf`

- [ ] **Step 1: 编写默认配置文件**

```bash
# 默认配置文件

# 网络配置
NETWORK_INTERFACE="eth0"
STATIC_IP="192.168.1.100"
NETMASK="255.255.255.0"
GATEWAY="192.168.1.1"
DNS_SERVERS="8.8.8.8 8.8.4.4"

# SSH配置
SSH_PORT="22"
SSH_PERMIT_ROOT_LOGIN="no"
SSH_PASSWORD_AUTH="yes"

# 防火墙配置
FIREWALL_ENABLED="yes"
OPEN_PORTS="22 80 443"

# 系统更新配置
UPDATE_PACKAGES="yes"
INSTALL_COMMON_PACKAGES="yes"
COMMON_PACKAGES="vim wget curl git unzip"

# 用户配置
DEFAULT_USER="admin"
DEFAULT_USER_SUDO="yes"
```

- [ ] **Step 2: Commit**

```bash
git add system-init/config/default.conf
git commit -m "feat: add default configuration file"
```

---

### Task 5: 创建网络配置模块

**Files:**
- Create: `system-init/modules/network.sh`

- [ ] **Step 1: 编写网络配置脚本**

```bash
#!/bin/bash

# 网络配置模块

source "$(dirname "$0")/../utils/common.sh"
source "$(dirname "$0")/../utils/os-detect.sh"
source "$(dirname "$0")/../config/default.conf"

configure_network() {
    log "info" "开始配置网络"
    
    # 检测网络接口
    log "info" "检测网络接口..."
    interfaces=$(ip link show | grep "^[0-9]: " | cut -d' ' -f2 | tr -d :) 
    log "info" "可用网络接口: $interfaces"
    
    # 选择网络接口
    read -p "请选择要配置的网络接口 [$NETWORK_INTERFACE]: " interface
    interface=${interface:-$NETWORK_INTERFACE}
    
    # 配置静态IP
    read -p "请输入静态IP地址 [$STATIC_IP]: " ip
    ip=${ip:-$STATIC_IP}
    
    read -p "请输入子网掩码 [$NETMASK]: " netmask
    netmask=${netmask:-$NETMASK}
    
    read -p "请输入网关地址 [$GATEWAY]: " gateway
    gateway=${gateway:-$GATEWAY}
    
    read -p "请输入DNS服务器 (空格分隔) [$DNS_SERVERS]: " dns
    dns=${dns:-$DNS_SERVERS}
    
    # 验证IP地址
    if ! validate_ip "$ip"; then
        error_exit "无效的IP地址"
    fi
    
    if ! validate_ip "$gateway"; then
        error_exit "无效的网关地址"
    fi
    
    # 根据操作系统类型配置网络
    os=$(detect_os)
    log "info" "当前操作系统: $os"
    
    case $os in
        "Ubuntu"|"Debian")
            configure_network_debian "$interface" "$ip" "$netmask" "$gateway" "$dns"
            ;;
        "CentOS"|"Red Hat Enterprise Linux"|"Fedora")
            configure_network_rhel "$interface" "$ip" "$netmask" "$gateway" "$dns"
            ;;
        *)
            error_exit "不支持的操作系统: $os"
            ;;
    esac
    
    # 重启网络服务
    log "info" "重启网络服务..."
    case $os in
        "Ubuntu"|"Debian")
            sudo systemctl restart networking
            ;;
        "CentOS"|"Red Hat Enterprise Linux"|"Fedora")
            sudo systemctl restart network
            ;;
    esac
    
    # 测试网络连接
    log "info" "测试网络连接..."
    if ping -c 3 8.8.8.8 >/dev/null 2>&1; then
        log "success" "网络连接测试成功"
    else
        log "error" "网络连接测试失败"
    fi
    
    log "success" "网络配置完成"
}

configure_network_debian() {
    local interface=$1
    local ip=$2
    local netmask=$3
    local gateway=$4
    local dns=$5
    
    local config_file="/etc/network/interfaces"
    
    # 备份配置文件
    backup_file "$config_file"
    
    # 编写新配置
    cat > "$config_file" << EOF
# This file describes the network interfaces available on your system
# and how to activate them. For more information, see interfaces(5).

source /etc/network/interfaces.d/*

# The loopback network interface
auto lo
iface lo inet loopback

# The primary network interface
auto $interface
iface $interface inet static
    address $ip
    netmask $netmask
    gateway $gateway
    dns-nameservers $dns
EOF
    
    log "info" "已配置Debian网络: $interface"
}

configure_network_rhel() {
    local interface=$1
    local ip=$2
    local netmask=$3
    local gateway=$4
    local dns=$5
    
    local config_file="/etc/sysconfig/network-scripts/ifcfg-$interface"
    
    # 备份配置文件
    backup_file "$config_file"
    
    # 编写新配置
    cat > "$config_file" << EOF
TYPE=Ethernet
PROXY_METHOD=none
BROWSER_ONLY=no
BOOTPROTO=static
DEFROUTE=yes
IPV4_FAILURE_FATAL=no
IPV6INIT=yes
IPV6_AUTOCONF=yes
IPV6_DEFROUTE=yes
IPV6_FAILURE_FATAL=no
IPV6_ADDR_GEN_MODE=stable-privacy
NAME=$interface
UUID=$(uuidgen)
DEVICE=$interface
ONBOOT=yes
IPADDR=$ip
NETMASK=$netmask
GATEWAY=$gateway
DNS1=$(echo $dns | cut -d' ' -f1)
EOF
    
    # 配置DNS
    local dns_file="/etc/resolv.conf"
    backup_file "$dns_file"
    
    cat > "$dns_file" << EOF
nameserver $dns
EOF
    
    log "info" "已配置RHEL网络: $interface"
}

# 主函数
if [ "$1" = "configure" ]; then
    configure_network
else
    echo "用法: $0 configure"
    exit 1
fi
```

- [ ] **Step 2: 设置执行权限**

```bash
chmod +x system-init/modules/network.sh
```

- [ ] **Step 3: Commit**

```bash
git add system-init/modules/network.sh
git commit -m "feat: add network configuration module"
```

---

### Task 6: 创建SSH服务配置模块

**Files:**
- Create: `system-init/modules/ssh.sh`

- [ ] **Step 1: 编写SSH配置脚本**

```bash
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
```

- [ ] **Step 2: 设置执行权限**

```bash
chmod +x system-init/modules/ssh.sh
```

- [ ] **Step 3: Commit**

```bash
git add system-init/modules/ssh.sh
git commit -m "feat: add SSH configuration module"
```

---

### Task 7: 创建密钥登录配置模块

**Files:**
- Create: `system-init/modules/key-auth.sh`

- [ ] **Step 1: 编写密钥登录配置脚本**

```bash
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
```

- [ ] **Step 2: 设置执行权限**

```bash
chmod +x system-init/modules/key-auth.sh
```

- [ ] **Step 3: Commit**

```bash
git add system-init/modules/key-auth.sh
git commit -m "feat: add key authentication module"
```

---

### Task 8: 创建用户与权限管理模块

**Files:**
- Create: `system-init/modules/user.sh`

- [ ] **Step 1: 编写用户管理脚本**

```bash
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
```

- [ ] **Step 2: 设置执行权限**

```bash
chmod +x system-init/modules/user.sh
```

- [ ] **Step 3: Commit**

```bash
git add system-init/modules/user.sh
git commit -m "feat: add user management module"
```

---

### Task 9: 创建防火墙配置模块

**Files:**
- Create: `system-init/modules/firewall.sh`

- [ ] **Step 1: 编写防火墙配置脚本**

```bash
#!/bin/bash

# 防火墙配置模块

source "$(dirname "$0")/../utils/common.sh"
source "$(dirname "$0")/../utils/os-detect.sh"
source "$(dirname "$0")/../config/default.conf"

configure_firewall() {
    log "info" "开始配置防火墙"
    
    # 检测防火墙工具
    firewall=$(detect_firewall)
    log "info" "检测到防火墙工具: $firewall"
    
    # 安装防火墙工具（如果需要）
    if [ "$firewall" = "none" ]; then
        log "info" "未检测到防火墙工具，正在安装..."
        package_manager=$(detect_package_manager)
        
        case $(detect_os) in
            "Ubuntu"|"Debian")
                sudo $package_manager update && sudo $package_manager install -y ufw
                firewall="ufw"
                ;;
            "CentOS"|"Red Hat Enterprise Linux"|"Fedora")
                sudo $package_manager install -y firewalld
                firewall="firewalld"
                ;;
            *)
                sudo $package_manager install -y iptables
                firewall="iptables"
                ;;
        esac
        
        log "info" "已安装防火墙工具: $firewall"
    fi
    
    # 配置防火墙规则
    read -p "请输入要开放的端口 (空格分隔) [$OPEN_PORTS]: " ports
    ports=${ports:-$OPEN_PORTS}
    
    # 根据防火墙类型配置
    case $firewall in
        "ufw")
            configure_ufw "$ports"
            ;;
        "firewalld")
            configure_firewalld "$ports"
            ;;
        "iptables")
            configure_iptables "$ports"
            ;;
        *)
            error_exit "不支持的防火墙工具: $firewall"
            ;;
    esac
    
    # 启用防火墙
    if confirm "是否启用防火墙?" "$FIREWALL_ENABLED"; then
        case $firewall in
            "ufw")
                sudo ufw enable
                ;;
            "firewalld")
                sudo systemctl start firewalld
                sudo systemctl enable firewalld
                ;;
            "iptables")
                sudo systemctl start iptables
                sudo systemctl enable iptables
                ;;
        esac
        log "success" "防火墙已启用"
    else
        log "info" "防火墙未启用"
    fi
    
    # 查看防火墙状态
    log "info" "查看防火墙状态..."
    case $firewall in
        "ufw")
            sudo ufw status
            ;;
        "firewalld")
            sudo firewall-cmd --state
            sudo firewall-cmd --list-all
            ;;
        "iptables")
            sudo iptables -L
            ;;
    esac
    
    log "success" "防火墙配置完成"
}

configure_ufw() {
    local ports=$1
    
    log "info" "配置UFW防火墙..."
    
    # 重置UFW
    sudo ufw --force reset
    
    # 允许指定端口
    for port in $ports; do
        sudo ufw allow $port
        log "info" "已开放端口: $port"
    done
    
    # 允许SSH
    sudo ufw allow ssh
}

configure_firewalld() {
    local ports=$1
    
    log "info" "配置FirewallD防火墙..."
    
    # 重新加载FirewallD
    sudo firewall-cmd --reload
    
    # 允许指定端口
    for port in $ports; do
        sudo firewall-cmd --permanent --add-port=$port/tcp
        log "info" "已开放端口: $port"
    done
    
    # 允许SSH
    sudo firewall-cmd --permanent --add-service=ssh
    
    # 重新加载配置
    sudo firewall-cmd --reload
}

configure_iptables() {
    local ports=$1
    
    log "info" "配置iptables防火墙..."
    
    # 清空现有规则
    sudo iptables -F
    
    # 允许回环接口
    sudo iptables -A INPUT -i lo -j ACCEPT
    
    # 允许已建立的连接
    sudo iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT
    
    # 允许指定端口
    for port in $ports; do
        sudo iptables -A INPUT -p tcp --dport $port -j ACCEPT
        log "info" "已开放端口: $port"
    done
    
    # 允许SSH
    sudo iptables -A INPUT -p tcp --dport 22 -j ACCEPT
    
    # 默认拒绝所有入站连接
    sudo iptables -P INPUT DROP
    
    # 保存配置
    case $(detect_os) in
        "Ubuntu"|"Debian")
            sudo iptables-save > /etc/iptables/rules.v4
            ;;
        "CentOS"|"Red Hat Enterprise Linux"|"Fedora")
            sudo service iptables save
            ;;
    esac
}

# 主函数
if [ "$1" = "configure" ]; then
    configure_firewall
else
    echo "用法: $0 configure"
    exit 1
fi
```

- [ ] **Step 2: 设置执行权限**

```bash
chmod +x system-init/modules/firewall.sh
```

- [ ] **Step 3: Commit**

```bash
git add system-init/modules/firewall.sh
git commit -m "feat: add firewall configuration module"
```

---

### Task 10: 创建系统更新与包管理模块

**Files:**
- Create: `system-init/modules/update.sh`

- [ ] **Step 1: 编写系统更新脚本**

```bash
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
```

- [ ] **Step 2: 设置执行权限**

```bash
chmod +x system-init/modules/update.sh
```

- [ ] **Step 3: Commit**

```bash
git add system-init/modules/update.sh
git commit -m "feat: add system update module"
```

---

### Task 11: 创建其他功能模块

**Files:**
- Create: `system-init/modules/other.sh`

- [ ] **Step 1: 编写其他功能脚本**

```bash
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
```

- [ ] **Step 2: 设置执行权限**

```bash
chmod +x system-init/modules/other.sh
```

- [ ] **Step 3: Commit**

```bash
git add system-init/modules/other.sh
git commit -m "feat: add other functions module"
```

---

### Task 12: 创建主脚本

**Files:**
- Create: `system-init/init.sh`

- [ ] **Step 1: 编写主脚本**

```bash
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
```

- [ ] **Step 2: 设置执行权限**

```bash
chmod +x system-init/init.sh
```

- [ ] **Step 3: Commit**

```bash
git add system-init/init.sh
git commit -m "feat: add main initialization script"
```

---

### Task 13: 测试整个系统

**Files:**
- N/A

- [ ] **Step 1: 运行主脚本**

```bash
cd system-init && ./init.sh
```
Expected: 显示菜单并可选择执行各项功能

- [ ] **Step 2: 测试各功能模块**

测试网络配置、SSH服务配置、密钥登录配置等功能

- [ ] **Step 3: 验证脚本在不同系统上的兼容性**

在Ubuntu、Debian、CentOS等系统上测试脚本

- [ ] **Step 4: Commit**

```bash
git add .
git commit -m "feat: complete system init script project"
```

---

## 执行选项

**Plan complete and saved to `docs/superpowers/plans/2026-04-15-system-init-script-implementation.md`. Two execution options:**

**1. Subagent-Driven (recommended)** - I dispatch a fresh subagent per task, review between tasks, fast iteration

**2. Inline Execution** - Execute tasks in this session using executing-plans, batch execution with checkpoints

**Which approach?**
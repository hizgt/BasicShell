#!/bin/bash

# ==============================================================================
# Docker 和 Docker Compose 安装脚本
#
# 这个脚本会在基于 Debian/Ubuntu 的系统上自动安装 Docker Engine,
# Docker Compose, 并应用一个自定义的 Docker 守护进程配置。
#
# 使用方法:
# 1. 保存这个脚本为 install_docker.sh
# 2. 给脚本添加执行权限: chmod +x install_docker.sh
# 3. 以 root 权限运行脚本: sudo ./install_docker.sh
# ==============================================================================

# 如果任何命令执行失败，立即退出脚本
set -e

# --- 权限检查 ---
if [ "$(id -u)" -ne 0 ]; then
  echo "请使用 sudo 或以 root 用户身份运行此脚本。"
  exit 1
fi

echo "--- 开始安装 Docker 和 Docker Compose ---"

# --- 步骤 1: 安装必要的工具并更新软件包列表 ---
echo "--> 步骤 1/7: 更新软件包列表并安装依赖..."
apt-get update
apt-get install -y apt-transport-https ca-certificates curl software-properties-common gnupg lsb-release

# --- 步骤 2: 添加 Docker 的官方 GPG 密钥 ---
echo "--> 步骤 2/7: 添加 Docker 的 GPG 密钥..."
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
chmod a+r /etc/apt/keyrings/docker.gpg

# --- 步骤 3: 设置 Docker 的 APT 仓库 ---
echo "--> 步骤 3/7: 设置 Docker 的 APT 仓库..."
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  tee /etc/apt/sources.list.d/docker.list > /dev/null

# --- 步骤 4: 安装 Docker Engine ---
echo "--> 步骤 4/7: 安装 Docker Engine..."
apt-get update
apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

# 验证 Docker 是否成功安装并正在运行
echo "--> 验证 Docker 服务状态..."
systemctl status docker --no-pager

# --- 步骤 5: 安装独立的 Docker Compose ---
# 注意：上面的步骤已经安装了 `docker-compose-plugin` (使用 `docker compose` 命令)。
# 以下步骤将安装独立的 `docker-compose` (V1/V2) 命令。
echo "--> 步骤 5/7: 安装独立的 Docker Compose v2.39.2..."
COMPOSE_VERSION="v2.39.2"
curl -L "https://github.com/docker/compose/releases/download/${COMPOSE_VERSION}/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose

# 验证 docker-compose 版本
echo "--> 验证 docker-compose 版本..."
docker-compose version

# --- 步骤 6: 配置 Docker 守护进程 ---
echo "--> 步骤 6/7: 配置 Docker 守护进程 (daemon.json)..."
tee /etc/docker/daemon.json <<EOF
{
    "dns": [
        "114.114.114.114",
        "8.8.8.8"
    ],
    "registry-mirrors": [
        "https://3aobidlr.mirror.aliyuncs.com",
        "https://docker.m.daocloud.io",
        "https://docker.registry.cyou"
    ]
}
EOF

# --- 步骤 7: 重启 Docker 服务以应用配置 ---
echo "--> 步骤 7/7: 重启 Docker 服务..."
systemctl restart docker

echo "--- Docker 和 Docker Compose 安装配置完成！ ---"
echo "您现在可以使用 'docker' 和 'docker-compose' 命令了。"
echo "建议将您的用户添加到 'docker' 组以避免每次都使用 'sudo':"
echo "sudo usermod -aG docker \$USER"
echo "之后，您需要重新登录才能生效。"


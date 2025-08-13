#!/bin/bash

set -e

# 检测操作系统类型
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$ID
else
    echo "无法检测操作系统类型"
    exit 1
fi

install_docker_ubuntu_debian() {
    sudo apt-get update
    sudo apt-get install -y ca-certificates curl gnupg lsb-release
    sudo install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/$ID/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    echo \
      "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/$ID \
      $(lsb_release -cs) stable" | \
      sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
    sudo apt-get update
    sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
}

install_docker_centos_rhel() {
    sudo yum remove -y docker docker-client docker-client-latest docker-common docker-latest docker-latest-logrotate docker-logrotate docker-engine || true
    sudo yum install -y yum-utils
    sudo yum-config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo
    sudo yum install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    sudo systemctl enable docker
    sudo systemctl start docker
}

case "$OS" in
    ubuntu|debian)
        install_docker_ubuntu_debian
        ;;
    centos|rhel)
        install_docker_centos_rhel
        ;;
    *)
        echo "暂不支持的操作系统: $OS"
        exit 1
        ;;
esac

echo "Docker 安装完成，版本信息如下："
docker --version

echo "开始安装 OpenJDK 8 和 OpenJDK 11..."

sudo apt-get update
sudo apt-get install -y openjdk-8-jdk openjdk-11-jdk

# 配置 JAVA_HOME 选择脚本
cat << 'EOF' | sudo tee /usr/local/bin/set-java-version > /dev/null
#!/bin/bash
if [ "$1" = "8" ]; then
    sudo update-alternatives --set java /usr/lib/jvm/java-8-openjdk-amd64/jre/bin/java
    sudo update-alternatives --set javac /usr/lib/jvm/java-8-openjdk-amd64/bin/javac
    export JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64
    echo "已切换到 OpenJDK 8"
elif [ "$1" = "11" ]; then
    sudo update-alternatives --set java /usr/lib/jvm/java-11-openjdk-amd64/bin/java
    sudo update-alternatives --set javac /usr/lib/jvm/java-11-openjdk-amd64/bin/javac
    export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
    echo "已切换到 OpenJDK 11"
else
    echo "用法: set-java-version [8|11]"
    exit 1
fi
EOF
sudo chmod +x /usr/local/bin/set-java-version

# 默认设置 JAVA_HOME 为 OpenJDK 11
sudo update-alternatives --set java /usr/lib/jvm/java-11-openjdk-amd64/bin/java
sudo update-alternatives --set javac /usr/lib/jvm/java-11-openjdk-amd64/bin/javac
echo "export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64" | sudo tee /etc/profile.d/java_home.sh > /dev/null
source /etc/profile.d/java_home.sh

echo "OpenJDK 8 和 11 安装完成，可通过 set-java-version [8|11] 切换 JAVA_HOME。"

echo "开始安装最新版 Docker Compose（官方推荐方式）..."
# 删除旧版 docker-compose
sudo rm -f /usr/local/bin/docker-compose
sudo rm -f /usr/bin/docker-compose
# 下载最新版
sudo curl -SL https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m) -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose
# 创建兼容软链
sudo ln -sf /usr/local/bin/docker-compose /usr/bin/docker-compose
echo "Docker Compose 安装完成，版本信息如下："
docker compose version || docker-compose version
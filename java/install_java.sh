#!/bin/bash
set -e

# 安装 openjdk-8-jdk 和 openjdk-11-jdk
sudo apt update
sudo apt install -y openjdk-8-jdk openjdk-11-jdk

# 配置 JAVA_HOME 和 PATH
JAVA8_HOME="/usr/lib/jvm/java-8-openjdk-amd64"
JAVA11_HOME="/usr/lib/jvm/java-11-openjdk-amd64"

echo "export JAVA8_HOME=$JAVA8_HOME" | sudo tee /etc/profile.d/java8.sh
echo "export JAVA11_HOME=$JAVA11_HOME" | sudo tee /etc/profile.d/java11.sh
echo 'export PATH=$JAVA8_HOME/bin:$JAVA11_HOME/bin:$PATH' | sudo tee /etc/profile.d/java_path.sh

echo "Java 8 和 Java 11 已安装并配置环境变量。"
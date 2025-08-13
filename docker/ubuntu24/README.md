## Ubuntu 24.04 下安装 Docker 和 Docker Compose

本项目已提供一键安装脚本，适用于 Ubuntu 24.04 及兼容的 Debian 系统。

### 安装步骤

1. 进入脚本目录：

   ```bash
   cd docker/ubuntu24
   ```

2. 赋予脚本执行权限：

   ```bash
   chmod +x docker_install
   ```

3. 以 root 用户或 sudo 权限运行安装脚本：

   ```bash
   sudo ./docker_install
   ```

4. 安装完成后，建议将当前用户加入 docker 组（可选）：

   ```bash
   sudo usermod -aG docker $USER
   # 重新登录后生效
   ```

> 脚本会自动安装 Docker Engine、Docker Compose，并配置国内镜像加速及 DNS。
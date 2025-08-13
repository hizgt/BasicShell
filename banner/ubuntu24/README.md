## Ubuntu 24.04 下配置 SSH 登录 Banner

本项目提供一键脚本，可自动配置 SSH 登录前后 Banner 提示，增强安全合规性。

### 配置步骤

1. 进入脚本目录：

   ```bash
   cd banner/ubuntu24
   ```

2. 赋予脚本执行权限：

   ```bash
   chmod +x banner_config
   ```

3. 以 root 用户或 sudo 权限运行脚本：

   ```bash
   sudo ./banner_config
   ```

> 脚本会自动设置 SSH 登录前后的 Banner，并美化登录后 motd 信息。
### SSH PAM/MOTD 配置与服务重启

脚本现已支持自动确保 sshd 使用 PAM、启用 MOTD 模块，并自动重启 SSH 服务，保障 Banner 与登录提示生效。

> 只需按前述步骤执行脚本，所有配置将自动完成，无需手动干预。
# Chinese Checker (中文检查器)

一个用于检查(vue,ts)文件中可能未做国际化的中文内容的命令行工具（忽略注释和log）。

> [!IMPORTANT]
> 仅支持 **macOS** 系统
>
> 仅支持 **Vue3** 项目

## 📦 安装

### 1. 克隆仓库

```bash
git clone https://github.com/xiaoliyooo/chinese-checker ~/chinese-checker
```

### 2. 进入项目目录

```bash
cd ~/chinese-checker
```

### 3. 运行安装脚本

```bash
sh ./install.sh
```

### 4. 配置环境变量

将以下内容添加到你的 shell 配置文件中（如 `~/.zshrc` 或 `~/.bashrc`）：

```bash
export PATH="$HOME/.local/bin:$PATH"
```

然后重新加载配置：

```bash
source ~/.zshrc  # 或 source ~/.bashrc等等
```

## 🚀 使用示例

```bash
ckc ~/your-project/**/*.vue
ckc ~/your-project/**/*.ts
```

## 📝 注意事项

- 仅支持 **macOS**
- 仅支持 **Vue3** 项目
- 确保安装完成后正确配置了环境变量

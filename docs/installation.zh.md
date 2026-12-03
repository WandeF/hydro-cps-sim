# 安装与环境验证

[English](installation.en.md)

项目面向 Ubuntu 22.04 或 24.04（x86_64）。安装器使用 uv 管理 Python 3.10 虚拟环境，并编译 OpenPLC 命令行运行组件和 ns-3。准备好网络连接、可用的 `uv` 命令和 sudo 权限。运行仿真需要 Linux 网络命名空间、TAP 和 iptables。

## 安装依赖

在仓库根目录以普通用户执行。先查看将使用的目录和依赖版本，再安装。

```bash
uv --version
bash install.sh --dry-run
bash install.sh
source .venv/bin/activate
```

安装器默认将外部源码放在仓库的父目录下。使用自定义布局时，可通过 `--parent` 指定外部源码目录、`--venv` 指定虚拟环境目录、`--jobs` 指定并行编译数。例如，可先预览下列安装方案。

```bash
bash install.sh --parent ../hydro-deps --venv .venv --jobs 2 --dry-run
```

安装器检查已有依赖仓库的来源和版本，安装系统编译工具及 `requirements.txt` 中的包，以可编辑模式安装 DHALSIM-epynet，再编译 OpenPLC 原生组件与 ns-3。版本和兼容提交记录在 [install.sh](../install.sh)。示例配置使用相对路径；若选择 `--parent ../hydro-deps`，请在制作基线副本时传入相同的 `--dependency-parent ../hydro-deps`。见[快速开始](quickstart.zh.md)。

## 验证环境

以下命令使用已激活环境中的 Python。自定义 `--venv` 时，请先激活该目录下的 `bin/activate`。

```bash
python --version
uv pip check --python "$(command -v python)"
python -c 'import yaml, pymodbus; from epynet.epanet2 import EPANET2; print("Python imports OK")'
python -m unittest discover -s tests -v
bash scripts/run_all.sh --help
```

随后按[快速开始](quickstart.zh.md)验证原生组件、网络启动和结果导出。以普通用户启动运行器，脚本只在需要权限的步骤调用 sudo。使用其他解释器时，可将 `PYTHON_BIN` 设为该解释器的路径。

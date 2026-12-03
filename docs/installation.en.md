# Installation and environment checks

[中文](installation.zh.md)

The installer targets Ubuntu 22.04 or 24.04 on x86_64. It uses uv to manage a Python 3.10 virtual environment and builds the OpenPLC command-line runtime and ns-3. You need `uv` on your path, internet access, and sudo privileges. Simulation runs use Linux network namespaces, TAP devices, and iptables.

## Install dependencies

Run these commands as a regular user from the repository root. The preview lists the dependency revisions and directories before installation.

```bash
uv --version
bash install.sh --dry-run
bash install.sh
source .venv/bin/activate
```

External source checkouts go in the repository’s parent directory by default. Use `--parent` to change their location, `--venv` to choose the virtual environment, and `--jobs` to set the number of parallel compiler jobs. To preview a custom layout, run the following command.

```bash
bash install.sh --parent ../hydro-deps --venv .venv --jobs 2 --dry-run
```

The installer checks existing repositories against the expected origins and revisions, installs system build tools and the packages in `requirements.txt`, installs DHALSIM-epynet in editable mode, and compiles OpenPLC and ns-3. The pins and accepted revisions are listed in [install.sh](../install.sh). The examples use relative paths. If you selected `--parent ../hydro-deps`, supply the same `--dependency-parent ../hydro-deps` when preparing a baseline copy. See the [quick start](quickstart.en.md).

## Verify the environment

Use the activated environment’s interpreter. If you selected a custom `--venv`, source `bin/activate` from that directory first.

```bash
python --version
uv pip check --python "$(command -v python)"
python -c 'import yaml, pymodbus; from epynet.epanet2 import EPANET2; print("Python imports OK")'
python -m unittest discover -s tests -v
bash scripts/run_all.sh --help
```

Follow the [quick start](quickstart.en.md) to check the native components, network startup, and result export together. Start the runner as a regular user. It requests sudo for privileged steps. To select another interpreter, set `PYTHON_BIN` to its path.

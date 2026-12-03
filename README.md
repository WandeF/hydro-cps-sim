# Hydro-CPS-Sim V1.0

Hydro-CPS-Sim is cross-layer security co-simulation software for water distribution cyber-physical systems (Water CPS). It uses OpenPLC to execute control programs, ns-3 to simulate communication networks, and DHALSIM-epynet/EPANET to compute hydraulic states. Python coordinates closed-loop execution and exports experiment records.

## Core Features

- Generate and validate PLC Structured Text (ST) programs, Linux network initialization scripts, and ns-3 topology code from YAML configurations.
- Use SCADA to poll sensor data over Modbus/TCP and forward the data required by control dependencies between PLCs.
- Synchronize local sensor data writes, SCADA data distribution, actuator state reads, and hydraulic simulation steps at each iteration.
- Configure the available Modbus MITM, UDP DoS, and OpenPLC logic injection scenarios, and schedule multiple scenarios.
- Export hydraulic states, actuator states, SCADA observations, attack events, and per-cycle execution times as CSV files.
- Display initialization, simulation, and export progress in English with `--log-level concise`, and save detailed logs separately.

## Software Architecture

`YAML → ST/network generation → OpenPLC + ns-3 → Closed-loop coordinator ↔ DHALSIM-epynet → CSV/JSON`

Physical states are written to registers through PLC adapters. SCADA reads and distributes the data required by control dependencies, and PLC coil outputs drive the next hydraulic simulation step. [Architecture in English](docs/architecture.en.md) · [架构说明](docs/architecture.zh.md)

## Requirements and Installation

Use Ubuntu 22.04 or 24.04 on x86_64. The installer needs network access and a regular user account with `sudo` privileges. It uses uv to create or reuse a Python 3.10 virtual environment in `.venv/`. External component revisions are pinned in `install.sh`, and Python packages are pinned in `requirements.txt`.

If uv is missing, install it using the Linux installer and open a new terminal so that `uv` is on your `PATH`. [uv installation guide](https://docs.astral.sh/uv/getting-started/installation/)

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
```

From the root of this repository, preview the installation plan, build the dependencies, and activate the environment.

```bash
bash install.sh --dry-run
bash install.sh
source .venv/bin/activate
```

By default, the installer places `DHALSIM-epynet/`, `OpenPLC_v3/`, and `ns-3-dev-git/` beside the repository. If you choose another location with `bash install.sh --parent DIR`, use that directory when preparing your baseline configuration below. If you choose a custom environment with `--venv DIR`, activate it with `source DIR/bin/activate` before running the simulator. [Installation in English](docs/installation.en.md) · [安装说明](docs/installation.zh.md)

## Quick Start

With the default dependency layout, run the bundled C-Town baseline from the repository root. Two runnable tutorials explain each setting, its units, and its accepted values. [Annotated YAML in English](examples/c_town/baseline/tutorial.en.yaml) · [中文注释 YAML](examples/c_town/baseline/tutorial.zh.yaml)

```bash
bash scripts/run_all.sh examples/c_town/baseline/config.yaml
```

The runner clears earlier run artifacts from the selected output directory. To keep a separate run, choose a new configuration filename and an empty output directory.

```bash
python -m src.run.prepare_config --config examples/c_town/baseline/config.yaml \
  --destination local-configs/baseline-run-01.yaml --output output/baseline-run-01
bash scripts/run_all.sh local-configs/baseline-run-01.yaml --log-level concise
```

If the dependencies are elsewhere, add `--dependency-parent DIR` to the `prepare_config` command. Relative paths inside an example or generated configuration are resolved from the directory containing that YAML file. [Quick start in English](docs/quickstart.en.md) · [快速开始](docs/quickstart.zh.md)

## Experiment Scenarios and Outputs

The baseline configuration is in `examples/c_town/baseline/`. The catalogs index all 184 run IDs from the paper's configuration table. Eleven runs had every intervention disabled. Their catalog entries link to baseline control configurations with separate output directories. The other 173 entries identify runs for matching with archived results. [Experiments in English](docs/experiments.en.md) · [实验说明](docs/experiments.zh.md)

Within the configured output directory, the runner writes result tables to `reports/csv/`, raw records to `runtime/`, and logs to `logs/`. [Output fields in English](docs/outputs.en.md) · [输出字段](docs/outputs.zh.md)

## Project Structure

| Path | Purpose |
| --- | --- |
| `src/` | Configuration, generators, communication adapters, attack scheduling, physical process adapters, and closed-loop execution |
| `scripts/run_all.sh` | Entry point for the complete workflow |
| `install.sh` | Installer with fixed dependency versions |
| `examples/c_town/` | Water distribution model, baseline configuration, and experiment catalogs |
| `tests/` | Installation prechecks, execution entry point tests, and offline regression tests |
| `docs/` | Documentation for installation, usage, configuration, and operational checks |
| `VERSION` | Stores the single machine-readable version number, `1.0`, displayed as V1.0 |

## Third-Party Dependencies and Version Information

V1.0 corresponds to the water distribution co-simulation functionality on the `main` branch. The version number is stored in `VERSION`. [Release checklist in English](docs/release_checklist.en.md) · [发布检查清单](docs/release_checklist.zh.md)

Source and licensing information for OpenPLC, ns-3, DHALSIM-epynet, and EPANET is provided in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). The project-level license and inventory of code sources are pending confirmation by the rights holders.

## Usage Constraints and Verification

The simulator creates Linux network namespaces and TAP devices. Use an isolated environment and run one instance at a time when sharing an OpenPLC or ns-3 checkout. To check the Python dependencies, scripts, and offline tests from the repository root, activate the environment and run the following commands.

```bash
bash -n install.sh
bash -n scripts/run_all.sh
uv pip check --python "$(command -v python)"
python -X pycache_prefix=output/pycache -m compileall -q src
python -m unittest discover -s tests -v
```

Release history, configuration fields, and troubleshooting guidance are available in both languages.

| Topic | English | 中文 |
| --- | --- | --- |
| V1.0 release notes | [Release notes](docs/release_notes_v1.0.en.md) | [发布说明](docs/release_notes_v1.0.zh.md) |
| Configuration | [Configuration reference](docs/configuration.en.md) | [配置参考](docs/configuration.zh.md) |
| Troubleshooting | [Troubleshooting guide](docs/troubleshooting.en.md) | [故障排查](docs/troubleshooting.zh.md) |
| Repository audit | [Repository audit](docs/repository_audit.en.md) | [仓库审查](docs/repository_audit.zh.md) |

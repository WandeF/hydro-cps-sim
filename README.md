# Hydro-CPS-Sim V1.0

Hydro-CPS-Sim is cross-layer security co-simulation software for water distribution cyber-physical systems (Water CPS). It uses OpenPLC to execute control programs, ns-3 to simulate communication networks, and DHALSIM-epynet/EPANET to compute hydraulic states. Python coordinates closed-loop execution and exports experiment records.

## Core Features

- Generate and validate PLC Structured Text (ST) programs, Linux network initialization scripts, and ns-3 topology code from YAML configurations.
- Use SCADA to poll sensor data over Modbus/TCP and forward the data required by control dependencies between PLCs.
- Synchronize local sensor data writes, SCADA data distribution, actuator state reads, and hydraulic simulation steps at each iteration.
- Configure the available Modbus MITM, UDP DoS, and OpenPLC logic injection scenarios, and schedule multiple scenarios.
- Export hydraulic states, actuator states, SCADA observations, attack events, and per-cycle execution times as CSV files.
- Display progress bars for initialization, simulation cycles, and result export in concise logging mode, while saving detailed logs separately.

## Software Architecture

`YAML → ST/network generation → OpenPLC + ns-3 → Closed-loop coordinator ↔ DHALSIM-epynet → CSV/JSON`

Physical states are written to registers through PLC adapters. SCADA reads and distributes the data required by control dependencies, and PLC coil outputs drive the next hydraulic simulation step. See [Architecture](docs/architecture.md) for details.

## Requirements and Installation

The supported installation environment is Ubuntu 22.04/24.04 on x86_64, with Python 3.10 managed by Conda. Installation requires an internet connection and `sudo` privileges. External component versions are fixed in `install.sh`, and Python dependencies are listed in `requirements.txt`.

```bash
bash install.sh --help
bash install.sh --dry-run
# After confirming the installation plan, run the following commands as a regular user:
bash install.sh
conda activate hydro-cps
```

The installation script installs system packages, builds dependencies, and backs up the C-Town configuration before updating its five path fields. If you already have a working environment, you can directly create a configuration copy for your machine. See [Installation](docs/installation.md) for details.

## Quick Start

Once installation is complete and the paths in the original configuration have been verified:

```bash
bash scripts/run_all.sh examples/c_town/config.yaml
```

To preserve the original experiment configuration and existing results, a separate configuration copy is recommended:

```bash
python -m src.run.prepare_config --config examples/c_town/config.yaml \
  --destination local-configs/baseline.yaml --output output/v1-baseline
bash scripts/run_all.sh local-configs/baseline.yaml --log-level concise
```

By default, the tool expects dependencies to be located in the repository’s parent directory. Use `--dependency-parent /path/to/dependencies` to specify a different location. See [Quick Start](docs/quickstart.md) for the complete workflow. The runner removes previous run artifacts from the selected output directory, so repeated experiments should use new configuration copies and output directories.

## Experiment Scenarios and Outputs

The seven C-Town configuration files cover one experiment without attacks, three MITM experiments, two DoS experiments, and one PLC logic injection experiment. See [Experiments](docs/experiments.md) for the targets and trigger windows associated with each configuration.

Primary results are stored in `<output_path>/reports/csv/`, raw records in `runtime/`, and workflow logs in `logs/`. See [Outputs](docs/outputs.md) for field definitions and the meaning of initialization rows.

## Project Structure

| Path | Purpose |
| --- | --- |
| `src/` | Configuration, generators, communication adapters, attack scheduling, physical process adapters, and closed-loop execution |
| `scripts/run_all.sh` | Entry point for the complete workflow |
| `install.sh` | Installer with fixed dependency versions |
| `examples/c_town/` | Water distribution model, experiment YAML files, and historical experiment data |
| `tests/` | Installation prechecks, execution entry point tests, and offline regression tests |
| `docs/` | Documentation for installation, usage, configuration, and operational checks |
| `VERSION` | Stores the single machine-readable version number, `1.0`, displayed as V1.0 |

## Third-Party Dependencies and Version Information

V1.0 corresponds to the water distribution co-simulation functionality on the `main` branch. The version number is stored in `VERSION`. See the [Release Checklist](docs/release_checklist.md) for the current release status.

Source and licensing information for OpenPLC, ns-3, DHALSIM-epynet, and EPANET is provided in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). The project-level license and inventory of code sources are pending confirmation by the rights holders.

## Usage Constraints and Verification

Run network and attack scenarios in an isolated experimental environment, and avoid concurrent use of network namespaces or TAP devices with the same names. The software is operated through the command line, uses the DHALSIM-epynet hydraulic engine, and synchronizes processes using file-based markers.

```bash
bash -n install.sh
bash -n scripts/run_all.sh
python -X pycache_prefix=output/pycache -m compileall -q src
python -m unittest discover -s tests -v
```

See the [Release Checklist](docs/release_checklist.md) for operational check results and the [V1.0 Release Notes](docs/release_notes_v1.0.md) for version changes. See also [Configuration](docs/configuration.md) and [Troubleshooting](docs/troubleshooting.md).

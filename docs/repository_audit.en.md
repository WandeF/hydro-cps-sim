# Repository overview

[中文](repository_audit.zh.md)

## Components

| Directory or file | Responsibility |
| --- | --- |
| `scripts/run_all.sh` | Checks, generation, compilation, startup, simulation, and export |
| `src/run/` | Configuration paths, local copies, and terminal progress |
| `src/control/` | Generating and validating ST, compiling PLC programs, and starting OpenPLC |
| `src/network/` | Generating Linux network scripts and ns-3 topology code |
| `src/core/` | YAML loading, runtime objects, and register mapping |
| `src/comm/`, `src/plc/`, `src/scada/` | Modbus communication, PLC adapters, and SCADA processes |
| `src/physics/`, `src/runtime/`, `src/sync/` | Hydraulic adaptation, closed-loop coordination, and synchronization |
| `src/attack/` | Scheduling the original scenario implementations |
| `src/io/` | Recording CSV/JSON and exporting results |
| `tests/` | Automated regression tests |

## Configuration and data

The baseline configuration is in `examples/c_town/baseline/config.yaml`. Its model lives one directory above it, and historical samples are under `baseline/csv/`. The [experiment catalog](experiments.en.md) groups the paper’s run IDs by family. The five top-level paths in the baseline are relative to the YAML. Use `prepare_config` to create a copy with a dedicated output directory. For dependencies, follow the [installation guide](installation.en.md).

Git ignores local configurations, generated output directories, local application materials, and `hydro.zip`. Historical CSV samples are versioned. Concurrent CSV writers use a lock file in the run directory when extending headers or appending records.

## Documentation and dependencies

The README contains installation and run commands. The guides cover architecture, installation, configuration, experiments, outputs, and troubleshooting. External source trees and generated binaries are managed separately. The candidate inventory of project-owned sources is kept with the local application materials.

Dependency origins and licensing details are recorded in the [third-party notices](../THIRD_PARTY_NOTICES.md). The rights holders are responsible for confirming source ownership, licensing, and the scope of the application materials.

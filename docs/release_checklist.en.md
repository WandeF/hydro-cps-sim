# V1.0 release checklist

[中文](release_checklist.zh.md)

This is the historical release record for November 11, 2026 (Asia/Shanghai). The working branch was `main` and the `VERSION` file contained `1.0`.

## Scope

V1.0 included C-Town hydraulics, PLC ST generation and compilation, OpenPLC, ns-3 networking, SCADA Modbus communication, synchronization by file markers, MITM, UDP DoS and PLC logic experiments, and CSV/JSON exports.

Concise mode (`--log-level concise` or YAML `log_level: concise` / `简洁`) shows initialization, control-cycle, and export progress. A command-line override takes precedence. Detailed logs go to `logs/run_all-*.log`. Cross-process file locks protect CSV header extensions and appends.

## Files in the original release

- Updated the README, `.gitignore`, runner, configuration reader, CSV writer, and C-Town MITM notes.
- Added `src/run/prepare_config.py`, `src/run/progress.py`, `VERSION`, and `THIRD_PARTY_NOTICES.md`.
- Added regression coverage for release preparation, CSV concurrency, and progress reporting.
- Added the architecture, installation, quick-start, configuration, experiment, output, troubleshooting, and repository guides, and this checklist. The current documentation uses `.en.md` and `.zh.md` to identify each language.
- Removed `src/command_line.py`, `README.local.bak`, and `.gitignore.local.bak`. Local application materials under `deliverables/soft_copyright/` were excluded by the ignore rules.

Configuration preparation updated five path fields and validated external files. Progress reporting consumed the runner’s stage and cycle messages. The changes preserved the hydraulic algorithm, control rules, register mappings, scenario parameters, and export schema.

## Checks recorded at release

The following results were recorded in the development environment at release time. See the [installation guide](installation.en.md) for checks in the current uv environment.

| Check | Result |
| --- | --- |
| `bash -n install.sh` | Passed |
| `bash -n scripts/run_all.sh` | Passed |
| `bash install.sh --dry-run` | Passed |
| `bash scripts/run_all.sh --help` | Passed |
| `python -X pycache_prefix=output/v1-verification-pycache -m compileall -q src` | Passed |
| `python -m pip check` | Passed |
| `python -m unittest discover -s tests -v` | 30 passed |

Coverage included parameter preservation, ST and network generation, scenario target parsing, export fields, concurrent CSV writes, terminal progress, output redirection, log retention, and cleanup after interruption.

## End-to-end runs

Each of the seven original C-Town configurations completed generation, compilation, startup, control cycles, and export in an existing Ubuntu environment. Each run used a separate configuration copy and output directory. The names refer to configurations at the time of the V1.0 release.

| Historical configuration | Control cycles | Hydraulic rows | Event rows | Result |
| --- | ---: | ---: | ---: | --- |
| `config.yaml` | 99 | 101 | 0 | Passed |
| `config_dos_plc2_single.yaml` | 99 | 101 | 96 | Passed |
| `config_dos_plc2_three_bots.yaml` | 99 | 101 | 1422 | Passed |
| `config_mitm_composite_plc7_plc9.yaml` | 99 | 101 | 42 | Passed |
| `config_mitm_plc4.yaml` | 99 | 101 | 21 | Passed |
| `config_mitm_plc9.yaml` | 99 | 101 | 21 | Passed |
| `config_openplc_logic_plc4.yaml` | 99 | 101 | 2 | Passed |

Each run exported nine result tables. Verification covered control and hydraulic indices, event records, and PLC program restoration. A baseline run using the YAML setting `log_level: 简洁` also completed all 99 cycles and passed the result checks. Logs, tables, and screenshots were archived by run.

## Release contents and outstanding checks

The release included source code, installation and runtime entry points, example configurations, historical data, automated tests, and documentation. Application forms, manuals, and personal or organizational information were kept in the ignored local application directory. The [v1.0 release](https://github.com/WandeF/hydro-cps-sim/releases/tag/v1.0) identifies the corresponding commit. See the [release notes](release_notes_v1.0.en.md).

- The recorded verification used an existing Ubuntu 24.04.2 installation. A clean-machine installation was still outstanding at release time.
- DHALSIM-epynet licensing statements, EPANET binary provenance, bundled OpenPLC components, and fork attribution were pending review. See the [third-party notices](../THIRD_PARTY_NOTICES.md).
- The rights holders were to confirm the project license and ownership of the project sources.

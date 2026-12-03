# Hydro-CPS-Sim V1.0 release notes

[中文](release_notes_v1.0.zh.md)

Hydro-CPS-Sim V1.0 co-simulates the C-Town distribution network, PLC control, SCADA communication, and an ns-3 network. The release included experiments on man-in-the-middle interference, UDP denial of service, and PLC logic changes.

## Release features

- Concise logs show initialization, control-cycle, and export progress while saving full logs separately. Select `--log-level concise` on the command line or set `log_level: concise` (or `简洁`) in YAML.
- The local configuration tool prepares dependency, model, and output paths, preserves experiment settings, and checks the destination file and output directory.
- Cross-process file locks coordinate CSV header extensions and record appends.
- The documentation covers installation, configuration, experiments, exports, and troubleshooting.

## Historical validation

The November 11, 2026 release checks recorded 30 passing automated tests. Each of the seven C-Town configurations completed 99 control cycles and produced 101 hydraulic state rows and nine result tables. The checks covered recorded changes to observations, traffic counters, PLC logic records, and restoration of the PLC program. See the [release checklist](release_checklist.en.md).

## Current installation and baseline

The current installer targets Ubuntu 22.04/24.04 x86_64 and uses uv to manage Python 3.10. The full V1.0 runs recorded above used an existing Ubuntu 24.04.2 environment.

```bash
bash install.sh --dry-run
bash install.sh
source .venv/bin/activate
python -m src.run.prepare_config --config examples/c_town/baseline/config.yaml \
  --destination local-configs/baseline-run-01.yaml --output output/baseline-run-01
bash scripts/run_all.sh local-configs/baseline-run-01.yaml --log-level concise
```

Use fresh configuration and output paths for repeat runs. See the [installation guide](installation.en.md) and [third-party notices](../THIRD_PARTY_NOTICES.md) for component sources and licensing.

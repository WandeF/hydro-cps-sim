# Quick start

[中文](quickstart.zh.md)

From the repository root, follow the [installation guide](installation.en.md) and activate the uv environment with `source .venv/bin/activate`.

## Prepare and run a baseline copy

```bash
python -m src.run.prepare_config --version
python -m src.run.prepare_config --config examples/c_town/baseline/config.yaml \
  --destination local-configs/baseline-run-01.yaml --output output/baseline-run-01
bash scripts/run_all.sh local-configs/baseline-run-01.yaml
```

The default layout places `OpenPLC_v3` and `ns-3-dev-git` alongside the repository. For a different location, supply `--dependency-parent`. The model comes from the source configuration’s `inp_file`. Use `--inp-file` to select another model. The copy preserves comments and experiment settings while recalculating the five paths for its own directory. Preparation checks for the INP file, the OpenPLC compiler script, and the ns-3 launcher. The full simulation exercises the native builds.

Use a new destination file and a new or empty output directory for each run. The tool creates the output directory if necessary. Git ignores `local-configs/` and `output/`.

## Run the distributed baseline

With the default dependency layout and previous results archived, the baseline can also be run directly.

```bash
bash scripts/run_all.sh examples/c_town/baseline/config.yaml
bash scripts/run_all.sh --help
```

The runner accepts `--config`, `--iterations`, `--logic-wait` (0.3 seconds), `--poll-interval` (0.005 seconds), `--scada-modbus-workers` (8), and `--log-level`. An override of `--iterations 2` provides a short startup check. Use the configured iteration count for comparison with the baseline.

The runner requests sudo, clears `runtime/`, `reports/`, `st/`, and `plcs/` under the selected output directory, and rebuilds the configured namespaces and interfaces. Run one instance at a time for a given topology. Locks protect the shared ns-3 and OpenPLC build directories.

A successful verbose run prints `[DONE] Results: .../reports/csv`. Check the exit status, exported tables, and cycle count. On exit, the runner cleans up processes and attempts to export available data. See the [output reference](outputs.en.md).

## Progress and logs

```bash
bash scripts/run_all.sh local-configs/baseline-run-01.yaml --log-level concise
```

The command-line log level overrides the YAML setting. Use `log_level: concise` in YAML for English progress bars and status messages, or `--log-level debug` for detailed terminal output.

An interactive terminal shows three progress bars labeled `Initialization`, `Simulation`, and `Export`. With `iterations: 100`, the simulation advances from `0/99` to `99/99`. Detailed output is saved in `<output_path>/logs/run_all-*.log`. Redirected output reports stages and progress in roughly 10% increments. On failure, the terminal shows the exit status and the end of the log. Ctrl+C requests cleanup. A terminal width of at least 80 columns accommodates the progress display.

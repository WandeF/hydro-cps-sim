# Troubleshooting

[中文](troubleshooting.zh.md)

| Symptom | What to check |
| --- | --- |
| `No module named yaml/pymodbus/epynet` | Activate with `source .venv/bin/activate`. Check `command -v python` and `uv pip check --python "$(command -v python)"`. If needed, set `PYTHON_BIN` to the interpreter’s absolute path |
| OpenPLC compiler or ns-3 launcher missing | Check the dependency location, create a copy with `prepare_config --dependency-parent`, and confirm the native components were built |
| A model or dependency is missing after moving a configuration | Relative paths resolve against the YAML’s own directory. Prepare the copy from the original location, or select a custom model with `--inp-file` |
| Preparation refuses a non-empty output directory | Archive previous results, then use a new `--destination` and `--output` |
| `Another Hydro-CPS run` | Wait for the run or installer holding the shared build directory. Retain lock files while the process is active |
| Namespace or TAP initialization fails | Inspect terminal output and the generated `network.sh`. Check sudo, iproute2, device names, and network administration privileges |
| PLC compilation or startup fails | Inspect the build and runtime logs, generated ST, OpenPLC compiler script, and shared library paths |
| ns-3 readiness times out | Inspect `logs/ns3_build.log` and `logs/ns3_network.log` for compilation, connection, and readiness messages. The runner waits up to 30 seconds |
| SCADA times out | Check namespaces, PLC addresses, the Modbus listener on port 502, and `scada_timeout_events.csv` |
| EPANET initialization fails | Check the INP path and content, the epynet installation, and native EPANET library errors |
| Export fails or a table is empty | Check the exit status and availability of the raw JSONL/JSON records. An event table can contain only its header |
| A command-line option is unknown | Run `bash scripts/run_all.sh --help` for accepted arguments |

A new run clears generated files under the selected output root. Archive logs and data before repeating the run in a fresh directory. Existing raw records can be exported separately as described in the [output reference](outputs.en.md).

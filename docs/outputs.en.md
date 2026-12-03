# Simulation outputs

[中文](outputs.zh.md)

The output root comes from `output_path`. Relative values resolve against the YAML file’s directory. Before reusing a run directory, archive the previous results. The runner clears its `runtime/`, `reports/`, `st/`, and `plcs/` subdirectories during startup.

```text
<output_path>/
  st/                    Generated ST for each PLC
  plc.st                 Combined ST
  plcs/                  Compiled PLC executables
  network.sh             Linux namespace and TAP setup
  ns3_network.cc         Generated ns-3 topology
  logs/                  Runner, ns-3 build, and network logs
  timing/run_all_timing.csv
  runtime/
    raw/                 JSONL records, including hydraulic and actuator states
    json/                State snapshots and runtime mappings
    csv/                 Runtime and compatibility tables
    logs/                Child-process logs
    sync/                Process synchronization markers
  reports/csv/           Exported result tables
```

Directories appear as each stage completes. ns-3 uses a relative capture prefix, so PCAP files are normally created in the ns-3 working directory.

## Exported tables

| File | Fields and interpretation |
| --- | --- |
| `physics.csv` | `iteration` and sensor tags derived from the model (e.g. T, PU*F, J*). The INP unit system determines hydraulic units |
| `actuator_state.csv` | `iteration` and observed actuators sorted by name. Values retain the input representation, such as `True` or `False` |
| `scada_observed_long.csv` | `iteration,plc,variable,value,source,direction,kind,timestamp_epoch` for observations owned by the local PLC |
| `scada_observed_wide.csv` | `iteration` and one `PLC.variable` column per observation. PLCs are ordered by number |
| `scada_observed_key.csv` | Tank variables from the wide table |
| `attack_events.csv` | Recorded scenario events, timestamps, before/after values, and traffic counters |
| `attack_schedule.csv` | `iteration,scenario,target,event,active,timestamp_epoch,active_window,proxy_pid,message` |
| `scada_timeout_events.csv` | `timestamp_epoch,iteration,phase,plc,ip,status,warmup,used_previous,previous_iteration,message` |
| `cycle_timing.csv` | Cycle and input/output state indices, per-stage timings in seconds, and any additional fields in the source records |

The event table has a fixed header.

```text
iteration,scenario,attack,event,rule,source,target,target_ip,target_port,protocol,rate,packet_size,packets,bytes,variable,direction,function_code,old_value,new_value,timestamp_epoch,transaction_id,message
```

Base columns in `cycle_timing.csv` are `iteration,input_physics_iteration,output_physics_iteration,wait_local_write_sec,wait_scada_downlink_sec,logic_wait_sec,signal_read_actuators_sec,wait_actuator_read_sec,merge_actuator_state_sec,physics_step_publish_sec,write_cycle_logs_sec,cycle_total_sec,local_plc_count,actuator_count,physics_value_count`. In `timing/run_all_timing.csv`, each row contains `stage,start_epoch_ns,end_epoch_ns,duration_sec,status`.

The runner uses DHALSIM initialization. With `iterations: 100`, control cycles are numbered 1–99. Hydraulic records span 0–100, giving 101 data rows. `physics_0000` is the all-zero placeholder, `physics_0001` is the configured initial state, and later records come from hydraulic steps. Handle missing observations separately from zero measurements. Compare model time and wall-clock timings separately. An event table contains only its header when no events occurred.

## Export from an existing run

Keep the configuration, its generated ST, and the matching runtime directory together. The following command uses the run prepared in the [quick start](quickstart.en.md).

```bash
python -m src.io.export_results --config local-configs/baseline-run-01.yaml \
  --runtime-dir output/baseline-run-01/runtime --reports-dir output/baseline-run-01/reports
```

The exporter prefers raw JSONL. Some tables can also be rebuilt from JSON or compatibility CSV files. Re-export on an archived copy, since the exporter writes `reports/csv/` and updates `runtime/csv/`. Keep the adjacent `.csv.lock` files during a run for concurrent writers. The kernel releases each lock when its process exits. Historical baseline sample tables are stored under `examples/c_town/baseline/csv/`.

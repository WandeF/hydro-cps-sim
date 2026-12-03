# C-Town experiments

[中文](experiments.zh.md)

The [baseline configuration](../examples/c_town/baseline/config.yaml) runs the C-Town control logic with the repository’s hydraulic model, control rules, and initial state. The paper’s scenario table has no separate baseline entry.

## Paper scenario index

The paper’s configuration table contains 404 rows for 184 distinct run IDs. Each catalog groups rows by `run_id` and records their count, so an entry in a results archive can be matched to its source records.

| Experiment family | Runs | Source rows | Catalog |
| --- | ---: | ---: | --- |
| Man-in-the-middle (MITM) | 39 | 39 | [mitm/catalog.csv](../examples/c_town/mitm/catalog.csv) |
| Denial of service (DoS) | 110 | 330 | [dos/catalog.csv](../examples/c_town/dos/catalog.csv) |
| PLC control logic | 35 | 35 | [plc_logic/catalog.csv](../examples/c_town/plc_logic/catalog.csv) |
| Total | 184 | 404 | |

Each catalog has three columns. `run_id` identifies an experiment, `source_rows` counts its rows in the paper’s table, and `control_config` links to a YAML relative to the catalog directory when available.

For 11 runs every source row has `enabled=0` (10 DoS controls and one PLC logic control). Each has a separate control YAML and output directory. These controls reuse the repository baseline’s hydraulic and PLC settings with interventions disabled. The source table alone does not establish the complete environment used for the historical runs. The other 173 entries have an empty `control_config` and provide an index to the paper’s records.

The original V1.0 release validated seven representative configurations. That historical coverage is recorded in the [release checklist](release_checklist.en.md). The counts above describe the paper’s scenario table.

## Reading results

For a given run, join `physics.csv`, `actuator_state.csv`, and the SCADA observation tables on `iteration` to compare hydraulic state, actuator state, and control-system observations. A baseline event table normally contains only its header. The [output reference](outputs.en.md) explains the initial state and placeholder records. To run the baseline in a separate output directory, follow the [quick start](quickstart.en.md).

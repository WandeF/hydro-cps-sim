# Configuration reference

[中文](configuration.zh.md)

The runnable [annotated YAML](../examples/c_town/baseline/tutorial.en.yaml) explains each baseline setting alongside its value and describes the applicable range or model constraint. The default example is [examples/c_town/baseline/config.yaml](../examples/c_town/baseline/config.yaml). The core loader in `src/core/config.py` builds the runtime configuration. The runner obtains its paths and options through `src/run/config_info.py`.

| Field | Meaning |
| --- | --- |
| `root_path` | Parent directory for external dependencies |
| `inp_file` | EPANET input model |
| `output_path` | Root for generated ST, network files, runtime records, and exports |
| `openplc_path`, `ns3_path` | OpenPLC and ns-3 source/build directories |
| `log_level` | `concise` displays progress in English, and `debug` displays detailed output. A command-line override takes precedence |
| `iterations` | Final hydraulic state index. With DHALSIM initialization, the control loop runs for `iterations - 1` cycles |
| `initial_tank_values` | Initial tank states |
| `actuators[].name/initial_state` | Actuator names and initial on/off states |
| `plcs[].name/sensors/actuators/controls` | PLC ownership, inputs, outputs, and control rules |
| `controls[].actuator/dependant/type/value/action` | Dependency, comparison, threshold, and action used to generate ST |
| `physics.inp_controls/step_order/init_flag` | Handling of INP controls, EPANET stepping order, and initialization flag |
| `time[].duration/hydraulic_timestep` | EPANET time settings with their enumeration names and values |
| `network.nodes` | Routers, switches, and endpoints, including namespaces and TAP devices |
| `network.backbone_links/lans` | Links, rates, delays, subnets, addresses, and interfaces |
| `network.scheduler/routing/pcap/ascii_trace` | Network scheduler, routing, and trace settings |

## How paths resolve

Each of the five top-level paths (`root_path`, `inp_file`, `output_path`, `openplc_path`, and `ns3_path`) is relative to the directory **containing that YAML file**. For example, `../ctown_map.inp` in `examples/c_town/baseline/` resolves to `examples/c_town/ctown_map.inp`. Existing absolute paths are also accepted. Relative command-line arguments are interpreted from the caller’s working directory.

For a separate run, `python -m src.run.prepare_config` recalculates the relative paths for the destination file and preserves the other settings. Use `--dependency-parent` to select a different OpenPLC and ns-3 location. See the [quick start](quickstart.en.md).

Before running, check the INP file, PLC endpoints and ST names, namespaces, and LAN addresses. See the [experiment catalog](experiments.en.md) for the paper’s scenarios and the [release checklist](release_checklist.en.md) for historical validation.

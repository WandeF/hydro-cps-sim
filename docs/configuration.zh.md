# Hydro-CPS-Sim V1.0 配置说明

[English](configuration.en.md)

[可运行的中文教程 YAML](../examples/c_town/baseline/tutorial.zh.yaml) 在每项基线设置旁说明用途、单位、取值范围或模型约束。

默认基线位于 [examples/c_town/baseline/config.yaml](../examples/c_town/baseline/config.yaml)。`src/core/config.py` 加载 YAML 并构建运行对象，`src/run/config_info.py` 为运行脚本读取路径和参数。配置检查分布在各功能模块中；编写配置时应使用下表字段及现有示例。

| 配置项 | 实际用途 |
| --- | --- |
| `root_path` | 外部依赖所在的父目录 |
| `inp_file` | EPANET 水网模型文件 |
| `output_path` | ST、网络脚本、运行记录和导出结果根目录 |
| `openplc_path` / `ns3_path` | 外部组件源码/构建目录 |
| `log_level` | `concise` 启用英文进度输出，`debug` 显示详细输出；命令行参数优先 |
| `iterations` | 最终物理状态索引；`dhalsim` 初始化方式下执行 `iterations - 1` 个控制周期，可用命令行参数覆盖 |
| `initial_tank_values` | 配置初始水箱状态 |
| `actuators[].name/initial_state` | 执行器与初始开闭状态 |
| `plcs[].name/sensors/actuators/controls` | PLC 归属、输入输出、控制规则 |
| `controls[].actuator/dependant/type/value/action` | 生成 ST 所需的依赖变量、比较阈值和动作 |
| `physics.inp_controls/step_order/init_flag` | INP 控制处理、EPANET 推进顺序和初始化标志 |
| `time[].duration/hydraulic_timestep` | EPANET 时间参数，列表保留枚举名与数值 |
| `network.nodes` | routers、switches、endpoints，包括 namespace 和 TAP |
| `network.backbone_links/lans` | 网络连接、速率、延迟、子网、IP 地址与接口 |
| `network.scheduler/routing/pcap/ascii_trace` | 生成网络运行与跟踪配置 |

## 路径解析

`root_path`、`inp_file`、`output_path`、`openplc_path` 和 `ns3_path` 五个路径各自以**当前 YAML 所在目录**为基准。例如，基线位于 `examples/c_town/baseline/`，其中的 `../ctown_map.inp` 指向 `examples/c_town/ctown_map.inp`。绝对路径仍可用于已有配置。命令行传入的相对路径按调用命令时的工作目录解释。

独立运行副本可通过 `python -m src.run.prepare_config` 创建。工具按副本位置重新计算相对路径，保留其余实验参数。指定 `--dependency-parent` 可使用其他位置的 OpenPLC 和 ns-3。命令见[快速开始](quickstart.zh.md)。

运行前请核对 INP 文件、PLC 端点与 ST 名称、网络命名空间和 LAN 地址。论文实验清单和历史版本的验证结果分别见[实验目录](experiments.zh.md)和[发布检查清单](release_checklist.zh.md)。

# C-Town 实验目录

[English](experiments.en.md)

[基线配置](../examples/c_town/baseline/config.yaml)运行 C-Town 的正常控制逻辑。它沿用仓库中的水网模型、控制规则与初始状态。论文的场景清单没有单独的基线记录。

## 论文场景索引

论文的配置表包含 404 条记录，对应 184 个不同的 `run_id`。下表按实验次数和源表行数分别计数。每个索引汇总实验标识和对应的源表行数，供查找和核对实验结果。

| 实验类别 | 实验数 | 源表行数 | 索引 |
| --- | ---: | ---: | --- |
| 中间人（MITM） | 39 | 39 | [mitm/catalog.csv](../examples/c_town/mitm/catalog.csv) |
| 拒绝服务（DoS） | 110 | 330 | [dos/catalog.csv](../examples/c_town/dos/catalog.csv) |
| PLC 控制逻辑 | 35 | 35 | [plc_logic/catalog.csv](../examples/c_town/plc_logic/catalog.csv) |
| 合计 | 184 | 404 | |

各索引包含三列。`run_id` 是实验标识，`source_rows` 统计该实验在论文配置表中的行数，`control_config` 给出可用对照 YAML 相对于索引目录的路径。

有 11 个实验的所有记录均为 `enabled=0`，包括 10 个 DoS 对照和 1 个 PLC 控制逻辑对照。每组都有独立的对照 YAML 和输出目录。对照配置沿用仓库基线的水力与 PLC 设置，关闭干预。源表不足以确认历史运行的完整环境。其余 173 组记录的 `control_config` 为空，可通过 `run_id` 核对论文记录。

仓库原 V1.0 发布记录涵盖七份代表性配置。该次验证结果见[历史发布检查清单](release_checklist.zh.md)。论文索引记录的实验数量与该次发布检查的覆盖范围分别统计。

## 读取实验结果

使用同一次运行导出的 `physics.csv`、`actuator_state.csv` 与 SCADA 观测表按 `iteration` 对齐，比较物理状态、执行器状态与控制层观测。基线事件表通常只有表头。水力初值和占位记录的含义见[输出说明](outputs.zh.md)。独立运行基线的方法见[快速开始](quickstart.zh.md)。

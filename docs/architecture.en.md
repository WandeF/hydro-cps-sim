# Hydro-CPS-Sim V1.0 architecture

[中文](architecture.zh.md)

## Components and data flow

```mermaid
flowchart TD
    YAML[YAML configuration] --> RUN[scripts/run_all.sh]
    RUN --> ST[src.control.st_generation]
    ST --> COMPILE[src.control.plc_precompile]
    COMPILE --> PLC[OpenPLC runtimes]
    RUN --> NET[src.network generators]
    NET --> NS[Linux namespaces / TAP / ns-3]
    RUN --> LOOP[src.runtime.persistent_closed_loop]
    LOOP --> ADAPTER[src.plc.adapter]
    ADAPTER <--> PLC
    LOOP --> SCADA[src.scada.client]
    SCADA <-->|Modbus/TCP over ns-3| PLC
    LOOP <--> PHYS[src.physics.engine]
    PHYS --> EPANET[DHALSIM-epynet / EPANET]
    LOOP --> ATTACK[src.attack.launch]
    LOOP --> RAW[JSON / JSONL / CSV / synchronization markers]
    RAW --> EXPORT[src.io.export_results]
```

In concise mode, `src/run/progress.py` starts the runner, consumes stage and cycle completion messages, updates the terminal, and saves the full log.

The runner reads the configuration, checks dependencies and privileges, prepares the workspace, generates ST and network code, compiles the PLC and ns-3 programs, creates network namespaces, starts the components, runs the control loop, and exports results. Generated shell code creates Linux devices and generated C++ code builds the ns-3 network. TAP devices exchange traffic between the two.

## Control cycle

The coordinator stores `physics_0000` as an all-zero placeholder. Control starts from `physics_0001`, which contains the configured initial state. Initial pressures and flows use zero placeholders. Each cycle `k` proceeds in this order.

1. PLC adapters write local sensor measurements from `physics_k` into PLC registers.
2. SCADA polls the PLCs and delivers remote values required by each PLC’s control rules.
3. After `logic_wait`, the coordinator collects output coils and merges them into `actuator_state_k`.
4. The physics adapter applies the actuator states to the hydraulic engine and publishes `physics_(k+1)`.

Filesystem markers in `src/sync/filesystem.py` coordinate processes. The Modbus interface is in `src/comm/modbus.py`. Register addresses come from the `%MD` and `%QX` declarations in generated ST. A hydraulic step advances model time. Cycle timings measure elapsed wall-clock time.

## External components

The physics adapter converts state data and calls the external hydraulic engine. The control module generates ST and invokes the OpenPLC toolchain. The network module generates ns-3 topology code. The EPANET solver, OpenPLC compiler, and ns-3 kernel are external dependencies. The configuration specifies hydraulic initialization and stepping order, including the `next-run` sequence.

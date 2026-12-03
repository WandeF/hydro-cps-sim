#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Print shell-safe values derived from config.yaml for orchestration scripts."""
from __future__ import annotations

import argparse
import shlex
from pathlib import Path

from src.core.config import load_yaml, resolve_config_path, resolve_output_dir
from src.network.network_sh_generation import _endpoint_entries, _linux_ifname, _safe_lower


def main() -> int:
    parser = argparse.ArgumentParser(description="Print shell exports for Hydro-CPS config paths")
    parser.add_argument("--config", required=True, type=Path)
    args = parser.parse_args()

    config_path = args.config.expanduser().resolve()
    cfg = load_yaml(config_path)
    output_dir = resolve_output_dir(config_path, cfg)
    openplc_path = resolve_config_path(config_path, cfg.get("openplc_path") or "../OpenPLC_v3")
    ns3_path = resolve_config_path(config_path, cfg.get("ns3_path") or "../ns-3-dev-git")
    iterations = int(cfg.get("iterations", 100) or 100)

    values = {
        "CONFIG_ABS": str(config_path),
        "OUTPUT_DIR": str(output_dir),
        "OPENPLC_PATH": str(openplc_path),
        "NS3_PATH": str(ns3_path),
        "ITERATIONS_FROM_CONFIG": str(iterations),
        "LOG_LEVEL_FROM_CONFIG": str(cfg.get("log_level", "debug")),
    }
    for key, value in values.items():
        print(f"{key}={shlex.quote(value)}")
    endpoints = _endpoint_entries(cfg)
    namespaces = [ep["namespace"] for ep in endpoints]
    links = [name for ep in endpoints for name in (
        ep["tap"], f"br-{_safe_lower(ep['name'])}",
        _linux_ifname(ep["name"], prefix="vr", suffix="root"),
    )]
    for key, items in (("NETWORK_NAMESPACES", namespaces), ("NETWORK_LINKS", links)):
        print(f"{key}=(" + " ".join(shlex.quote(item) for item in items) + ")")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

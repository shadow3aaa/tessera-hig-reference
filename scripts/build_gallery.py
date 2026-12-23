#!/usr/bin/env python3
"""Builds index.json and a visual Markdown README gallery for the captures branch."""

import datetime
import json
from pathlib import Path
import struct
import sys


def png_dimensions(path: Path) -> tuple[int, int]:
    with path.open("rb") as f:
        header = f.read(24)
        if len(header) >= 24 and header[:8] == b"\x89PNG\r\n\x1a\n":
            w, h = struct.unpack(">II", header[16:24])
            return int(w), int(h)
    return (0, 0)


def main() -> None:
    out_dir = Path(sys.argv[1]).resolve()
    targets = [
        ("macos-27", "macOS 27 Desktop Window (@2x)"),
        ("ios-27-iphone", "iOS 27 iPhone (@3x)"),
        ("ipados-27-ipad", "iPadOS 27 iPad (@2x)"),
    ]
    screens = [
        ("01_liquid_glass", "01 · Liquid Glass"),
        ("02_system_settings", "02 · System Settings"),
        ("03_controls_and_menus", "03 · Controls & Menus"),
        ("04_search_and_inputs", "04 · Search & Inputs"),
        ("05_collections", "05 · Collections & Tables"),
        ("06_indicators_and_empty", "06 · Progress & Gauges"),
        ("07_presentations", "07 · Sheets & Alerts"),
    ]

    summary = {
        "generatedAtUtc": datetime.datetime.now(datetime.timezone.utc).isoformat(),
        "targets": {},
    }

    md_lines = [
        "# Tessera Apple HIG 27 Reference Captures",
        "",
        "Lossless native screenshots, coordinate-space layout manifests (`.json`), and runtime semantic color & typography tokens (`design_tokens.json`) captured directly from **macOS 27**, **iOS 27**, and **iPadOS 27**.",
        "",
    ]

    for subdir, label in targets:
        tdir = out_dir / subdir
        if not tdir.is_dir():
            continue

        tokens_path = tdir / "design_tokens.json"
        tokens_info = None
        if tokens_path.is_file():
            tokens_info = json.loads(tokens_path.read_text(encoding="utf-8"))

        target_records = []
        device_desc = label

        md_lines.append(f"## {label}")
        if tokens_info:
            md_lines.append(
                f"- **OS Build**: `{tokens_info.get('osVersion', 'unknown')}` · "
                f"[`{subdir}/design_tokens.json`](./{subdir}/design_tokens.json) "
                f"({len(tokens_info.get('colors', []))} semantic colors, "
                f"{len(tokens_info.get('typography', []))} text styles)"
            )
        md_lines.append("")
        md_lines.append("| Screen | Light | Dark | Layout JSON |")
        md_lines.append("| --- | --- | --- | --- |")

        for screen_id, screen_title in screens:
            light_png = tdir / f"{screen_id}_light.png"
            dark_png = tdir / f"{screen_id}_dark.png"
            light_json = tdir / f"{screen_id}_light.json"
            dark_json = tdir / f"{screen_id}_dark.json"

            lw, lh = png_dimensions(light_png) if light_png.is_file() else (0, 0)
            dw, dh = png_dimensions(dark_png) if dark_png.is_file() else (0, 0)

            elem_count = 0
            if light_json.is_file():
                manifest = json.loads(light_json.read_text(encoding="utf-8"))
                elem_count = len(manifest.get("elements", []))
                device_desc = manifest.get("deviceName", device_desc)

            target_records.append(
                {
                    "screenId": screen_id,
                    "title": screen_title,
                    "deviceName": device_desc,
                    "lightPng": f"{subdir}/{screen_id}_light.png",
                    "darkPng": f"{subdir}/{screen_id}_dark.png",
                    "lightJson": f"{subdir}/{screen_id}_light.json",
                    "darkJson": f"{subdir}/{screen_id}_dark.json",
                    "pixelSize": {"width": lw, "height": lh},
                    "measuredElements": elem_count,
                }
            )

            md_lines.append(
                f"| **{screen_title}**<br>`{lw}×{lh} px`<br>{elem_count} probes "
                f"| <img src=\"./{subdir}/{screen_id}_light.png\" width=\"260\" /> "
                f"| <img src=\"./{subdir}/{screen_id}_dark.png\" width=\"260\" /> "
                f"| [light.json](./{subdir}/{screen_id}_light.json)<br>[dark.json](./{subdir}/{screen_id}_dark.json) |"
            )

        md_lines.append("")
        summary["targets"][subdir] = {
            "label": label,
            "deviceName": device_desc,
            "designTokens": f"{subdir}/design_tokens.json" if tokens_path.is_file() else None,
            "screens": target_records,
        }

    (out_dir / "index.json").write_text(
        json.dumps(summary, indent=2, sort_keys=True) + "\n", encoding="utf-8"
    )
    (out_dir / "README.md").write_text("\n".join(md_lines) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()

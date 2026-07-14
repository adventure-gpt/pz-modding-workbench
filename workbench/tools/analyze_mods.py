#!/usr/bin/env python3
"""Analyze local mod identities, event hooks, wrappers, and Java patch targets."""

from __future__ import annotations

import argparse
import json
import re
from collections import defaultdict
from datetime import datetime, timezone
from pathlib import Path


EVENT = re.compile(r"Events\.([A-Za-z0-9_]+)\.Add\s*\(")
ASSIGNMENT = re.compile(r"^\s*([A-Za-z_][\w.]*)\s*=\s*(?:function\b|[A-Za-z_][\w.]*\s*$)")
PATCH_TARGET = re.compile(r"(?:targetClass|className|target)\s*=\s*[\"']([^\"']+)")
ANNOTATION = re.compile(r"@(Patch|PatchMethod|Advice|Mixin|Inject)\b")


def parse_info(path: Path):
    values: dict[str, list[str]] = defaultdict(list)
    for raw in path.read_text(encoding="utf-8", errors="replace").splitlines():
        if "=" not in raw or raw.lstrip().startswith("#"):
            continue
        key, value = raw.split("=", 1)
        values[key.strip()].append(value.strip())
    return values


def top_folder(repo: Path, path: Path) -> str:
    try:
        return path.relative_to(repo).parts[0]
    except (ValueError, IndexError):
        return path.parent.name


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--workbench", type=Path, required=True)
    args = parser.parse_args()
    wb = args.workbench.resolve()
    config = json.loads((wb / "config" / "workbench.json").read_text(encoding="utf-8-sig"))
    repo = Path(config["paths"]["repoRoot"])

    mods: dict[str, dict] = {}
    source_roots = []
    exclusions = {name.casefold() for name in config.get("sourceExclusions", [])}
    for candidate in repo.iterdir():
        if not candidate.is_dir() or candidate.name == "PZWorkbench" or candidate.name.startswith("_"):
            continue
        if candidate.name.casefold() in exclusions:
            continue
        if candidate.name.startswith(("CFC-decompiled", "DCT-decompiled", "DCT-vanilla")):
            continue
        if (candidate / "workshop.txt").is_file() or (candidate / "mod.info").is_file() or (candidate / "Contents").is_dir():
            source_roots.append(candidate)

    for source_root in source_roots:
        for info_path in source_root.rglob("mod.info"):
            folder = source_root.name
            record = mods.setdefault(folder, {"folder": folder, "infos": [], "ids": set(), "requires": set(), "javaPackages": set(), "events": defaultdict(list), "assignments": defaultdict(list), "patchTargets": defaultdict(list)})
            info = parse_info(info_path)
            record["infos"].append(str(info_path))
            record["ids"].update(info.get("id", []))
            for value in info.get("require", []):
                record["requires"].update(item.strip("\\ ") for item in re.split(r"[;,]", value) if item.strip("\\ "))
            record["javaPackages"].update(info.get("javaPkgName", []))

    for folder, record in mods.items():
        root = repo / folder
        for path in root.rglob("*.lua"):
            relative = path.relative_to(root).as_posix()
            for number, line in enumerate(path.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
                for event in EVENT.findall(line):
                    record["events"][event].append(f"{relative}:{number}")
                assignment = ASSIGNMENT.match(line)
                if assignment:
                    symbol = assignment.group(1)
                    root_name = symbol.split(".", 1)[0]
                    if "." in symbol and root_name[:1].isupper():
                        record["assignments"][symbol].append(f"{relative}:{number}")
        for path in root.rglob("*.java"):
            relative = path.relative_to(root).as_posix()
            text = path.read_text(encoding="utf-8", errors="replace")
            if ANNOTATION.search(text):
                targets = PATCH_TARGET.findall(text) or ["(annotation present; generated parser found no literal target)"]
                for target in targets:
                    record["patchTargets"][target].append(relative)

    event_owners: dict[str, list[str]] = defaultdict(list)
    assignment_owners: dict[str, list[str]] = defaultdict(list)
    patch_owners: dict[str, list[str]] = defaultdict(list)
    id_owners: dict[str, list[str]] = defaultdict(list)
    package_owners: dict[str, list[str]] = defaultdict(list)
    for folder, record in mods.items():
        for key in record["events"]: event_owners[key].append(folder)
        for key in record["assignments"]: assignment_owners[key].append(folder)
        for key in record["patchTargets"]: patch_owners[key].append(folder)
        for key in record["ids"]: id_owners[key].append(folder)
        for key in record["javaPackages"]: package_owners[key].append(folder)

    serializable = {}
    for folder, record in mods.items():
        serializable[folder] = {
            "folder": folder,
            "infos": record["infos"],
            "ids": sorted(record["ids"]),
            "requires": sorted(record["requires"]),
            "javaPackages": sorted(record["javaPackages"]),
            "events": {k: v for k, v in sorted(record["events"].items())},
            "assignments": {k: v for k, v in sorted(record["assignments"].items())},
            "patchTargets": {k: v for k, v in sorted(record["patchTargets"].items())},
        }
    result = {
        "generatedAt": datetime.now(timezone.utc).isoformat(),
        "mods": serializable,
        "collisions": {
            "modIds": {k: v for k, v in id_owners.items() if len(v) > 1},
            "javaPackages": {k: v for k, v in package_owners.items() if len(v) > 1},
            "luaAssignments": {k: v for k, v in assignment_owners.items() if len(v) > 1},
            "javaPatchTargets": {k: v for k, v in patch_owners.items() if len(v) > 1},
            "sharedEvents": {k: v for k, v in event_owners.items() if len(v) > 1},
        },
    }
    state = wb / "state"
    state.mkdir(parents=True, exist_ok=True)
    (state / "compatibility.json").write_text(json.dumps(result, indent=2), encoding="utf-8")

    lines = ["# Local Mod Compatibility Inventory", "", f"Generated: {result['generatedAt']}", "", f"Scanned source folders with mod metadata: {len(mods)}", ""]
    for title, key in (("Duplicate Mod IDs", "modIds"), ("Duplicate Java Packages", "javaPackages"), ("Shared Lua Assignments", "luaAssignments"), ("Shared Java Patch Targets", "javaPatchTargets")):
        lines.extend([f"## {title}", ""])
        collisions = result["collisions"][key]
        if not collisions:
            lines.append("None detected by the generated scanner.")
        else:
            for name, owners in sorted(collisions.items()):
                lines.append(f"- `{name}`: {', '.join(sorted(owners))}")
        lines.append("")
    lines.extend(["## Shared Events", "", "Shared event use is not automatically a conflict. It identifies load-order and performance surfaces requiring inspection.", ""])
    for event, owners in sorted(result["collisions"]["sharedEvents"].items()):
        lines.append(f"- `{event}`: {', '.join(sorted(owners))}")
    (wb / "docs" / "generated" / "COMPATIBILITY.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(json.dumps({"mods": len(mods), "collisions": {k: len(v) for k, v in result["collisions"].items()}}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

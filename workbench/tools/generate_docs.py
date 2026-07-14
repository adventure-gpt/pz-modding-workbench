#!/usr/bin/env python3
"""Generate exact-build documentation from vanilla files and CFR output."""

from __future__ import annotations

import argparse
import csv
import hashlib
import json
import re
from collections import Counter, defaultdict
from datetime import datetime, timezone
from pathlib import Path


JAVA_TYPE = re.compile(r"\b(class|interface|enum|record)\s+([A-Za-z_$][\w$]*)")
LUA_FUNCTIONS = [
    re.compile(r"^\s*function\s+([\w.:]+)\s*\("),
    re.compile(r"^\s*([\w.]+)\s*=\s*function\s*\("),
]
LUA_EVENT_ADD = re.compile(r"Events\.([A-Za-z0-9_]+)\.Add\s*\(")
LUA_EVENT_TRIGGER = re.compile(r"triggerEvent\s*\(\s*[\"']([^\"']+)")
LUA_REQUIRE = re.compile(r"require\s*\(?\s*[\"']([^\"']+)")
SCRIPT_DEF = re.compile(
    r"^\s*(module|item|recipe|vehicle|template|sound|animation|evolvedrecipe|fixing|model|craftRecipe|entity)\s+([^\s{]+)",
    re.IGNORECASE,
)


def utc_now() -> str:
    return datetime.now(timezone.utc).isoformat()


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def latest_decompile(cache: Path, prefix: str) -> Path | None:
    candidates = [p for p in cache.glob(f"{prefix}-*") if (p / ".complete.json").is_file()]
    return max(candidates, key=lambda p: p.stat().st_mtime) if candidates else None


def package_name(relative: Path) -> str:
    return ".".join(relative.parts[:-1])


def parse_java_method(line: str, type_name: str):
    stripped = line.strip()
    if "(" not in stripped or stripped.startswith(("//", "/*", "*")):
        return None
    control = re.sub(r"^(?:}\s*)?(?:else\s+)?(?:[A-Za-z_$][\w$]*\s*:\s*)?", "", stripped)
    if re.match(r"^(?:if|for|while|switch|catch|try|do|synchronized)\s*\(", control):
        return None
    if control.startswith(("return ", "throw ", "new ", "case ", "assert ")):
        return None
    prefix, remainder = stripped.split("(", 1)
    if "=" in prefix or "->" in prefix:
        return None
    prefix = re.sub(r"^@[\w.]+(?:\([^)]*\))?\s*", "", prefix).strip()
    tokens = prefix.split()
    modifiers = {"public", "protected", "private", "static", "final", "abstract", "synchronized", "native", "strictfp", "default"}
    visibility = next((token for token in tokens if token in {"public", "protected", "private"}), "package")
    semantic = [token for token in tokens if token not in modifiers and not token.startswith("@")]
    if not semantic:
        return None
    method = semantic[-1]
    if not re.fullmatch(r"[A-Za-z_$][\w$]*", method):
        return None
    is_constructor = method == type_name
    if not is_constructor and len(semantic) < 2:
        return None
    params = remainder.split(")", 1)[0] if ")" in remainder else remainder
    return visibility, method, " ".join(params.split())


def scan_java(root: Path | None, source: str, classes_writer, methods_writer):
    package_counts: Counter[str] = Counter()
    class_count = 0
    method_count = 0
    first_party: dict[str, list[tuple[int, str, str]]] = defaultdict(list)
    bridge_hits: list[tuple[str, int, str]] = []
    if root is None:
        return package_counts, class_count, method_count, first_party, bridge_hits

    for path in sorted(root.rglob("*.java")):
        relative = path.relative_to(root)
        package = package_name(relative)
        package_counts[package] += 1
        text = path.read_text(encoding="utf-8", errors="replace")
        lines = text.splitlines()
        type_name = path.stem
        type_match = JAVA_TYPE.search(text[:8000])
        if type_match:
            type_name = type_match.group(2)
        fqcn = f"{package}.{type_name}" if package else type_name
        classes_writer.writerow([source, fqcn, package, relative.as_posix(), len(lines)])
        class_count += 1
        is_zb_first_party = source == "zombiebuddy" and package.startswith("me.zed_0xff.zombie_buddy")
        for number, line in enumerate(lines, 1):
            match = parse_java_method(line, type_name)
            if match:
                visibility, method, params = match
                methods_writer.writerow([source, fqcn, method, visibility, params, relative.as_posix(), number])
                method_count += 1
                if is_zb_first_party:
                    first_party[fqcn].append((number, method, params))
            if any(token in line for token in ("LuaManager", "LuaEventManager", "triggerEvent", "expose", "Kahlua")):
                bridge_hits.append((relative.as_posix(), number, line.strip()))
    return package_counts, class_count, method_count, first_party, bridge_hits


def scan_lua(root: Path, symbols_writer, events_writer, requires_writer):
    files = functions = 0
    event_adds: dict[str, list[tuple[str, int]]] = defaultdict(list)
    event_triggers: dict[str, list[tuple[str, int]]] = defaultdict(list)
    guards: Counter[str] = Counter()
    for path in sorted(root.rglob("*.lua")):
        files += 1
        relative = path.relative_to(root).as_posix()
        for number, line in enumerate(path.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
            for pattern in LUA_FUNCTIONS:
                match = pattern.search(line)
                if match:
                    symbols_writer.writerow([match.group(1), relative, number])
                    functions += 1
                    break
            for event in LUA_EVENT_ADD.findall(line):
                event_adds[event].append((relative, number))
                events_writer.writerow(["add", event, relative, number])
            for event in LUA_EVENT_TRIGGER.findall(line):
                event_triggers[event].append((relative, number))
                events_writer.writerow(["trigger", event, relative, number])
            for module in LUA_REQUIRE.findall(line):
                requires_writer.writerow([module, relative, number])
            for guard in ("isClient()", "isServer()", "isCoopHost()", "GameServer.server", "GameClient.client"):
                if guard in line:
                    guards[guard] += 1
    return files, functions, event_adds, event_triggers, guards


def scan_scripts(root: Path, writer):
    counts: Counter[str] = Counter()
    total = 0
    for path in sorted(root.rglob("*")):
        if not path.is_file() or path.suffix.lower() not in {".txt", ".script"}:
            continue
        relative = path.relative_to(root).as_posix()
        for number, line in enumerate(path.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
            match = SCRIPT_DEF.match(line)
            if match:
                kind = match.group(1).lower()
                name = match.group(2).rstrip("{")
                writer.writerow([kind, name, relative, number])
                counts[kind] += 1
                total += 1
    return counts, total


def markdown_table(rows, headers):
    out = ["| " + " | ".join(headers) + " |", "| " + " | ".join("---" for _ in headers) + " |"]
    out.extend("| " + " | ".join(str(value).replace("|", "\\|") for value in row) + " |" for row in rows)
    return "\n".join(out)


def fqcn_from_source_path(path: Path, marker: tuple[str, ...]) -> str | None:
    parts = path.parts
    for index in range(len(parts) - len(marker) + 1):
        if parts[index:index + len(marker)] == marker:
            relative = Path(*parts[index:]).with_suffix("")
            return ".".join(relative.parts)
    return None


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--workbench", type=Path, required=True)
    args = parser.parse_args()

    wb = args.workbench.resolve()
    config = json.loads((wb / "config" / "workbench.json").read_text(encoding="utf-8-sig"))
    game_root = Path(config["paths"]["gameRoot"])
    game_jar = Path(config["paths"]["gameJar"])
    zb_jar_value = config["paths"].get("zombieBuddyJar", "")
    zb_jar = Path(zb_jar_value) if zb_jar_value else None
    decompile_cache = wb / "cache" / "decompiled"
    game_decompiled = latest_decompile(decompile_cache, "projectzomboid")
    zb_decompiled = latest_decompile(decompile_cache, "zombiebuddy")
    generated = wb / "docs" / "generated"
    api_dir = generated / "api"
    api_dir.mkdir(parents=True, exist_ok=True)

    with (api_dir / "java-classes.csv").open("w", newline="", encoding="utf-8") as classes_file, \
         (api_dir / "java-methods.csv").open("w", newline="", encoding="utf-8") as methods_file:
        classes_writer = csv.writer(classes_file)
        methods_writer = csv.writer(methods_file)
        classes_writer.writerow(["source", "class", "package", "path", "lines"])
        methods_writer.writerow(["source", "class", "method", "visibility", "parameters", "path", "line"])
        game_java = scan_java(game_decompiled, "projectzomboid", classes_writer, methods_writer)
        zb_java = scan_java(zb_decompiled, "zombiebuddy", classes_writer, methods_writer)

    with (api_dir / "lua-symbols.csv").open("w", newline="", encoding="utf-8") as symbols_file, \
         (api_dir / "lua-events.csv").open("w", newline="", encoding="utf-8") as events_file, \
         (api_dir / "lua-requires.csv").open("w", newline="", encoding="utf-8") as requires_file:
        symbols_writer = csv.writer(symbols_file)
        events_writer = csv.writer(events_file)
        requires_writer = csv.writer(requires_file)
        symbols_writer.writerow(["symbol", "path", "line"])
        events_writer.writerow(["operation", "event", "path", "line"])
        requires_writer.writerow(["module", "path", "line"])
        lua = scan_lua(game_root / "media" / "lua", symbols_writer, events_writer, requires_writer)

    with (api_dir / "script-definitions.csv").open("w", newline="", encoding="utf-8") as script_file:
        script_writer = csv.writer(script_file)
        script_writer.writerow(["kind", "name", "path", "line"])
        script_counts, script_total = scan_scripts(game_root / "media" / "scripts", script_writer)

    generated_at = utc_now()
    game_hash = sha256(game_jar)
    zb_hash = sha256(zb_jar) if zb_jar and zb_jar.is_file() else None
    decomp_doc = [
        "# Decompilation and Documentation Baseline", "", f"Generated: {generated_at}", "",
        "## Exact Inputs", "",
        f"- Project Zomboid JAR: `{game_jar}`", f"- SHA-256: `{game_hash}`",
        f"- Decompiled cache: `{game_decompiled or 'not generated'}`", "",
        f"- ZombieBuddy JAR: `{zb_jar or 'not installed'}`", f"- SHA-256: `{zb_hash or 'not available'}`",
        f"- Decompiled cache: `{zb_decompiled or 'not generated'}`", "",
        "## Method", "",
        "CFR produces navigable reconstructed Java in a cache keyed by JAR hash. Generated class and method catalogs preserve source paths and lines. Public or ambiguous signatures should be confirmed with `javap`; behavior claims are confirmed against vanilla Lua/scripts or a real runtime.", "",
        "The complete decompiled trees are intentionally untracked cache artifacts. Their hashes, package/class/method catalogs, bridge references, and derived lifecycle/API documentation are reproducible and retained separately.", "",
        "## Coverage", "",
        f"- Project Zomboid reconstructed Java files: {game_java[1]:,}",
        f"- Project Zomboid indexed method-like declarations: {game_java[2]:,}",
        f"- ZombieBuddy reconstructed Java files: {zb_java[1]:,}",
        f"- ZombieBuddy indexed method-like declarations: {zb_java[2]:,}",
        f"- Vanilla Lua files: {lua[0]:,}", f"- Vanilla Lua functions: {lua[1]:,}",
        f"- Script definitions: {script_total:,}", "",
        "## Reproduction", "", "```powershell", ".\\PZWorkbench\\pz-workbench.ps1 fingerprint -Deep", ".\\PZWorkbench\\pz-workbench.ps1 decompile -Target all", ".\\PZWorkbench\\pz-workbench.ps1 document", ".\\PZWorkbench\\pz-workbench.ps1 index", "```",
    ]
    (generated / "DECOMPILATION.md").write_text("\n".join(decomp_doc) + "\n", encoding="utf-8")

    package_rows = []
    for source, counts in (("Project Zomboid", game_java[0]), ("ZombieBuddy", zb_java[0])):
        for package, count in counts.most_common():
            package_rows.append((source, package or "(default)", count))
    package_doc = ["# Java Package Catalog", "", f"Generated: {generated_at}", "", markdown_table(package_rows, ["Source", "Package", "Java files"]), ""]
    (generated / "JAVA_PACKAGES.md").write_text("\n".join(package_doc), encoding="utf-8")

    event_names = sorted(set(lua[2]) | set(lua[3]))
    event_rows = [(name, len(lua[2].get(name, [])), len(lua[3].get(name, []))) for name in event_names]
    event_doc = ["# Vanilla Lua Event Catalog", "", f"Generated: {generated_at}", "", markdown_table(event_rows, ["Event", "Lua registrations", "Lua triggers"]), "", "Java-side trigger references are indexed in `api/java-methods.csv` and the full-text database."]
    (generated / "LUA_EVENTS.md").write_text("\n".join(event_doc) + "\n", encoding="utf-8")

    script_rows = [(kind, count) for kind, count in script_counts.most_common()]
    script_doc = ["# Vanilla Script Definition Catalog", "", f"Generated: {generated_at}", "", markdown_table(script_rows, ["Definition kind", "Count"]), "", "The complete exact-name list with source file and line is generated in `api/script-definitions.csv` and indexed for search."]
    (generated / "SCRIPT_DEFINITIONS.md").write_text("\n".join(script_doc) + "\n", encoding="utf-8")

    first_party = zb_java[3]
    zb_lines = ["# Installed ZombieBuddy First-Party Class Catalog", "", f"Generated from `{zb_hash}` at {generated_at}.", "", "Bundled ByteBuddy, BouncyCastle, Gson, and ClassGraph classes remain in the full decompilation and search index but are separated from ZombieBuddy-owned classes here.", ""]
    for class_name in sorted(first_party):
        zb_lines.extend([f"## `{class_name}`", ""])
        methods = first_party[class_name]
        if methods:
            for line, method, params in methods:
                zb_lines.append(f"- `{method}({params})` (decompiled line {line})")
        else:
            zb_lines.append("- No method-like declarations recognized by the generated parser.")
        zb_lines.append("")
    (generated / "ZOMBIEBUDDY_CLASSES.md").write_text("\n".join(zb_lines), encoding="utf-8")

    upstream_root = wb / "cache" / "upstream" / "ZombieBuddy"
    upstream_source = upstream_root / "java" / "src" / "main" / "java"
    source_classes = set()
    if upstream_source.exists():
        for path in upstream_source.rglob("*.java"):
            relative = path.relative_to(upstream_source).with_suffix("")
            source_classes.add(".".join(relative.parts))
    binary_classes = set(first_party)
    upstream_manifest_path = wb / "docs" / "upstream" / "UPSTREAM_MANIFEST.json"
    upstream_manifest = json.loads(upstream_manifest_path.read_text(encoding="utf-8-sig")) if upstream_manifest_path.exists() else {}
    comparison = [
        "# ZombieBuddy Source/Binary Comparison", "", f"Generated: {generated_at}", "",
        f"- Installed binary: `2.3.2` / `{zb_hash}`",
        f"- Pinned upstream commit: `{upstream_manifest.get('zombieBuddyUpstreamCommit', 'unknown')}`",
        f"- First-party source files: {len(source_classes):,}",
        f"- First-party decompiled binary classes: {len(binary_classes):,}", "",
        "A class listed on only one side may reflect inner/generated classes, a newer upstream commit, packaging differences, or parser limitations. It is a review signal, not automatically a defect.", "",
        "## Present in pinned source but not installed binary catalog", "",
    ]
    source_only = sorted(source_classes - binary_classes)
    comparison.extend([f"- `{name}`" for name in source_only] or ["None."])
    comparison.extend(["", "## Present in installed binary catalog but not pinned source", ""])
    binary_only = sorted(binary_classes - source_classes)
    comparison.extend([f"- `{name}`" for name in binary_only] or ["None."])
    (generated / "ZOMBIEBUDDY_SOURCE_BINARY.md").write_text("\n".join(comparison) + "\n", encoding="utf-8")

    zb_root_value = config["paths"].get("zombieBuddy", "")
    installed_doc_root = Path(zb_root_value) / "doc" if zb_root_value else Path("__zombiebuddy_not_installed__")
    docs_lines = ["# Installed ZombieBuddy Documentation Inventory", "", f"Generated at {generated_at}.", "", "| Document | SHA-256 | Headings |", "| --- | --- | --- |"]
    for path in sorted(installed_doc_root.glob("*.md")):
        headings = [line.lstrip("# ").strip() for line in path.read_text(encoding="utf-8", errors="replace").splitlines() if line.startswith("#")]
        docs_lines.append(f"| `{path.name}` | `{sha256(path)}` | {'; '.join(headings).replace('|', '\\|')} |")
    if not installed_doc_root.exists():
        docs_lines.append("| _not installed_ | n/a | Use the mirrored upstream documentation until a local package is configured. |")
    docs_lines.extend(["", "Mirrored copies live under `docs/upstream/zombiebuddy/`; exact installed files outrank the pinned upstream branch when they differ."])
    (generated / "ZOMBIEBUDDY_DOCUMENTATION.md").write_text("\n".join(docs_lines) + "\n", encoding="utf-8")

    bridge_hits = game_java[4] + zb_java[4]
    bridge_doc = ["# Java/Lua Bridge Reference", "", f"Generated: {generated_at}", "", "This is a search-oriented inventory of reconstructed Java lines mentioning Lua managers, events, Kahlua, exposure, or event triggers. Confirm semantics in surrounding source and bytecode.", ""]
    for path, line, text in bridge_hits[:5000]:
        bridge_doc.append(f"- `{path}:{line}`: `{text[:240]}`")
    if len(bridge_hits) > 5000:
        bridge_doc.append(f"- Output capped at 5,000 of {len(bridge_hits):,} hits; use the search index for the remainder.")
    (generated / "LUA_JAVA_BRIDGES.md").write_text("\n".join(bridge_doc) + "\n", encoding="utf-8")

    lua_root = game_root / "media" / "lua"
    surface_counts = {}
    for surface in ("client", "server", "shared"):
        surface_root = lua_root / surface
        surface_counts[surface] = len(list(surface_root.rglob("*.lua"))) if surface_root.exists() else 0
    runtime_doc = [
        "# Exact-Build Runtime Surface Inventory", "", f"Generated: {generated_at}", "",
        f"- Client Lua files: {surface_counts['client']:,}",
        f"- Server Lua files: {surface_counts['server']:,}",
        f"- Shared Lua files: {surface_counts['shared']:,}",
        f"- Java/Lua bridge clues: {len(bridge_hits):,}", "",
        "## Guard occurrences", "",
    ]
    runtime_doc.extend([f"- `{name}`: {count:,}" for name, count in lua[4].most_common()] or ["No known guard strings found."])
    runtime_doc.extend([
        "", "## Authority map", "", "```mermaid", "flowchart LR",
        '  UI["Client UI and intent"] --> CC["Client command / timed action"]',
        '  CC --> HS["Hosted or dedicated server authority"]',
        '  HS --> WORLD["World, inventory, vehicle, and save mutation"]',
        '  WORLD --> SYNC["Authoritative synchronization"]',
        '  SYNC --> UI', "```", "",
        "This diagram is a required analysis frame, not a claim that every feature uses every edge. Each mod documents which edges it actually owns and which vanilla transport it preserves.",
    ])
    (generated / "RUNTIME_SURFACES.md").write_text("\n".join(runtime_doc) + "\n", encoding="utf-8")

    summary = {
        "generatedAt": generated_at,
        "inputs": {"projectZomboid": game_hash, "zombieBuddy": zb_hash},
        "decompilation": {"projectZomboid": str(game_decompiled) if game_decompiled else None, "zombieBuddy": str(zb_decompiled) if zb_decompiled else None},
        "counts": {"gameJavaFiles": game_java[1], "gameJavaMethods": game_java[2], "zombieBuddyJavaFiles": zb_java[1], "zombieBuddyJavaMethods": zb_java[2], "luaFiles": lua[0], "luaFunctions": lua[1], "scriptDefinitions": script_total},
    }
    (generated / "documentation-summary.json").write_text(json.dumps(summary, indent=2), encoding="utf-8")
    print(json.dumps(summary, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

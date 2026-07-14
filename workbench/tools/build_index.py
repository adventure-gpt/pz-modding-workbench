#!/usr/bin/env python3
"""Build and query a SQLite FTS index for exact local PZ engineering sources."""

from __future__ import annotations

import argparse
import hashlib
import json
import sqlite3
from pathlib import Path


TEXT_EXTENSIONS = {".lua", ".java", ".md", ".txt", ".json", ".info", ".script", ".properties", ".xml", ".csv", ".ps1", ".psm1", ".py"}
MAX_FILE_BYTES = 4 * 1024 * 1024


def iter_files(root: Path):
    if not root.exists():
        return
    for path in root.rglob("*"):
        if not path.is_file() or path.suffix.lower() not in TEXT_EXTENSIONS:
            continue
        if path.stat().st_size > MAX_FILE_BYTES:
            continue
        yield path


def roots_for(workbench: Path, config: dict):
    repo = Path(config["paths"]["repoRoot"])
    game = Path(config["paths"]["gameRoot"])
    roots = [
        ("workbench-docs", workbench / "docs"),
        ("workbench-knowledge", workbench / "knowledge"),
        ("workbench-profiles", workbench / "profiles"),
        ("workbench-tools", workbench / "tools"),
        ("vanilla-lua", game / "media" / "lua"),
        ("vanilla-scripts", game / "media" / "scripts"),
    ]
    zombie_buddy = config["paths"].get("zombieBuddy", "")
    if zombie_buddy:
        roots.append(("zombiebuddy-installed", Path(zombie_buddy)))
    exclusions = {name.casefold() for name in config.get("sourceExclusions", [])}
    for path in repo.iterdir():
        if not path.is_dir() or path.name == "PZWorkbench" or path.name.startswith("_"):
            continue
        if path.name.casefold() in exclusions:
            continue
        if path.name.startswith(("CFC-decompiled", "DCT-decompiled", "DCT-vanilla")):
            continue
        has_identity = (
            (path / "workshop.txt").is_file()
            or (path / "mod.info").is_file()
            or (path / "Contents").is_dir()
        )
        if has_identity:
            roots.append((f"mod:{path.name}", path))
    decompiled = workbench / "cache" / "decompiled"
    if decompiled.exists():
        roots.extend(("decompiled", path) for path in decompiled.iterdir() if path.is_dir())
    return roots


def build(workbench: Path, config: dict) -> Path:
    state = workbench / "state"
    state.mkdir(parents=True, exist_ok=True)
    db_path = state / "search.db"
    if db_path.exists():
        db_path.unlink()
    db = sqlite3.connect(db_path)
    try:
        db.execute("PRAGMA journal_mode=WAL")
        db.execute("CREATE TABLE files(id INTEGER PRIMARY KEY, source TEXT, path TEXT, sha256 TEXT, bytes INTEGER)")
        db.execute("CREATE VIRTUAL TABLE content USING fts5(file_id UNINDEXED, source, path, body, tokenize='unicode61')")
        seen: set[str] = set()
        rows = 0
        for source, root in roots_for(workbench, config):
            if not root.exists():
                continue
            for path in iter_files(root):
                resolved = str(path.resolve()).lower()
                if resolved in seen:
                    continue
                seen.add(resolved)
                data = path.read_bytes()
                text = data.decode("utf-8", errors="replace")
                digest = hashlib.sha256(data).hexdigest()
                cursor = db.execute("INSERT INTO files(source,path,sha256,bytes) VALUES(?,?,?,?)", (source, str(path), digest, len(data)))
                db.execute("INSERT INTO content(file_id,source,path,body) VALUES(?,?,?,?)", (cursor.lastrowid, source, str(path), text))
                rows += 1
                if rows % 1000 == 0:
                    db.commit()
        db.commit()
        (state / "search-summary.json").write_text(json.dumps({"database": str(db_path), "files": rows}, indent=2), encoding="utf-8")
        print(json.dumps({"database": str(db_path), "files": rows}, indent=2))
    finally:
        db.close()
    return db_path


def query(db_path: Path, text: str):
    if not db_path.exists():
        raise SystemExit("Search database does not exist. Run the index command first.")
    db = sqlite3.connect(db_path)
    try:
        rows = db.execute(
            "SELECT source, path, snippet(content, 3, '[', ']', ' ... ', 24), bm25(content) "
            "FROM content WHERE content MATCH ? ORDER BY bm25(content) LIMIT 40",
            (text,),
        ).fetchall()
        for source, path, snippet, rank in rows:
            print(f"[{source}] {path}\n  {snippet.replace(chr(10), ' ')}\n  rank={rank:.4f}")
    finally:
        db.close()


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--workbench", type=Path, required=True)
    parser.add_argument("--query")
    args = parser.parse_args()
    workbench = args.workbench.resolve()
    config = json.loads((workbench / "config" / "workbench.json").read_text(encoding="utf-8-sig"))
    db_path = workbench / "state" / "search.db"
    if args.query:
        query(db_path, args.query)
    else:
        build(workbench, config)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

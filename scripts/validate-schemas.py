#!/usr/bin/env python3
"""Validate the JSON Schemas, every built-in theme and the example config.

Usage: scripts/validate-schemas.py [repo-root]
"""
import json
import sys
from pathlib import Path

from jsonschema import Draft202012Validator

root = Path(sys.argv[1] if len(sys.argv) > 1 else ".")
failed = False


def load(path: Path):
    with path.open() as f:
        return json.load(f)


def validate(schema_path: Path, files: list[Path]) -> None:
    global failed
    schema = load(schema_path)
    Draft202012Validator.check_schema(schema)
    validator = Draft202012Validator(schema)
    for path in files:
        errors = sorted(validator.iter_errors(load(path)), key=lambda e: list(e.path))
        for error in errors:
            where = "/".join(str(p) for p in error.path) or "(root)"
            print(f"{path.relative_to(root)}: {where}: {error.message}")
            failed = True
        if not errors:
            print(f"ok  {path.relative_to(root)}")


themes = sorted((root / "themes").glob("*.json"))
validate(root / "schema/theme.schema.json", themes)
validate(root / "schema/config.schema.json", [root / "examples/config.json"])

for path in themes:
    theme_id = load(path)["id"]
    if path.stem != theme_id:
        print(f"{path.relative_to(root)}: id {theme_id!r} does not match the file name")
        failed = True

sys.exit(1 if failed else 0)

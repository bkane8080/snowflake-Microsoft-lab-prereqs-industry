"""Render read-only Iceberg registration SQL with observed metadata paths."""

import argparse
import json
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
MARKER = "CROSSLAB_METADATA_REQUIRED"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("metadata", type=Path)
    parser.add_argument("--columns", choices=("upper", "source"), required=True)
    args = parser.parse_args()
    paths = json.loads(args.metadata.read_text(encoding="utf-8-sig"))
    expected = json.loads((HERE / "metadata.example.json").read_text(encoding="utf-8"))
    if not isinstance(paths, dict) or set(paths) != set(expected):
        parser.error("Provide one actual metadata path for each of the five tables")
    scripts = {}
    for name in ("09_register_onelake", "10_normalize_onelake", "11_validate_onelake"):
        suffix = f"_{args.columns}" if name.startswith("10") else ""
        scripts[name] = (HERE / "templates" / f"{name}{suffix}.sql.template").read_text(encoding="utf-8")
    for table, template in expected.items():
        path = paths[table]
        pattern = re.escape(template).replace(re.escape("<OBSERVED>"), r"[A-Za-z0-9_-]+")
        if not isinstance(path, str) or MARKER in path or not re.fullmatch(pattern, path):
            parser.error(f"Invalid observed metadata path for {table}")
        scripts["09_register_onelake"] = scripts["09_register_onelake"].replace(template.replace("<OBSERVED>", MARKER), path)
    if MARKER in scripts["09_register_onelake"] or any((HERE / "sql" / f"{name}.sql").exists() for name in scripts):
        parser.error("Unresolved metadata or SQL files already exist; use a fresh extraction")
    for name, content in scripts.items():
        with (HERE / "sql" / f"{name}.sql").open("x", encoding="utf-8", newline="\n") as stream:
            stream.write(content)


if __name__ == "__main__":
    main()
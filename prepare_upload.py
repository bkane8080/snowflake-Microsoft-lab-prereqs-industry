"""Generate upload SQL after extracting a released workshop ZIP."""

import hashlib
import json
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent


def main():
    kit = json.loads((HERE / "manifest.json").read_text(encoding="utf-8"))
    database = kit["database"]
    if not re.fullmatch(r"CROSSLAB_(FINANCE|REFINERY)_G01", database) or len(kit["tables"]) != 5:
        raise ValueError("Unexpected workshop manifest")
    commands = []
    for table, spec in kit["tables"].items():
        if not re.fullmatch(r"[A-Za-z][A-Za-z0-9]+", table):
            raise ValueError("Unexpected table name")
        path = HERE / "data" / f"{table}.csv"
        if hashlib.sha256(path.read_bytes()).hexdigest() != spec["sha256"]:
            raise ValueError(f"CSV has changed: {table}")
        name = path.resolve().as_posix()
        if name.startswith("//") or any(ch in name for ch in "*?[]\r\n\\"):
            raise ValueError("Extract the kit to a local path without glob characters")
        uri = "file://" + name.replace("'", "''")
        commands.append(f"PUT '{uri}' @{database}.KIT.KIT_FILES AUTO_COMPRESS = FALSE OVERWRITE = FALSE;")
    commands.append(f"LIST @{database}.KIT.KIT_FILES;")
    dest = HERE / "sql" / "02_upload_cli.sql"
    with dest.open("x", encoding="utf-8", newline="\n") as stream:
        stream.write("\n".join(commands) + "\n")
    print(dest)


if __name__ == "__main__":
    main()
"""Extract the supplied UI source without executing Roblox or game code."""

from pathlib import Path
import argparse
import hashlib
import json
import re


OUTPUT = Path(__file__).resolve().parent


def rename_identifiers(source: str, names: dict[str, str]) -> str:
    """Rename whole identifier tokens, preserving quoted strings and comments."""
    tokens = re.compile(
        r"--\[(=*)\[.*?\]\1\]|--[^\n]*"
        r"|\[(=*)\[.*?\]\2\]"
        r"|'(?:\\.|[^'\\])*'|\"(?:\\.|[^\"\\])*\""
        r"|\b[A-Za-z_][A-Za-z_0-9]*\b",
        re.DOTALL,
    )
    def replace(match: re.Match[str]) -> str:
        token = match.group()
        if token not in names:
            return token
        prefix = source[:match.start()].rstrip()
        # Public property/method names are not local variable identifiers.
        # In particular, preserve Library.tween while renaming the tween service.
        if prefix.endswith(":") or (prefix.endswith(".") and not prefix.endswith("..")):
            return token
        return names[token]

    return tokens.sub(replace, source)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, help="Path to the original, unformatted animediceoutput.luau")
    args = parser.parse_args()
    original_bytes = args.source.read_bytes()
    original = original_bytes.decode("utf-8-sig").replace("\r\n", "\n")
    lines = original.splitlines(keepends=True)
    assert lines[9].strip() == "local t2 = (function()"
    assert lines[2196].strip() == "end)()"
    assert lines[2200].strip() == "local function mkfn()"
    assert lines[2640].strip() == "end"

    # Preserve the original IIFE's lexical scope and its complete embedded logo.
    core = "return (function()\n" + "".join(lines[10:2197])
    core = rename_identifiers(core, {
        "t2": "Settings", "t3": "Connections", "t4": "Library",
        "cfg": "Config", "cls": "Page", "plrs": "Players",
        "uis": "UserInputService", "tween": "TweenService", "run": "RunService",
        "lplr": "LocalPlayer", "try": "SetIdentity",
        "fn": "TrackConnection", "fn2": "SaveCallback",
    })
    header = (
        "-- Extracted from animediceoutput.luau, original lines 10-2197.\n"
        "-- Full original UI implementation, including the embedded logo.\n"
        "-- Formatting and descriptive identifier changes only; see README.md for quirks.\n"
        "-- Loading this file creates one UI immediately and returns its Library object.\n\n"
    )
    (OUTPUT / "Library.luau").write_text(header + core, encoding="utf-8")

    # Preserve the entire high-level adapter, including its original settings pages.
    adapter = "".join(line[1:] if line.startswith("\t") else line for line in lines[2201:2640])
    adapter = rename_identifiers(adapter, {"t3": "Library", "t4": "Window"})
    adapter_header = (
        "-- Extracted adapter from animediceoutput.luau, original lines 2201-2641.\n"
        "-- Kept for compatibility; it retains the original game-specific globals and paths.\n"
        "-- Prefer the native API demonstrated in Example.luau for new UI scripts.\n"
        "local t = getgenv()\n\n"
    )
    (OUTPUT / "WindowAdapter.luau").write_text(adapter_header + adapter, encoding="utf-8")
    (OUTPUT / "animediceoutput.formatted.luau").write_text(original, encoding="utf-8")

    manifest = {
        "source": args.source.name,
        "source_sha256": hashlib.sha256(original_bytes).hexdigest(),
        "source_lines": len(lines),
        "library_source_lines": [10, 2197],
        "adapter_source_lines": [2201, 2641],
        "behavior_changes": [],
        "notes": [
            "The complete original script is also saved for formatting.",
            "No game code was executed.",
            "Roblox runtime behavior has not been tested.",
        ],
    }
    (OUTPUT / "extraction.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(manifest, indent=2))


if __name__ == "__main__":
    main()

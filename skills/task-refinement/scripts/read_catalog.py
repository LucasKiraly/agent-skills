#!/usr/bin/env python3
"""Reads a local `.xlsx` task catalog and prints each sheet as Markdown."""

from collections.abc import Sequence
from pathlib import Path
import re
import sys
import xml.etree.ElementTree as ET
import zipfile

_MAIN_NS = "http://schemas.openxmlformats.org/spreadsheetml/2006/main"
_REL_NS = "http://schemas.openxmlformats.org/officeDocument/2006/relationships"
_PKG_REL_NS = "http://schemas.openxmlformats.org/package/2006/relationships"
_COL_RE = re.compile(r"^([A-Z]+)")


def _column_index(cell_ref: str) -> int:
    match = _COL_RE.match(cell_ref)
    if match is None:
        return 0
    index = 0
    for char in match.group(1):
        index = index * 26 + (ord(char) - ord("A") + 1)
    return index - 1


def _format_table(rows: Sequence[Sequence[str]]) -> str:
    non_empty = [row for row in rows if any(cell.strip() for cell in row)]
    if not non_empty:
        return "_Empty sheet_"

    width = max(len(row) for row in non_empty)
    padded = [
        [" ".join(cell.replace("|", "\\|").splitlines()).strip() for cell in row]
        + [""] * (width - len(row))
        for row in non_empty
    ]

    lines = [
        "| " + " | ".join(padded[0]) + " |",
        "| " + " | ".join(["---"] * width) + " |",
        *("| " + " | ".join(row) + " |" for row in padded[1:]),
    ]
    return "\n".join(lines)


def _read_shared_strings(archive: zipfile.ZipFile) -> list[str]:
    if "xl/sharedStrings.xml" not in archive.namelist():
        return []
    root = ET.fromstring(archive.read("xl/sharedStrings.xml"))
    return [
        "".join(node.text or "" for node in item.iter(f"{{{_MAIN_NS}}}t"))
        for item in root.findall(f"{{{_MAIN_NS}}}si")
    ]


def _resolve_sheets(archive: zipfile.ZipFile) -> list[tuple[str, str]]:
    workbook = ET.fromstring(archive.read("xl/workbook.xml"))
    rels = ET.fromstring(archive.read("xl/_rels/workbook.xml.rels"))
    targets = {
        rel.attrib["Id"]: rel.attrib["Target"].lstrip("/")
        for rel in rels.findall(f"{{{_PKG_REL_NS}}}Relationship")
    }

    sheets: list[tuple[str, str]] = []
    for sheet in workbook.findall(f".//{{{_MAIN_NS}}}sheet"):
        target = targets[sheet.attrib[f"{{{_REL_NS}}}id"]]
        if not target.startswith("xl/"):
            target = f"xl/{target}"
        sheets.append((sheet.attrib["name"], target))
    return sheets


def _cell_value(cell: ET.Element, shared_strings: Sequence[str]) -> str:
    cell_type = cell.attrib.get("t")
    if cell_type == "inlineStr":
        return "".join(node.text or "" for node in cell.iter(f"{{{_MAIN_NS}}}t"))

    value_node = cell.find(f"{{{_MAIN_NS}}}v")
    if value_node is None or value_node.text is None:
        return ""

    raw = value_node.text
    if cell_type == "s":
        idx = int(raw)
        return shared_strings[idx] if 0 <= idx < len(shared_strings) else ""
    if cell_type == "b":
        return "TRUE" if raw == "1" else "FALSE"
    return raw


def read_catalog(path: Path) -> str:
    """Reads an `.xlsx` catalog and formats each sheet as a Markdown table.

    Args:
        path: The path to the `.xlsx` catalog file.

    Returns:
        The formatted Markdown output for all sheets.

    Raises:
        FileNotFoundError: If the file does not exist.
        ValueError: If the file is not an `.xlsx` workbook.
    """
    if not path.is_file():
        raise FileNotFoundError(f"Catalog file not found: {path}")
    if path.suffix.lower() != ".xlsx":
        raise ValueError(f"Expected an .xlsx file, got: {path.suffix or path.name}")

    sections: list[str] = []
    with zipfile.ZipFile(path) as archive:
        shared_strings = _read_shared_strings(archive)
        for name, target in _resolve_sheets(archive):
            root = ET.fromstring(archive.read(target))
            rows: list[list[str]] = []
            for row_node in root.findall(f".//{{{_MAIN_NS}}}sheetData/{{{_MAIN_NS}}}row"):
                cells = {
                    _column_index(cell.attrib.get("r", "")): _cell_value(cell, shared_strings)
                    for cell in row_node.findall(f"{{{_MAIN_NS}}}c")
                }
                if cells:
                    rows.append([cells.get(i, "") for i in range(max(cells) + 1)])
            sections.append(f"## {name}\n\n{_format_table(rows)}")
    return "\n\n".join(sections)


def main(argv: Sequence[str]) -> int:
    """Runs the `.xlsx` catalog reader CLI.

    Args:
        argv: The command-line arguments excluding the script name.

    Returns:
        Zero on success, or a non-zero exit code on failure.
    """
    if len(argv) != 1:
        print("Usage: read_catalog.py <catalog.xlsx>", file=sys.stderr)
        return 2

    try:
        print(read_catalog(Path(argv[0])))
    except (FileNotFoundError, ValueError, zipfile.BadZipFile) as err:
        print(f"Error: {err}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))

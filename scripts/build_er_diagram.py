#!/usr/bin/env python3
"""Generate the CampusFound entity-relationship diagram.

The script writes docs/er-diagram.svg and converts it to docs/er-diagram.png
with headless Chrome (or Edge).  It is a documentation helper, not part of
the Rails application runtime.
"""

from __future__ import annotations

import html
import shutil
import subprocess
import tempfile
from pathlib import Path


ROOT = Path(__file__).resolve().parent.parent
DOCS = ROOT / "docs"
CHROME_CANDIDATES = [
    Path(r"C:\Program Files\Google\Chrome\Application\chrome.exe"),
    Path(r"C:\Program Files (x86)\Google\Chrome\Application\chrome.exe"),
    Path(r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"),
    Path(r"C:\Program Files\Microsoft\Edge\Application\msedge.exe"),
]


def chrome_path() -> Path:
    for candidate in CHROME_CANDIDATES:
        if candidate.exists():
            return candidate
    raise RuntimeError("Chrome or Edge was not found for PNG rendering.")


def esc(value: str) -> str:
    return html.escape(value, quote=True)


def build_svg() -> str:
    width, height = 1280, 900
    parts: list[str] = [
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" '
        f'viewBox="0 0 {width} {height}" role="img" '
        'aria-label="CampusFound database ER diagram">',
        "<defs>",
        '<marker id="arrow" markerWidth="10" markerHeight="10" refX="8" refY="3" '
        'orient="auto" markerUnits="strokeWidth">'
        '<path d="M0,0 L0,6 L9,3 z" fill="#64748b"/></marker>',
        '<filter id="shadow" x="-10%" y="-10%" width="120%" height="130%">'
        '<feDropShadow dx="0" dy="4" stdDeviation="6" flood-color="#0f172a" '
        'flood-opacity="0.12"/></filter>',
        "</defs>",
        '<rect width="1280" height="900" fill="#f8fafc"/>',
        '<text x="50" y="45" font-family="Segoe UI, Arial, sans-serif" '
        'font-size="26" font-weight="700" fill="#0f172a">CampusFound Database</text>',
        '<text x="50" y="70" font-family="Segoe UI, Arial, sans-serif" '
        'font-size="13" fill="#64748b">Entity-relationship diagram for the '
        'SQLite schema in db/schema.rb · Task 6</text>',
    ]

    boxes = [
        {
            "name": "users",
            "x": 50, "y": 130, "w": 430, "color": "#0284c7",
            "rows": [
                "id INTEGER PRIMARY KEY",
                "name VARCHAR NOT NULL",
                "email VARCHAR NOT NULL",
                "role VARCHAR NOT NULL DEFAULT 'student'",
                "password_digest VARCHAR NOT NULL",
            ],
            "notes": [
                "UNIQUE INDEX lower(trim(email))",
                "CHECK role IN ('student', 'staff')",
                "timestamps: created_at, updated_at",
            ],
        },
        {
            "name": "items",
            "x": 640, "y": 110, "w": 540, "color": "#7c3aed",
            "rows": [
                "id INTEGER PRIMARY KEY",
                "user_id INTEGER NOT NULL FK → users.id",
                "title VARCHAR NOT NULL",
                "description TEXT NOT NULL",
                "kind VARCHAR NOT NULL DEFAULT 'lost'",
                "category VARCHAR NOT NULL",
                "location VARCHAR NOT NULL",
                "occurred_on DATE NOT NULL",
                "status VARCHAR NOT NULL DEFAULT 'open'",
            ],
            "notes": [
                "CHECK kind IN ('lost', 'found')",
                "CHECK status IN ('open', 'claimed', 'resolved')",
                "timestamps: created_at, updated_at",
            ],
        },
        {
            "name": "claims",
            "x": 640, "y": 560, "w": 540, "color": "#d97706",
            "rows": [
                "id INTEGER PRIMARY KEY",
                "item_id INTEGER NOT NULL FK → items.id",
                "claimant_id INTEGER NOT NULL FK → users.id",
                "message TEXT NOT NULL",
                "status VARCHAR NOT NULL DEFAULT 'pending'",
            ],
            "notes": [
                "UNIQUE (item_id, claimant_id)",
                "CHECK status IN ('pending', 'approved', 'rejected')",
                "timestamps: created_at, updated_at",
            ],
        },
    ]

    parts.extend([
        '<g stroke="#64748b" stroke-width="2" fill="none" marker-end="url(#arrow)">',
        # users (1) -> items (N)
        '<path d="M 480 250 H 634"/>',
        # items (1) -> claims (N)
        '<path d="M 910 484 V 554"/>',
        # users (1) -> claims (N), routed below the items box
        '<path d="M 265 386 V 680 H 634"/>',
        "</g>",
        '<g font-family="Segoe UI, Arial, sans-serif" font-size="12" '
        'font-weight="600" fill="#475569" text-anchor="middle">',
        '<text x="550" y="232">posts</text>',
        '<text x="494" y="274">1</text>',
        '<text x="620" y="274">N</text>',
        '<text x="928" y="522" text-anchor="start">has</text>',
        '<text x="922" y="504" text-anchor="start">1</text>',
        '<text x="922" y="550" text-anchor="start">N</text>',
        '<text x="455" y="662">submits claims</text>',
        '<text x="278" y="666">1</text>',
        '<text x="620" y="704">N</text>',
        "</g>",
    ])

    for box in boxes:
        x, y, w = box["x"], box["y"], box["w"]
        rows, notes = box["rows"], box["notes"]
        box_height = 40 + len(rows) * 26 + len(notes) * 22 + 14
        parts.append(
            f'<rect x="{x}" y="{y}" width="{w}" height="{box_height}" rx="12" '
            f'fill="#ffffff" stroke="{box["color"]}" stroke-width="1.5" filter="url(#shadow)"/>'
        )
        parts.append(
            f'<path d="M {x + 12},{y} H {x + w - 12} Q {x + w},{y} {x + w},{y + 12} '
            f'V {y + 40} H {x} V {y + 12} Q {x},{y} {x + 12},{y} Z" '
            f'fill="{box["color"]}"/>'
        )
        parts.append(
            f'<text x="{x + 16}" y="{y + 27}" font-family="Segoe UI, Arial, sans-serif" '
            f'font-size="16" font-weight="700" fill="#ffffff">{esc(box["name"])}</text>'
        )
        for index, row in enumerate(rows):
            baseline = y + 40 + 18 + index * 26
            parts.append(
                f'<text x="{x + 16}" y="{baseline}" '
                'font-family="Consolas, Courier New, monospace" font-size="13" '
                f'fill="#1e293b" xml:space="preserve">{esc(row)}</text>'
            )
        for index, note in enumerate(notes):
            baseline = y + 40 + 18 + len(rows) * 26 + index * 22
            parts.append(
                f'<text x="{x + 16}" y="{baseline}" '
                'font-family="Consolas, Courier New, monospace" font-size="11.5" '
                f'fill="{box["color"]}" xml:space="preserve">{esc(note)}</text>'
            )

    parts.extend([
        '<text x="50" y="862" font-family="Segoe UI, Arial, sans-serif" '
        'font-size="12" fill="#64748b">PK = primary key · FK = foreign key · '
        'arrows point to the child (many) side · all three foreign keys use '
        'ON DELETE CASCADE</text>',
        '<text x="1230" y="862" font-family="Segoe UI, Arial, sans-serif" '
        'font-size="12" fill="#94a3b8" text-anchor="end">generated from db/schema.rb</text>',
        "</svg>",
    ])
    return "\n".join(parts)


def main() -> None:
    DOCS.mkdir(parents=True, exist_ok=True)
    svg = build_svg()
    svg_path = DOCS / "er-diagram.svg"
    svg_path.write_text(svg, encoding="utf-8", newline="\n")
    page = (
        "<!doctype html><html><head><meta charset='utf-8'>"
        "<style>html,body{margin:0;padding:0;background:#f8fafc}svg{display:block}</style>"
        f"</head><body>{svg}</body></html>"
    )
    chrome = chrome_path()
    with tempfile.TemporaryDirectory(prefix="campusfound-erd-") as tmp:
        html_path = Path(tmp) / "diagram.html"
        png_path = Path(tmp) / "diagram.png"
        html_path.write_text(page, encoding="utf-8")
        args = [
            chrome,
            "--headless=new",
            "--disable-gpu",
            "--hide-scrollbars",
            "--no-first-run",
            "--no-default-browser-check",
            f"--user-data-dir={Path(tmp) / 'profile'}",
            "--force-device-scale-factor=2",
            "--window-size=1280,900",
            "--virtual-time-budget=2000",
            f"--screenshot={png_path}",
            html_path.as_uri(),
        ]
        result = subprocess.run(
            [str(part) for part in args],
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            timeout=120,
        )
        if result.returncode != 0 or not png_path.exists():
            raise RuntimeError(
                f"Chrome rendering failed ({result.returncode}):\n"
                f"{result.stdout}\n{result.stderr}"
            )
        shutil.copyfile(png_path, DOCS / "er-diagram.png")
    print("Wrote docs/er-diagram.svg and docs/er-diagram.png")


if __name__ == "__main__":
    main()

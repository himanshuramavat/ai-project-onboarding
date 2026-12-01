#!/usr/bin/env python3
"""Render docs/stats/usage.svg from a committed history CSV (Python stdlib only).

The SVG uses prefers-color-scheme so it reads clearly on both GitHub light and
dark themes. Pass --theme light|dark to bake a single theme (for PNG previews).
"""
from __future__ import annotations

import argparse
import csv
import math
import os
import sys
from dataclasses import dataclass
from datetime import date, datetime
from typing import Optional
from xml.sax.saxutils import escape

SERIES = (
    # key, label, short KPI label, light stroke, dark stroke
    ("stars", "Stars", "Stars", "#bf8700", "#d4a72c"),
    ("clones_14d", "Clones (14d)", "Clones", "#0969da", "#58a6ff"),
    ("unique_cloners_14d", "Unique cloners (14d)", "Unique cloners", "#1a7f37", "#3fb950"),
    ("views_14d", "Views (14d)", "Views", "#8250df", "#bc8cff"),
    ("install_downloads", "install.sh downloads", "install.sh", "#0d9488", "#2ec4b6"),
)

CSV_FIELDS = [
    "date",
    "stars",
    "forks",
    "watchers",
    "open_issues",
    "install_downloads",
    "clones_14d",
    "unique_cloners_14d",
    "views_14d",
    "unique_visitors_14d",
]

WIDTH = 880
PAD = 24
KPI_H = 62
PANEL_H = 86
AXIS_H = 28
FOOTER_H = 52
TITLE_H = 64


@dataclass
class Point:
    day: date
    values: dict[str, Optional[int]]


def parse_int(raw: str) -> Optional[int]:
    raw = (raw or "").strip()
    if raw == "" or raw in {"—", "-", "n/a", "NA", "null"}:
        return None
    try:
        return int(float(raw))
    except ValueError:
        return None


def parse_day(raw: str) -> date:
    return datetime.strptime(raw.strip()[:10], "%Y-%m-%d").date()


def format_number(n: Optional[int]) -> str:
    if n is None:
        return "n/a"
    sign = "-" if n < 0 else ""
    n = abs(n)
    if n >= 1_000_000:
        val = n / 1_000_000
        s = f"{val:.1f}".rstrip("0").rstrip(".")
        return f"{sign}{s}M"
    if n >= 10_000:
        val = n / 1_000
        s = f"{val:.1f}".rstrip("0").rstrip(".")
        return f"{sign}{s}k"
    return f"{sign}{n:,}"


def nice_max(n: float) -> int:
    if n <= 0:
        return 1
    padded = n * 1.15
    exp = 10 ** math.floor(math.log10(padded))
    for mult in (1, 2, 5, 10):
        candidate = int(mult * exp)
        if candidate >= padded:
            return candidate
    return int(10 * exp)


def ticks(ymax: int) -> list[int]:
    if ymax <= 1:
        return [0, 1]
    if ymax <= 4:
        return list(range(0, ymax + 1))
    return [0, ymax // 2, ymax]


def load_history(path: str) -> list[Point]:
    if not os.path.exists(path):
        return []
    points: list[Point] = []
    with open(path, newline="", encoding="utf-8") as fh:
        reader = csv.DictReader(fh)
        for row in reader:
            if not row.get("date"):
                continue
            values = {key: parse_int(row.get(key, "")) for key in CSV_FIELDS if key != "date"}
            points.append(Point(day=parse_day(row["date"]), values=values))
    points.sort(key=lambda p: p.day)
    return points


def upsert_history(path: str, day: date, values: dict[str, Optional[int]]) -> list[Point]:
    points = [p for p in load_history(path) if p.day != day]
    points.append(Point(day=day, values=values))
    points.sort(key=lambda p: p.day)
    os.makedirs(os.path.dirname(path) or ".", exist_ok=True)
    with open(path, "w", newline="", encoding="utf-8") as fh:
        writer = csv.DictWriter(fh, fieldnames=CSV_FIELDS, lineterminator="\n")
        writer.writeheader()
        for point in points:
            row = {"date": point.day.isoformat()}
            for key in CSV_FIELDS[1:]:
                val = point.values.get(key)
                row[key] = "" if val is None else str(val)
            writer.writerow(row)
    return points


def last_value(points: list[Point], key: str) -> Optional[int]:
    for point in reversed(points):
        if point.values.get(key) is not None:
            return point.values[key]
    return None


def x_positions(days: list[date], x0: float, x1: float) -> list[float]:
    if not days:
        return []
    if len(days) == 1:
        return [(x0 + x1) / 2]
    first, last = days[0].toordinal(), days[-1].toordinal()
    span = max(last - first, 1)
    return [x0 + (day.toordinal() - first) * (x1 - x0) / span for day in days]


def date_labels(days: list[date], max_labels: int = 6) -> list[tuple[date, str]]:
    if not days:
        return []
    if len(days) == 1:
        return [(days[0], days[0].strftime("%d %b %Y"))]
    if len(days) <= max_labels:
        chosen = days
    else:
        step = (len(days) - 1) / (max_labels - 1)
        idxs = sorted({round(i * step) for i in range(max_labels)})
        idxs[0], idxs[-1] = 0, len(days) - 1
        chosen = [days[i] for i in idxs]
    labels: list[tuple[date, str]] = []
    prev_year = None
    for i, day in enumerate(chosen):
        if i == 0 or i == len(chosen) - 1 or prev_year != day.year:
            text = day.strftime("%d %b %Y")
            prev_year = day.year
        else:
            text = day.strftime("%d %b")
        labels.append((day, text))
    return labels


def theme_style(theme: str) -> str:
    light = {
        "bg": "#ffffff",
        "card": "#f6f8fa",
        "border": "#d0d7de",
        "fg": "#1f2328",
        "muted": "#656d76",
        "grid": "#d8dee4",
        "plot": "#ffffff",
    }
    dark = {
        "bg": "#0d1117",
        "card": "#161b22",
        "border": "#30363d",
        "fg": "#e6edf3",
        "muted": "#8b949e",
        "grid": "#30363d",
        "plot": "#0d1117",
    }
    series_light = "\n".join(
        f"    .s-{key} {{ stroke: {light_c}; fill: {light_c}; }}"
        for key, _, _, light_c, _ in SERIES
    )
    series_dark = "\n".join(
        f"    .s-{key} {{ stroke: {dark_c}; fill: {dark_c}; }}"
        for key, _, _, _, dark_c in SERIES
    )

    def rules(palette: dict[str, str], series: str, indent: str = "    ") -> str:
        lines = [
            f"{indent}.bg {{ fill: {palette['bg']}; }}",
            f"{indent}.card {{ fill: {palette['card']}; }}",
            f"{indent}.plot {{ fill: {palette['plot']}; }}",
            f"{indent}.border {{ stroke: {palette['border']}; fill: none; }}",
            f"{indent}.border-fill {{ stroke: {palette['border']}; fill: {palette['card']}; }}",
            f"{indent}.fg {{ fill: {palette['fg']}; }}",
            f"{indent}.muted {{ fill: {palette['muted']}; }}",
            f"{indent}.grid {{ stroke: {palette['grid']}; fill: none; }}",
            series,
        ]
        return "\n".join(lines)

    if theme == "light":
        body = rules(light, series_light)
        return f"  <style>\n{body}\n  </style>"
    if theme == "dark":
        body = rules(dark, series_dark)
        return f"  <style>\n{body}\n  </style>"

    # auto: default light, override in dark mode (works in modern browsers for SVG-as-img)
    return (
        "  <style>\n"
        f"{rules(light, series_light)}\n"
        "    @media (prefers-color-scheme: dark) {\n"
        f"{rules(dark, series_dark, indent='      ')}\n"
        "    }\n"
        "  </style>"
    )


def polyline_and_area(
    xs: list[float],
    ys: list[Optional[float]],
    y_base: float,
    cls: str,
) -> str:
    parts: list[str] = []
    i = 0
    n = len(xs)
    while i < n:
        if ys[i] is None:
            i += 1
            continue
        j = i
        chunk_x: list[float] = []
        chunk_y: list[float] = []
        while j < n and ys[j] is not None:
            chunk_x.append(xs[j])
            chunk_y.append(ys[j])  # type: ignore[arg-type]
            j += 1
        pts = " ".join(f"{x:.2f},{y:.2f}" for x, y in zip(chunk_x, chunk_y))
        if len(chunk_x) == 1:
            parts.append(
                f'<circle class="{cls}" cx="{chunk_x[0]:.2f}" cy="{chunk_y[0]:.2f}" r="4"/>'
            )
        else:
            area = (
                f"M {chunk_x[0]:.2f},{y_base:.2f} "
                + " ".join(f"L {x:.2f},{y:.2f}" for x, y in zip(chunk_x, chunk_y))
                + f" L {chunk_x[-1]:.2f},{y_base:.2f} Z"
            )
            parts.append(
                f'<path class="{cls}" d="{area}" fill-opacity="0.16" stroke="none"/>'
            )
            parts.append(
                f'<polyline class="{cls}" points="{pts}" fill="none" '
                f'stroke-width="2.25" stroke-linecap="round" stroke-linejoin="round"/>'
            )
            for x, y in zip(chunk_x, chunk_y):
                parts.append(f'<circle class="{cls}" cx="{x:.2f}" cy="{y:.2f}" r="3"/>')
            # emphasize the latest point
            parts.append(
                f'<circle class="{cls}" cx="{chunk_x[-1]:.2f}" cy="{chunk_y[-1]:.2f}" r="4.5"/>'
            )
        i = j
    return "\n".join(parts)


def render_svg(points: list[Point], generated_at: str, theme: str = "auto") -> str:
    kpis = 5
    height = PAD + TITLE_H + KPI_H + 16 + (PANEL_H * kpis) + AXIS_H + FOOTER_H + PAD
    plot_x0 = 56
    plot_x1 = WIDTH - PAD
    days = [p.day for p in points]
    xs_map = {d: x for d, x in zip(days, x_positions(days, plot_x0, plot_x1))}

    parts: list[str] = [
        '<?xml version="1.0" encoding="UTF-8"?>',
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{WIDTH}" height="{height}" '
        f'viewBox="0 0 {WIDTH} {height}" role="img" '
        f'aria-label="Repository usage statistics: stars, clones, unique cloners, views, and install.sh downloads over time.">',
        theme_style(theme),
        '  <rect class="bg" x="0" y="0" width="100%" height="100%" rx="12"/>',
        f'  <rect class="border" x="0.5" y="0.5" width="{WIDTH - 1}" height="{height - 1}" rx="12" stroke-width="1"/>',
        '  <text class="fg" x="24" y="40" font-size="20" font-weight="600" '
        'font-family="-apple-system,BlinkMacSystemFont,\'Segoe UI\',Helvetica,Arial,sans-serif">Usage statistics</text>',
        f'  <text class="muted" x="24" y="60" font-size="12" '
        f'font-family="-apple-system,BlinkMacSystemFont,\'Segoe UI\',Helvetica,Arial,sans-serif">'
        f'{escape("himanshuramavat/ai-project-onboarding")}  ·  updated {escape(generated_at)}</text>',
    ]

    # KPI cards
    gap = 10
    card_w = (WIDTH - PAD * 2 - gap * (kpis - 1)) / kpis
    card_y = PAD + TITLE_H
    for i, (key, _label, short, _lc, _dc) in enumerate(SERIES):
        x = PAD + i * (card_w + gap)
        val = last_value(points, key)
        clip_id = f"kpi-{key}"
        parts.append(
            f'  <clipPath id="{clip_id}"><rect x="{x:.2f}" y="{card_y}" width="{card_w:.2f}" height="{KPI_H}" rx="8"/></clipPath>'
        )
        parts.append(
            f'  <g clip-path="url(#{clip_id})">'
            f'<rect class="border-fill" x="{x:.2f}" y="{card_y}" width="{card_w:.2f}" '
            f'height="{KPI_H}" rx="8" stroke-width="1"/>'
            f'<rect class="s-{key}" x="{x:.2f}" y="{card_y}" width="{card_w:.2f}" height="4"/>'
            f"</g>"
        )
        parts.append(
            f'  <rect class="border" x="{x:.2f}" y="{card_y}" width="{card_w:.2f}" '
            f'height="{KPI_H}" rx="8" stroke-width="1"/>'
        )
        parts.append(
            f'  <text class="fg" x="{x + 12:.2f}" y="{card_y + 32}" font-size="20" font-weight="600" '
            f'font-family="-apple-system,BlinkMacSystemFont,\'Segoe UI\',Helvetica,Arial,sans-serif">'
            f'{escape(format_number(val))}</text>'
        )
        parts.append(
            f'  <text class="muted" x="{x + 12:.2f}" y="{card_y + 50}" font-size="11" '
            f'font-family="-apple-system,BlinkMacSystemFont,\'Segoe UI\',Helvetica,Arial,sans-serif">'
            f'{escape(short)}</text>'
        )

    panels_y = card_y + KPI_H + 16
    font = "-apple-system,BlinkMacSystemFont,'Segoe UI',Helvetica,Arial,sans-serif"

    for i, (key, label, _short, _lc, _dc) in enumerate(SERIES):
        y0 = panels_y + i * PANEL_H
        label_y = y0 + 14
        plot_top = y0 + 28
        plot_bot = y0 + PANEL_H - 8
        series_vals = [p.values.get(key) for p in points]
        present = [v for v in series_vals if v is not None]
        parts.append(
            f'  <text class="fg" x="24" y="{label_y}" font-size="12" font-weight="600" font-family="{font}">{escape(label)}</text>'
        )
        parts.append(
            f'  <text class="fg" x="{WIDTH - PAD}" y="{label_y}" font-size="13" font-weight="600" '
            f'text-anchor="end" font-family="{font}">{escape(format_number(present[-1] if present else None))}</text>'
        )
        parts.append(
            f'  <rect class="plot" x="{plot_x0}" y="{plot_top}" width="{plot_x1 - plot_x0}" height="{plot_bot - plot_top}" rx="2"/>'
        )

        if not present:
            mid_y = (plot_top + plot_bot) / 2
            parts.append(
                f'  <text class="muted" x="{(plot_x0 + plot_x1) / 2:.2f}" y="{mid_y + 4:.2f}" '
                f'font-size="11" text-anchor="middle" font-family="{font}">No traffic data yet</text>'
            )
            continue

        ymax = nice_max(max(present))
        # map value to y
        def y_of(v: int) -> float:
            return plot_bot - (v / ymax) * (plot_bot - plot_top)

        for tick in ticks(ymax):
            y = y_of(tick)
            parts.append(
                f'  <line class="grid" x1="{plot_x0}" y1="{y:.2f}" x2="{plot_x1}" y2="{y:.2f}" stroke-width="1"/>'
            )
            parts.append(
                f'  <text class="muted" x="{plot_x0 - 6}" y="{y + 3.5:.2f}" font-size="9" '
                f'text-anchor="end" font-family="{font}">{escape(format_number(tick))}</text>'
            )

        ys: list[Optional[float]] = [None if v is None else y_of(v) for v in series_vals]
        xs = [xs_map[p.day] for p in points]
        parts.append("  " + polyline_and_area(xs, ys, plot_bot, f"s-{key}").replace("\n", "\n  "))

    # shared x-axis
    axis_y = panels_y + PANEL_H * kpis + 4
    parts.append(
        f'  <line class="grid" x1="{plot_x0}" y1="{axis_y}" x2="{plot_x1}" y2="{axis_y}" stroke-width="1"/>'
    )
    if days:
        # Build x lookup from ordinal for labels
        first, last = days[0], days[-1]
        def x_of(day: date) -> float:
            if len(days) == 1:
                return (plot_x0 + plot_x1) / 2
            span = max((last - first).days, 1)
            return plot_x0 + (day - first).days * (plot_x1 - plot_x0) / span

        for day, text in date_labels(days):
            x = x_of(day)
            parts.append(
                f'  <line class="grid" x1="{x:.2f}" y1="{axis_y}" x2="{x:.2f}" y2="{axis_y + 4}" stroke-width="1"/>'
            )
            if x <= plot_x0 + 8:
                anchor = "start"
            elif x >= plot_x1 - 8:
                anchor = "end"
            else:
                anchor = "middle"
            parts.append(
                f'  <text class="muted" x="{x:.2f}" y="{axis_y + 16}" font-size="10" '
                f'text-anchor="{anchor}" font-family="{font}">{escape(text)}</text>'
            )

    footer_lines = [
        "Clones and views are 14-day totals from GitHub traffic. "
        "install.sh counts are cumulative release-asset downloads. Updated weekly."
    ]
    if len(points) <= 1:
        footer_lines.insert(
            0,
            "History starts with this snapshot — the lines will fill in as weekly updates are committed.",
        )
    footer_y = height - (16 + 14 * (len(footer_lines) - 1))
    for i, line in enumerate(footer_lines):
        parts.append(
            f'  <text class="muted" x="24" y="{footer_y + i * 14}" font-size="11" font-family="{font}">{escape(line)}</text>'
        )
    parts.append("</svg>")
    return "\n".join(parts) + "\n"


def values_from_args(args: argparse.Namespace) -> dict[str, Optional[int]]:
    mapping = {
        "stars": args.stars,
        "forks": args.forks,
        "watchers": args.watchers,
        "open_issues": args.open_issues,
        "install_downloads": args.install_downloads,
        "clones_14d": args.clones,
        "unique_cloners_14d": args.unique_cloners,
        "views_14d": args.views,
        "unique_visitors_14d": args.unique_visitors,
    }
    return {k: parse_int("" if v is None else str(v)) for k, v in mapping.items()}


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--history", default="docs/stats/history.csv")
    parser.add_argument("--svg", default="docs/stats/usage.svg")
    parser.add_argument("--theme", choices=("auto", "light", "dark"), default="auto")
    parser.add_argument("--date", help="UTC date for a new/updated history row (YYYY-MM-DD)")
    parser.add_argument("--generated-at", default="", help="Footer timestamp shown on the chart")
    parser.add_argument("--stars", default="")
    parser.add_argument("--forks", default="")
    parser.add_argument("--watchers", default="")
    parser.add_argument("--open-issues", default="", dest="open_issues")
    parser.add_argument("--install-downloads", default="", dest="install_downloads")
    parser.add_argument("--clones", default="")
    parser.add_argument("--unique-cloners", default="", dest="unique_cloners")
    parser.add_argument("--views", default="")
    parser.add_argument("--unique-visitors", default="", dest="unique_visitors")
    args = parser.parse_args(argv)

    if args.date:
        points = upsert_history(args.history, parse_day(args.date), values_from_args(args))
    else:
        points = load_history(args.history)

    generated_at = args.generated_at.strip() or (
        args.date if args.date else (points[-1].day.isoformat() if points else date.today().isoformat())
    )
    svg = render_svg(points, generated_at, theme=args.theme)
    os.makedirs(os.path.dirname(args.svg) or ".", exist_ok=True)
    with open(args.svg, "w", encoding="utf-8") as fh:
        fh.write(svg)
    print(f"Wrote {args.svg} ({len(points)} history row(s))", file=sys.stderr)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

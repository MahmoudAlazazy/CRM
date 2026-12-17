#!/usr/bin/env python3
"""Exports the Sakna design tokens for the web console.

Reads the Flutter sources of truth (palette, spacing, typography) and writes:

  web/design-tokens/tokens.css   CSS variables per theme + type scale
  web/design-tokens/tokens.json  the same values as JSON

Run from the repo root:  python3 tool/export_design_tokens.py
"""

from __future__ import annotations

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PALETTE = ROOT / "lib/core/theme/app_palette.dart"
SPACING = ROOT / "lib/core/theme/app_spacing.dart"
TYPOGRAPHY = ROOT / "lib/core/theme/app_typography.dart"
OUT_DIR = ROOT / "web/design-tokens"

# Palette fields that map to a CSS variable, in output order.
COLOR_FIELDS = [
    "primary",
    "secondary",
    "accent",
    "mint",
    "gold",
    "surface",
    "background",
    "border",
    "divider",
    "infoRow",
    "textPrimary",
    "textSecondary",
    "textMuted",
    "textOnPrimary",
    "textOnPrimaryMuted",
    "neutralTint",
    "mintTint",
    "mintChip",
    "sandTint",
    "sandChip",
    "blueTint",
    "purpleTint",
    "navPill",
    "progressTrack",
    "sandText",
    "blueText",
    "purpleText",
    "headerChip",
    "headerDivider",
    "headerSegment",
    "headerButton",
    "illustrationLine",
    "danger",
    "dangerTint",
]

CSS_NAME = {
    "textPrimary": "text-primary",
    "textSecondary": "text-secondary",
    "textMuted": "text-muted",
    "textOnPrimary": "text-on-primary",
    "textOnPrimaryMuted": "text-on-primary-muted",
    "neutralTint": "neutral-tint",
    "mintTint": "mint-tint",
    "mintChip": "mint-chip",
    "sandTint": "sand-tint",
    "sandChip": "sand-chip",
    "blueTint": "blue-tint",
    "purpleTint": "purple-tint",
    "navPill": "nav-pill",
    "progressTrack": "progress-track",
    "sandText": "sand-text",
    "blueText": "blue-text",
    "purpleText": "purple-text",
    "headerChip": "header-chip",
    "headerDivider": "header-divider",
    "headerSegment": "header-segment",
    "headerButton": "header-button",
    "illustrationLine": "illustration-line",
    "infoRow": "info-row",
    "dangerTint": "danger-tint",
}


def css_var(field: str) -> str:
    return CSS_NAME.get(field, field)


def parse_color(token: str) -> str:
    token = token.strip()
    match = re.fullmatch(r"Color\(0x([0-9A-Fa-f]{6,8})\)", token)
    if not match:
        raise SystemExit(f"unexpected colour token: {token}")
    value = match.group(1).upper()
    if len(value) == 8:
        alpha = int(value[:2], 16) / 255
        rgb = value[2:]
        if alpha >= 1:
            return f"#{rgb.lower()}"
        return f"rgba({int(rgb[0:2], 16)}, {int(rgb[2:4], 16)}, {int(rgb[4:6], 16)}, {alpha:.2f})"
    return f"#{value.lower()}"


def parse_palettes(text: str) -> dict[str, dict[str, str]]:
    palettes: dict[str, dict[str, str]] = {}
    for match in re.finditer(
        r"static const AppPalette (\w+) = AppPalette\((.*?)\n  \);", text, re.S
    ):
        name = match.group(1)
        body = match.group(2)
        values: dict[str, str] = {}
        for field in COLOR_FIELDS:
            found = re.search(rf"\b{field}: Color\((0x[0-9A-Fa-f]{{6,8}})\)", body)
            if found:
                values[field] = parse_color(f"Color({found.group(1)})")
        label = re.search(r"label: '([^']+)'", body)
        if label:
            values["_label"] = label.group(1)
        palettes[name] = values
    if not palettes:
        raise SystemExit("no palettes found")
    return palettes


def parse_spacing(text: str) -> tuple[dict[str, str], dict[str, str]]:
    """Splits the file into the AppSpacing block and the AppRadius block."""
    radius_start = text.find("class AppRadius")
    spacing_part = text[:radius_start] if radius_start != -1 else text
    radius_part = text[radius_start:] if radius_start != -1 else ""
    spacing: dict[str, str] = {}
    radius: dict[str, str] = {}
    for match in re.finditer(r"static const double (\w+) = ([\d.]+);", spacing_part):
        spacing[match.group(1)] = match.group(2)
    for match in re.finditer(r"static const double (\w+) = ([\d.]+);", radius_part):
        radius[match.group(1)] = match.group(2)
    return spacing, radius


def parse_typography(text: str) -> dict[str, dict[str, str]]:
    out: dict[str, dict[str, str]] = {}
    for match in re.finditer(
        r"static TextStyle get (\w+) => TextStyle\((.*?)\n  \);", text, re.S
    ):
        name = match.group(1)
        body = match.group(2)
        entry: dict[str, str] = {}
        size = re.search(r"fontSize: ([\d.]+)", body)
        height = re.search(r"height: ([\d.]+)", body)
        weight = re.search(r"fontWeight: FontWeight\.(\w+)", body)
        spacing = re.search(r"letterSpacing: (-?[\d.]+)", body)
        if size:
            entry["fontSize"] = size.group(1)
        if height:
            entry["lineHeight"] = height.group(1)
        if weight:
            entry["fontWeight"] = {
                "w400": "400",
                "w500": "500",
                "w600": "600",
                "w700": "700",
                "w800": "800",
                "bold": "700",
                "normal": "400",
            }.get(weight.group(1), "400")
        if spacing:
            entry["letterSpacing"] = spacing.group(1)
        out[name] = entry
    return out


def build_css(
    palettes: dict[str, dict[str, str]],
    spacing: dict[str, str],
    radius: dict[str, str],
    typography: dict[str, dict[str, str]],
) -> str:
    lines: list[str] = [
        "/* Sakna design tokens. Generated by tool/export_design_tokens.py.",
        " * Do not edit by hand: change the Flutter theme and re-run the script. */",
        "",
        ":root {",
        "  --font-family: 'Cairo', system-ui, -apple-system, 'Segoe UI', sans-serif;",
    ]
    for name, value in spacing.items():
        lines.append(f"  --space-{re.sub(r'(?<!^)(?=[A-Z])', '-', name).lower()}: {value}px;")
    for name, value in radius.items():
        lines.append(f"  --radius-{re.sub(r'(?<!^)(?=[A-Z])', '-', name).lower()}: {value}px;")
    for name, entry in typography.items():
        css = re.sub(r"(?<!^)(?=[A-Z])", "-", name).lower()
        if "fontSize" in entry:
            lines.append(f"  --text-{css}-size: {entry['fontSize']}px;")
        if "lineHeight" in entry:
            lines.append(f"  --text-{css}-height: {entry['lineHeight']};")
        if "fontWeight" in entry:
            lines.append(f"  --text-{css}-weight: {entry['fontWeight']};")
        if "letterSpacing" in entry:
            lines.append(f"  --text-{css}-tracking: {entry['letterSpacing']}px;")
    lines.append("}")

    for palette_name, values in palettes.items():
        selector = ":root" if palette_name == "burgundy" else f'[data-theme="{palette_name}"]'
        lines.append("")
        lines.append(f"/* {values.get('_label', palette_name)} */")
        lines.append(f"{selector} {{")
        for field in COLOR_FIELDS:
            if field in values:
                lines.append(f"  --color-{css_var(field)}: {values[field]};")
        lines.append("}")
    lines.append("")
    return "\n".join(lines)


def main() -> None:
    palettes = parse_palettes(PALETTE.read_text(encoding="utf-8"))
    spacing, radius = parse_spacing(SPACING.read_text(encoding="utf-8"))
    typography = parse_typography(TYPOGRAPHY.read_text(encoding="utf-8"))

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    (OUT_DIR / "tokens.css").write_text(
        build_css(palettes, spacing, radius, typography), encoding="utf-8"
    )
    (OUT_DIR / "tokens.json").write_text(
        json.dumps(
            {
                "colors": {
                    name: {k: v for k, v in values.items() if not k.startswith("_")}
                    for name, values in palettes.items()
                },
                "labels": {
                    name: values.get("_label", name) for name, values in palettes.items()
                },
                "spacing": spacing,
                "radius": radius,
                "typography": typography,
            },
            ensure_ascii=False,
            indent=2,
        )
        + "\n",
        encoding="utf-8",
    )
    print(f"wrote {OUT_DIR / 'tokens.css'} and tokens.json")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""
DEV/theme-props-gen.py - generate CFG/THEME-PROPS.BM from the theme loader.

The theme key list has ONE source of truth: the SELECT CASE in THEME_apply_kv%
(CFG/CONFIG-THEME.BM), which parses a key into the live THEME. This script reads
it and writes the other half Theme Edit mode needs:

  THEMEP_register_all   every key -> UIP_prop_add (type, section, description)
  THEMEP_get$ (key)     the live value as theme-file text (the inverse of the loader)

Types come from the loader's expression (VAL / THEME_parse_rgba / val$ / the BOOL
test) and the target's suffix; file-valued text keys (IMAGE / FONT / SOUND) from
the sample value in ASSETS/THEMES/DEFAULT/THEME.CFG. Sections and descriptions
come from DEFAULT/THEME.CFG and the field comments in CFG/CONFIG-THEME.BI.

  python3 DEV/theme-props-gen.py           write CFG/THEME-PROPS.BM
  python3 DEV/theme-props-gen.py --check   exit 1 when the file is out of date

Re-run after adding a theme key to THEME_apply_kv%.
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LOADER = os.path.join(ROOT, "CFG", "CONFIG-THEME.BM")
TYPES_BI = os.path.join(ROOT, "CFG", "CONFIG-THEME.BI")
DEFAULT_CFG = os.path.join(ROOT, "ASSETS", "THEMES", "DEFAULT", "THEME.CFG")
OUT = os.path.join(ROOT, "CFG", "THEME-PROPS.BM")

CASE_RE = re.compile(r'^\s*CASE\s+"([A-Z0-9_]+)"\s*:\s*(.+?)\s*=\s*(.+?)\s*$')
IMG_EXT = (".png", ".bmp", ".gif", ".jpg", ".jpeg", ".tga", ".ico", ".qoi")
FONT_EXT = (".ttf", ".otf", ".fon", ".fnt")
SND_EXT = (".wav", ".ogg", ".mp3", ".flac", ".mod", ".xm", ".s3m", ".it", ".mid", ".sf2")


def bas_str(s):
    """A plain-ASCII QB64 string literal (the inspector's font has no UTF-8)."""
    s = s.replace("\u2014", "-").replace("\u2013", "-").replace("\u2192", "->").replace("\u00d7", "x")
    s = "".join(c if 32 <= ord(c) < 127 else "?" for c in s)
    return '"' + s.replace('"', "'") + '"'


def read_cases():
    lines = open(LOADER, encoding="utf-8").read().split("\n")
    start = next(i for i, l in enumerate(lines) if l.startswith("FUNCTION THEME_apply_kv%"))
    end = next(i for i in range(start, len(lines)) if lines[i].startswith("END FUNCTION"))
    out = []
    for l in lines[start:end]:
        if 'CASE "' not in l:
            continue
        m = CASE_RE.match(l)
        if not m:
            sys.exit("theme-props-gen: cannot parse loader line: " + l.strip())
        key, target, expr = m.group(1), m.group(2).strip(), m.group(3).strip()
        if expr == "VAL(val$)":
            kind = "REAL" if target.endswith("!") or target.endswith("#") else "INT"
        elif expr.startswith("THEME_parse_rgba"):
            kind = "COLOR"
        elif expr == "val$":
            kind = "TEXT"
        elif "TRUE" in expr.upper():
            kind = "BOOL"
        else:
            sys.exit("theme-props-gen: unknown value expression for %s: %s" % (key, expr))
        out.append((key, target, kind))
    return out


def read_default_cfg():
    """key -> (section, sample value, comment)"""
    info = {}
    section = "MISC"
    last_comment = ""
    for raw in open(DEFAULT_CFG, encoding="utf-8", errors="replace"):
        l = raw.strip()
        if not l:
            last_comment = ""
            continue
        if l.startswith("#") or l.startswith(";"):
            c = l.lstrip("#;").strip()
            if c and not c.startswith("="):
                last_comment = c
            continue
        if l.startswith("["):
            section = l[1:l.index("]")].strip().upper() if "]" in l else section
            last_comment = ""
            continue
        if "=" in l:
            k, v = l.split("=", 1)
            info[k.strip().upper()] = (section, v.strip(), last_comment)
    return info


def read_field_comments():
    """FIELD_NAME (upper, no suffix) -> comment from the DRAW_THEME TYPE."""
    out = {}
    for l in open(TYPES_BI, encoding="utf-8", errors="replace"):
        m = re.match(r"^\s*([A-Za-z0-9_]+)\s+AS\s+[^']*'\s*(.*)$", l)
        if m:
            out[m.group(1).upper()] = m.group(2).strip()
    return out


def file_kind(key, sample):
    s = sample.lower()
    if s.endswith(IMG_EXT):
        return "IMAGE"
    if s.endswith(FONT_EXT) or (key.endswith("_FONT") or key.endswith("_FONT_FILE")):
        return "FONT"
    if s.endswith(SND_EXT) or (key.startswith("SOUND_") and key.endswith("_FILE")):
        return "SOUND"
    if key.endswith("_FILE") or key.endswith("_ICON"):
        return "IMAGE"
    return "TEXT"


# --- the COLORS page (CFG/THEME-COLORS): which main color a key follows, the part it is the surface of -------------
C_MAIN = {"BACK": 1, "BUTTON": 2, "FIELD": 3, "LINE": 4, "TEXT": 5, "QUIET": 6, "ACCENT": 7, "SELECTED": 8}
# over the artwork, or made to be told apart from it: never touched
C_SKIP = re.compile(r"^(CROSSHAIR|SMART_GUIDES|PICKER_LOUPE|GRID_|PIXEL_GRID|SYMMETRY|TRANSFORM|FILL_ADJ|ZOOM_BOX|TOOL_PREVIEW|BEZIER|CRT_|"
                    r"ANIM_FRAME|TEXT_LAYER|CHAR_GRID|STATUS_SWATCH|COLOR_CHIP|STRED_(STROKE|HANDLE|HOVER|SELECT|LABEL)|CODEV_OUTLINE|"
                    r"PREVIEW_(CENTER|VIEW)|SPLASH|ANIM_SHEET_CONTRAST)|(?<!BRUSH_)CHECKER|_CHECK_|CP_OVERLAY")
# a color that means something (close, delete, warning, syntax ..): only ALL COLORS AT ONCE moves it
C_MEANS = re.compile(r"CLOSE|DELETE|WARN|DANGER|PRIMARY|CANCEL|_ERROR|_OK_|INFO_FG|_DL_|LINK|DOWNLOADED|SIGIL|SYMBOL|TEXT_ACCENT|_DROP(_|$)|^STRED|"
                     r"^CODEV_(KEYWORD|FUNC|NUMBER|COMMENT|NEW|REDO)|GRAPH_TOP|METER_MARK|ANIM_SHEET_ITEM|ANIM_LANE_(KEY|COLOR|DOT|REC)|DRAG_(SWAP|INSERT|SOURCE|FILL|BORDER|DELETE|NEW)|INSPECT|"
                     r"_BRUSH$|_PATTERN$|_GRADIENT$|DIALOG_BUTTON_ACCENT|MINIMIZE|ROW_FG_BLEND|TOOLTIP_BOLD|FLASH|PALETTE_STRIP_(SELECTED|INACTIVE)")
C_PART = [(3, r"^(MENU_BAR|MENU_SUB|PALETTE_MENU|BAR_DROPDOWN|TEXT_BAR_DROPDOWN).*(SEL|SELECTED|HOVER|HIGHLIGHT)(_BG)?$"),
          (1, r"^MENU_BAR_BG$"), (2, r"^(MENU_SUB_BG|PALETTE_MENU_BG|BAR_DROPDOWN_BG|TEXT_BAR_DROPDOWN_BG|PALETTE_MENU_SEP_BG)$"),
          (4, r"^(TOOLBAR_BG|ICON_BAR_BG|EDIT_BAR_BG_COLOR|ADV_BAR_BG_COLOR|DRAWER_PANEL_BG|BINS_PANEL_BG|BINS_BG_COLOR|DOCK_BG|TEXT_BAR_BG_COLOR|BAR_BG)$"),
          (7, r"^LAYER_PANEL_ROW_(SEL|MULTI_SEL|HOVER|MASTER)_BG$"),
          (6, r"(TITLE_BG|TITLE_HOVER_BG|TITLE_DRAG_BG|TITLE_ACTIVE_BG|HEADER_BG)$"),
          (8, r"^WINDOW_BG_COLOR$"), (9, r"^(STATUS_BG_COLOR|PALETTE_STRIP_BG)$"), (10, r"^(TOOLTIP_BG_COLOR|LOSPEC_TOOLTIP_BG)$"),
          (5, r"^(PANEL_BG|LAYER_PANEL_BG|LAYER_PANEL_ROW_BG|LAYER_PANEL_BTN_BAR_BG|CP_BG|CP_BUTTON_BAR_BG|PREVIEW_BG|PANEL_TAB_SEL_BG|CHARMAP_BG|"
              r"CODEV_BG|DIALOG_BG|DIALOG_BAR_BG|DIALOG_TAB_BAR_BG|CMD_PALETTE_BG|FILE_DIALOG_(PLACES_|BAR_|PREVIEW_)?BG)$")]
C_PART_MAIN = {1: "BUTTON", 2: "BACK", 3: "SELECTED", 4: "BACK", 5: "BACK", 6: "BUTTON", 7: "SELECTED", 8: "FIELD", 9: "BACK", 10: "BACK"}
C_ROLE = [("FIELD", r"PANEL_SLIDER_BAR$|(^|_)BAR_SLIDER_FILL$"), ("QUIET", r"PANEL_SLIDER_TICK$"), ("TEXT", r"PANEL_SLIDER_DEFAULT_TICK$"), ("ACCENT", r"PANEL_SLIDER_THUMB$"),  # a slider: the fill stays near its track
          ("TEXT", r"(HOVER|SEL|SELECTED|ACTIVE|ON)_FG$"), ("FIELD", r"OPACITY_SLIDER_TEXT_BG"), ("SELECTED", r"SEL_UNFOCUSED"),
          ("LINE", r"BORDER|OUTLINE|DIVIDER|SEAM|_SEP|SEPARATOR|STROKE|_GRID|GUIDE|SHEET_GRID|FRAME|SPLIT|_GAP"),
          ("QUIET", r"(DIM|HINT|DISABLED|PLACEHOLDER|COUNT|_OFF|SECTION|REC_IDLE|EMPTY)(_FG|_TEXT)?(_COLOR)?$|TEXT_DIM|SCROLLBAR_(THUMB|FG)|SLIDER_DISABLED|LANE_ARROW$|AUTHOR"),
          ("ACCENT", r"SLIDER_FILL|SLIDER_FG|_ON_BG|CHECKED_BG|TOGGLE_SEL_BG|SEEK_FILL|METER_FILL|CHECKBOX_FILL|OPACITY_BAR_FG|BTN_ACTIVE|ACCENT|FOCUS|SET_MARK|CHECKBOX_FG|"
                     r"SHEET_HOLD|SOUND_WAVE|GRAPH_CURVE|WIDGET_LINE|SPACE_SEL|BTN_OVERLAY"),
          ("BUTTON", r"(BUTTON|BTN|BIN|TAB|TOGGLE)_HOVER_BG$|BTN_HOVER"),
          ("SELECTED", r"(SEL|SELECTED|SELECTION|MULTI|ACTIVE|CHANGED|CUR_ROW|HOVER|HIGHLIGHT)_BG$|SEL_INNER|LIST_HOVER|RESULT_HOVER|BATCH_HOVER"),
          ("BUTTON", r"BUTTON(_HOVER)?_BG|BUTTON_DISABLED_BG|TOGGLE(_HOVER)?_BG|BUTTON_BG|BUTTON_(SECONDARY|SEC_HOVER|HOVER)$|BTN_HOVER|BTN_BG|ITEM_BG|BIN_BG|WIDGET_BG|BIN_HOVER_BG|HOVER_BG|TAB_HOVER"),
          ("FIELD", r"BRUSH_CHECKER|FIELD_BG|SEARCH_BG|SLIDER_BG|TRACK|CHECKBOX_BG|LIST_BG|METER_BG|GRAPH_BG|HINT_BG|SEEK_BG|SCROLLBAR_BG|NAMES_BG|BAR_BG|PATH_BG|BIN_EMPTY_BG|SPACE_BG|PREVIEW_BG|PREVIEW_PANEL_BG"),
          ("TEXT", r"FG|TEXT|THUMB|CURSOR|CARET|MARK|GRIP|POINT|AVG|VALUE|HANDLE|NOTCH|ARROW|HOLD|MORE|CELL|LABEL|BRIGHT|CURVE|STATUS|ITEM|DRAG|NAME|CUR_ROW"),
          ("BACK", r"BG|DIM$|BACK")]


# one kind of control (CFG/THEME-COLORS slot 18 + its number): the first that fits
C_CTL = [(3, r"BUTTON_PRIMARY(_HOVER)?_(BG|BORDER)$|BTN_DL_(BG|HOVER|BORDER)$"), (4, r"BUTTON_PRIMARY_FG$"), (5, r"BUTTON_CANCEL(_HOVER)?_(BG|BORDER)$|BTN_CLOSE_(BG|HOVER|BORDER)$"), (6, r"BUTTON_CANCEL_FG$"),
         (7, r"BUTTON_DANGER(_HOVER)?_(BG|BORDER)$"), (8, r"BUTTON_DANGER_FG$"), (9, r"BUTTON_WARN(_HOVER)?_(BG|BORDER)$"), (10, r"BUTTON_WARN_FG$"),
         (11, r"BUTTON_ACCENT(_HOVER)?_(BG|BORDER)$"), (12, r"BUTTON_ACCENT_FG$"),
         (2, r"BUTTON_ON_BG$|TOGGLE_SEL_BG$|BTN_ACTIVE_COLOR$|BTN_OVERLAY$"),
         (1, r"(BUTTON|TOGGLE)(_HOVER|_SEC|_COLOR)?_(FG|TEXT)(_COLOR)?$"),
         (13, r"PANEL_SLIDER_(ACTIVE_)?THUMB$"), (23, r"PANEL_SLIDER_BG$|BAR_SLIDER_BG$"), (24, r"PANEL_SLIDER_BORDER$|BAR_SLIDER_BORDER$"), (26, r"PANEL_SLIDER_TICK$"), (27, r"PANEL_SLIDER_DEFAULT_TICK$"),
         (25, r"PANEL_SLIDER_BAR$|DIALOG_SLIDER_FILL$|BAR_SLIDER_FILL$|SLIDER_FG$|SEEK_FILL$|METER_FILL(_ACTIVE)?$|OPACITY_BAR_FG$"), (14, r"CHECKBOX_(CHECKED_BG|FILL|FG)$|PANEL_CHECKBOX_MARK$"),
         (15, r"SCROLLBAR_(THUMB|FG)(_HOVER)?$"), (16, r"TAB_SEL_BG$"), (17, r"SECTION_FG$"), (18, r"(TITLE|HEADER)_FG$"),
         (19, r"(VALUE|FIELD|SEARCH)_FG$"), (20, r"(LIST|RESULT|DIALOG)_SEL_BG$"), (21, r"CLOSE_FG$"), (22, r"WARNING_FG$|STATUS_ERROR_FG$")]


def classify(keys):
    """key -> (kind 0 = never / 1 = follows / 2 = only all-at-once, main 1-8, part 0-10, index of the key it is read on, control 0-27)"""
    n = {k: i + 1 for i, k in enumerate(keys)}
    out = []
    for k in keys:
        if C_SKIP.search(k):
            out.append((0, 0, 0, 0, 0)); continue
        part = next((p for p, r in C_PART if re.search(r, k)), 0)
        main = C_MAIN[C_PART_MAIN[part]] if part else 0
        if not main:
            m = next((m for m, r in C_ROLE if re.search(r, k)), None)
            if not m and C_MEANS.search(k):
                m = "ACCENT"
            if not m:
                sys.exit("theme-props-gen: no main color for %s (C_ROLE)" % k)
            main = C_MAIN[m]
        on = 0
        if main in (5, 6) or re.search(r"FG(_COLOR)?$|_TEXT$", k):  # text: the surface it stands on
            stem = re.sub(r"_(FG_COLOR|FG|TEXT_DIM|TEXT_BRIGHT|TEXT|COLOR)$", "", k)
            while stem and not on:
                for t in (stem + "_BG", stem + "_BG_COLOR", stem):
                    if t in n and t != k and "BG" in t or t in ("CP_BUTTON_BG",) and t in n and t != k:
                        on = n[t]; break
                stem = stem.rpartition("_")[0]
            on = on or n["PANEL_BG"]
        out.append((2 if C_MEANS.search(k) else 1, main, part, on, next((c for c, r in C_CTL if re.search(r, k)), 0)))
    return out


def getter_expr(target, kind):
    if kind == "COLOR":
        return "UIP_rgba_str$(%s)" % target
    if kind == "BOOL":
        return '_IIF(%s, "TRUE", "FALSE")' % target
    if kind in ("INT", "REAL"):
        return "UIP_num_str$(%s)" % target
    return "RTRIM$(%s)" % target


def generate():
    cases = read_cases()
    dflt = read_default_cfg()
    fields = read_field_comments()
    seen = set()
    reg, get, cols = [], [], []
    for key, target, kind in cases:
        if key in seen:  # the loader's first CASE wins (BASIC semantics)
            continue
        seen.add(key)
        section, sample, cfg_comment = dflt.get(key, ("", "", ""))
        if not section:
            section = key.split("_")[0] if "_" in key else "MISC"
        ptype = file_kind(key, sample) if kind == "TEXT" else kind
        field = re.sub(r"[%&~!#$]+$", "", target.split(".")[-1]).upper() if target.startswith("THEME.") else ""
        desc = fields.get(field, "") or cfg_comment
        reg.append("    UIP_prop_add %s, UIP_T_%s, %s, %s" % (bas_str(key), ptype, bas_str(section), bas_str(desc[:120])))
        if kind == "COLOR":
            cols.append((key, target))
        get.append("        CASE %s: THEMEP_get$ = %s" % (bas_str(key), getter_expr(target, kind)))
    head = [
        "''",
        "' DRAW - CFG/THEME-PROPS.BM",
        "' =============================================================================",
        "' GENERATED by DEV/theme-props-gen.py from THEME_apply_kv% (CFG/CONFIG-THEME.BM),",
        "' CFG/CONFIG-THEME.BI and ASSETS/THEMES/DEFAULT/THEME.CFG. DO NOT EDIT - re-run:",
        "'     python3 DEV/theme-props-gen.py",
        "'",
        "' The DRAW side of the UIKIT property registry (GUI/UIKIT/UIP): every theme key",
        "' with its type / section / description, and its live value as theme-file text.",
        "' %d keys." % len(reg),
        "'",
        "$INCLUDEONCE",
        "",
        "''",
        "' Register every theme key with the UIKIT property registry.",
        "'",
        "SUB THEMEP_register_all ()",
    ]
    body = head + reg + [
        "END SUB",
        "",
        "''",
        "' The live value of a theme key, in theme-file form (\"\" = unknown key).",
        "' @param pk STRING Theme key (upper case)",
        "' @return STRING value",
        "'",
        "FUNCTION THEMEP_get$ (pk AS STRING)",
        "    SELECT CASE pk",
    ] + get + [
        "        CASE ELSE: THEMEP_get$ = \"\"",
        "    END SELECT",
        "END FUNCTION",
        "",
        "''",
        "' The color keys, for the STYLE MAP (CFG/THEME-COLORS): a line each, in THEMEP_color_get's order: KEY kind main part on control",
        "' (kind 0 = never touched, 1 = follows main color 1-8, 2 = only ALL COLORS AT ONCE; part 1-10 it is the surface of; on = the",
        "' color key a text is read on; control 1-27, CFG/THEME-COLORS). The rules: C_SKIP .. C_CTL in DEV/theme-props-gen.py.",
        "'",
        "FUNCTION THEMEP_color_table$ ()",
        "    DIM t AS STRING",
    ]
    table = ["%s %d %d %d %d %d" % ((k,) + c) for (k, _), c in zip(cols, classify([k for k, _ in cols]))]
    for i in range(0, len(table), 4):
        body.append('    t = t + "%s;"' % ";".join(table[i:i + 4]))
    body += ["    THEMEP_color_table$ = t", "END FUNCTION", "", "FUNCTION THEMEP_color_get~& (n AS INTEGER)", "    SELECT CASE n"]
    body += ["        CASE %d: THEMEP_color_get~& = %s" % (i + 1, t) for i, (_, t) in enumerate(cols)]
    body += ["    END SELECT", "END FUNCTION", "", "SUB THEMEP_color_put (n AS INTEGER, c AS _UNSIGNED LONG)", "    SELECT CASE n"]
    body += ["        CASE %d: %s = c" % (i + 1, t) for i, (_, t) in enumerate(cols)]
    body += ["    END SELECT", "END SUB", "", "' Where key n's color is (gj_look_swap writes a part's colors there).", "FUNCTION THEMEP_color_at%& (n AS INTEGER)", "    SELECT CASE n"]
    body += ["        CASE %d: THEMEP_color_at%%& = _OFFSET(%s)" % (i + 1, t) for i, (_, t) in enumerate(cols)]
    body += ["    END SELECT", "END FUNCTION", ""]
    return "\n".join(body), len(reg)


def main():
    text, n = generate()
    if "--check" in sys.argv:
        cur = open(OUT, encoding="utf-8").read() if os.path.exists(OUT) else ""
        if cur != text:
            print("theme-props-gen: CFG/THEME-PROPS.BM is out of date - run python3 DEV/theme-props-gen.py")
            sys.exit(1)
        print("theme-props-gen: up to date (%d keys)" % n)
        return
    open(OUT, "w", encoding="utf-8").write(text)
    print("theme-props-gen: wrote CFG/THEME-PROPS.BM (%d keys)" % n)


if __name__ == "__main__":
    main()

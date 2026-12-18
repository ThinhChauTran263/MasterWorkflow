#!/usr/bin/env python3
"""Inventory and size reports for the agent-principles kit.

Subcommands:
  inventory --rev REV [--lang EN|VN]  one markdown table row per old item read from REV with `git show`
  sizes --rev REV                     chars, UTF-8 bytes and estimated tokens of the typical load
                                      (AGENTS + 01 + 02-backend), at REV and in the working tree
  check-adapters                      Kiro steering, Cursor rules, CLAUDE.md, GEMINI.md, Copilot and Aider
                                      adapters point at the root install; Kiro/Cursor patterns equal the
                                      AGENTS.md routing patterns
  check-mapping --rev REV FILE        the markdown table in FILE (Old ID | Type | Old text | New location |
                                      Status) lists every EN inventory ID at REV once, with a New location,
                                      a valid Status and only rule IDs that exist in agent-principles/EN

Exit codes: 0 ok, 1 problem (missing file, git error), 2 usage error.
"""
import argparse
import re
import subprocess
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent

LABELS = {
    "EN": {
        "experts": "Experts & Techniques",
        "core": "Core laws",
        "workflow": "Mandatory workflow",
        "qg": "Quality gates",
        "ap": "Anti-patterns",
        "confirm": "Mandatory startup confirmation",
        "order": "Mandatory lock order",
        "scope": "Scope",
    },
    "VN": {
        "experts": "Chuyên gia & Kỹ thuật",
        "core": "Luật lõi",
        "workflow": "Quy trình bắt buộc",
        "qg": "Cổng chất lượng",
        "ap": "Anti-pattern",
        "confirm": "Xác nhận bắt buộc đầu phiên",
        "order": "Thứ tự khóa bắt buộc",
        "scope": "Phạm vi áp dụng",
    },
}

TYPE_ORDER = [
    "expert", "core", "workflow", "quality-gate", "anti-pattern", "relation", "hard-locks-copy",
    "scope", "confirmation", "loading-step", "routing-row", "hl-intro", "hard-lock", "lock-order",
    "prompt-section",
]


class ReportError(Exception):
    pass


def git(*args):
    proc = subprocess.run(["git", *args], cwd=REPO, capture_output=True)
    if proc.returncode != 0:
        raise ReportError(f"git {' '.join(args)} failed: {proc.stderr.decode('utf-8', 'replace').strip()}")
    return proc.stdout.decode("utf-8").replace("\r\n", "\n")


def lang_files(rev, lang):
    """Return (master, children sorted by number, prompt_template) paths of a language dir at rev."""
    base = f"agent-principles/{lang}/"
    names = [p for p in git("ls-tree", "--name-only", rev, "--", base).splitlines() if p]
    files = {p[len(base):]: p for p in names}
    master = next((files[n] for n in ("AGENTS.master.md", "AGENTS.en.md", "AGENTS.md") if n in files), None)
    prompt = next((files[n] for n in ("prompt-template.md", "prompt-template.en.md") if n in files), None)
    children = sorted(p for n, p in files.items() if re.fullmatch(r"\d{2}-[a-z0-9-]+(\.en)?\.md", n))
    if master is None or prompt is None or not children:
        raise ReportError(f"{base} at {rev} lacks a master file, prompt template or numbered files")
    return master, children, prompt


def split_top(text, sep):
    """Split on sep outside parentheses, brackets and backtick spans."""
    parts, buf, depth, in_code = [], [], 0, False
    for ch in text:
        if ch == "`":
            in_code = not in_code
        elif not in_code and ch in "([":
            depth += 1
        elif not in_code and ch in ")]" and depth > 0:
            depth -= 1
        if ch == sep and depth == 0 and not in_code:
            parts.append("".join(buf).strip())
            buf = []
        else:
            buf.append(ch)
    parts.append("".join(buf).strip())
    return [p.rstrip(".").strip() for p in parts if p.strip(" .")]


def cell(text, limit=160):
    text = " ".join(text.split()).replace("|", "\\|")
    return text if len(text) <= limit else text[: limit - 1] + "…"


def label_value(line, label):
    prefix = f"- **{label}:**"
    return line[len(prefix):].strip() if line.startswith(prefix) else None


def parse_child(path, content, lab):
    nn = Path(path).name[:2]
    rows = []
    in_core = False
    for line in content.splitlines():
        if line.startswith("## ") and ("Hard Locks" in line or "Cơ chế khóa cứng" in line):
            rows.append((f"{nn}.HL", "hard-locks-copy", line[3:]))
            break
        if line.startswith("> "):
            rows.append((f"{nn}.REL", "relation", line[2:]))
            continue
        value = label_value(line, lab["experts"])
        if value is not None:
            in_core = False
            rows += [(f"{nn}.E{k}", "expert", e) for k, e in enumerate(split_top(value, ","), 1)]
            continue
        if label_value(line, lab["core"]) is not None:
            in_core = True
            continue
        m = re.match(r"^\s+(\d+)\.\s+(.*)$", line)
        if in_core and m:
            rows.append((f"{nn}#{m.group(1)}", "core", m.group(2)))
            continue
        for key, rid, rtype, sep in (("workflow", "WF", "workflow", None), ("qg", "QG", "quality-gate", ";"),
                                     ("ap", "AP", "anti-pattern", ";")):
            value = label_value(line, lab[key])
            if value is None:
                continue
            in_core = False
            if sep is None:
                rows.append((f"{nn}.{rid}", rtype, value))
            else:
                rows += [(f"{nn}.{rid}.{k}", rtype, v) for k, v in enumerate(split_top(value, sep), 1)]
            break
    return rows


def parse_master(content, lab):
    rows = []
    lines = content.splitlines()
    in_locks = False
    load_k = 0
    for i, line in enumerate(lines):
        if line.startswith(f"> **{lab['scope']}:**"):
            rows.append(("AG.SCOPE", "scope", line[2:]))
        elif line.startswith(f"> **{lab['confirm']}"):
            nxt = lines[i + 1][2:] if i + 1 < len(lines) and lines[i + 1].startswith("> ") else ""
            rows.append(("AG.CONF", "confirmation", f"{line[2:]} {nxt}"))
        elif line.startswith("## ") and "Hard Locks" in line:
            in_locks = True
        elif in_locks and line.startswith("> ") and not any(r[0] == "AG.HL.INTRO" for r in rows):
            rows.append(("AG.HL.INTRO", "hl-intro", line[2:]))
        elif not in_locks and re.match(r"^\d+\.\s", line):
            load_k += 1
            rows.append((f"AG.LOAD.{load_k}", "loading-step", line))
        elif re.match(r"^\|\s*\d{2}\s*\|", line):
            nn = re.match(r"^\|\s*(\d{2})", line).group(1)
            rows.append((f"AG.R{nn}", "routing-row", line.strip("| ")))
        elif m := re.match(r"^### HL-(\d)\.\s*(.*)$", line):
            body = next((ln for ln in lines[i + 1:] if ln.strip()), "")
            rows.append((f"AG.HL-{m.group(1)}", "hard-lock", f"{m.group(2)}: {body}"))
        elif line.startswith(f"**{lab['order']}:**"):
            rows.append(("AG.ORDER", "lock-order", line))
    return rows


def parse_prompt(content):
    rows = []
    sections = re.split(r"(?m)^## ", content)
    for sec in sections[1:]:
        m = re.match(r"([1-6])\.\s*(.*)", sec)
        if not m:
            continue
        heading, _, body = sec.partition("\n")
        bullets = " ".join(ln.strip("-[] ").strip() for ln in body.splitlines() if ln.strip() and ln.strip() != "---")
        rows.append((f"PT.{m.group(1)}", "prompt-section", f"{heading.strip()} — {bullets}"))
    return rows


def inventory_rows(rev, lang):
    lab = LABELS[lang]
    master, children, prompt = lang_files(rev, lang)
    rows = []
    for path in children:
        rows += parse_child(path, git("show", f"{rev}:{path}"), lab)
    rows += parse_master(git("show", f"{rev}:{master}"), lab)
    rows += parse_prompt(git("show", f"{rev}:{prompt}"))
    return rows


def cmd_inventory(args):
    langs = [args.lang] if args.lang else ["EN", "VN"]
    print(f"# Old-item inventory at {args.rev}")
    for lang in langs:
        rows = inventory_rows(args.rev, lang)
        print(f"\n## {lang}\n")
        print("| Old ID | Type | Old text | New location | Status |")
        print("|---|---|---|---|---|")
        for rid, rtype, text in rows:
            print(f"| {rid} | {rtype} | {cell(text)} | | |")
        counts = {t: sum(1 for r in rows if r[1] == t) for t in TYPE_ORDER}
        summary = " ".join(f"{t}={n}" for t, n in counts.items() if n)
        print(f"\nCounts ({lang}): {summary} total={len(rows)}")
    return 0


def measure(text):
    text = text.replace("\r\n", "\n")
    return len(text), len(text.encode("utf-8")), round(len(text) / 4)


def cmd_sizes(args):
    print(f"# Typical load size (AGENTS + 01 + 02-backend), before = {args.rev}, after = working tree")
    print("\n| Lang | When | Files | Chars | UTF-8 bytes | Tokens (estimate, no tokenizer: chars/4) |")
    print("|---|---|---|---|---|---|")
    status = 0
    for lang in ("EN", "VN"):
        master, children, _ = lang_files(args.rev, lang)
        before = [master] + [p for p in children if Path(p).name[:2] in ("01", "02")]
        after = [f"agent-principles/{lang}/{n}" for n in ("AGENTS.master.md", "01-general.md", "02-backend.md")]
        totals = [0, 0, 0]
        for path in before:
            for k, v in enumerate(measure(git("show", f"{args.rev}:{path}"))):
                totals[k] += v
        print(f"| {lang} | before | {', '.join(Path(p).name for p in before)} | {totals[0]} | {totals[1]} | {totals[2]} |")
        missing = [p for p in after if not (REPO / p).is_file()]
        if missing:
            print(f"| {lang} | after | missing: {', '.join(missing)} | | | |")
            status = 1
            continue
        totals = [0, 0, 0]
        for path in after:
            for k, v in enumerate(measure((REPO / path).read_text(encoding="utf-8"))):
                totals[k] += v
        print(f"| {lang} | after | {', '.join(Path(p).name for p in after)} | {totals[0]} | {totals[1]} | {totals[2]} |")
    return status


MAPPING_HEADER = ["Old ID", "Type", "Old text", "New location", "Status"]
MAPPING_STATUS = re.compile(r"^(kept|reworded|merged|moved|split|dropped \(approved: [^,()]+, \d{4}-\d{2}-\d{2}\))$")
CITED_ID = re.compile(r"(?<![0-9#])([0-9]{2}#(?:[0-9]+|QG))(?![0-9A-Za-z])|\b(HL-[1-8])\b")


def table_cells(line):
    """Split a markdown table row on pipes that are not escaped as \\|."""
    parts = re.split(r"(?<!\\)\|", line.strip())
    return [p.strip().replace("\\|", "|") for p in parts[1:-1]]


def defined_ids():
    """Rule IDs defined in agent-principles/EN: bold NN#k / NN#QG in file NN, HL-n in Hard Lock headings."""
    base = REPO / "agent-principles/EN"
    ids = set()
    for path in base.glob("[0-9][0-9]-*.md"):
        nn = path.name[:2]
        ids.update(re.findall(rf"\*\*({nn}#(?:[0-9]+|QG))(?![0-9])", path.read_text(encoding="utf-8")))
    master = base / "AGENTS.master.md"
    if master.is_file():
        for line in master.read_text(encoding="utf-8").splitlines():
            if line.startswith("### HL-"):
                ids.update(re.findall(r"HL-[1-8]", line.split(".", 1)[0]))
    return ids


def mapping_problems(rev, path):
    expected = {rid: rtype for rid, rtype, _ in inventory_rows(rev, "EN")}
    seen = {}
    problems = []
    defined = defined_ids()
    in_table = False
    for lineno, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        if not line.startswith("|"):
            in_table = False
            continue
        cells = table_cells(line)
        if cells == MAPPING_HEADER:
            in_table = True
            continue
        if not in_table or all(set(c) <= set("-: ") for c in cells):
            continue
        where = f"{path.name}:{lineno}"
        if len(cells) != 5:
            problems.append(f"{where}: row has {len(cells)} cells, expected 5")
            continue
        rid, rtype, _, location, status = cells
        if rid not in expected:
            problems.append(f"{where}: {rid} is not an inventory ID at {rev}")
        elif rtype != expected[rid]:
            problems.append(f"{where}: {rid} type is '{rtype}', inventory says '{expected[rid]}'")
        if rid in seen:
            problems.append(f"{where}: {rid} appears twice (first at line {seen[rid]})")
        seen.setdefault(rid, lineno)
        if not location:
            problems.append(f"{where}: {rid} has an empty New location")
        if not MAPPING_STATUS.match(status):
            problems.append(f"{where}: {rid} has invalid Status '{status}'")
        for nn_id, hl_id in CITED_ID.findall(location):
            cited = nn_id or hl_id
            if cited not in defined:
                problems.append(f"{where}: {rid} cites {cited}, which does not exist in agent-principles/EN")
    problems += [f"{path.name}: inventory ID {rid} is missing" for rid in expected if rid not in seen]
    return problems, len(expected)


def cmd_check_mapping(args):
    path = Path(args.file)
    if not path.is_absolute():
        path = Path.cwd() / path
    if not path.is_file():
        raise ReportError(f"{args.file} not found")
    problems, count = mapping_problems(args.rev, path)
    for msg in problems:
        print(f"MAPPING FAIL: {msg}", file=sys.stderr)
    if problems:
        print(f"MAPPING: FAIL ({len(problems)} problems)", file=sys.stderr)
        return 1
    print(f"MAPPING: OK ({count} items)")
    return 0


ROUTING_ROW = re.compile(r"^\|\s*(\d{2})\s*\|\s*(\d{2}-[a-z0-9-]+)\s*\|([^|]*)\|([^|]*)\|([^|]*)\|\s*$")


def front_matter(path):
    """Return (YAML mapping, body) of a file that starts with a --- front matter block."""
    import yaml

    text = path.read_text(encoding="utf-8").replace("\r\n", "\n")
    if not text.startswith("---\n") or "\n---\n" not in text[3:]:
        raise ReportError(f"{path.relative_to(REPO).as_posix()} has no front matter block")
    head, body = text[4:].split("\n---\n", 1)
    try:
        data = yaml.safe_load(head)
    except yaml.YAMLError as exc:
        raise ReportError(f"{path.relative_to(REPO).as_posix()} front matter is not valid YAML: {exc}") from exc
    if not isinstance(data, dict):
        raise ReportError(f"{path.relative_to(REPO).as_posix()} front matter is not a mapping")
    return data, body


def adapter_errors():
    """Yield one message per adapter that does not point at the installed rule files."""
    agents = REPO / "AGENTS.md"
    if not agents.is_file():
        yield "AGENTS.md is missing"
        return
    rows = {}
    for line in agents.read_text(encoding="utf-8").splitlines():
        m = ROUTING_ROW.match(line)
        if m:
            rows[m.group(2)] = re.findall(r"`([^`]+)`", m.group(4))
    rules = sorted(p.stem for p in (REPO / ".agents/rules").glob("[0-9][0-9]-*.md"))
    if sorted(rows) != rules:
        yield f"AGENTS.md routing rows {sorted(set(rows) ^ set(rules))} do not match .agents/rules"
    for slug in rules:
        ref = f".agents/rules/{slug}.md"
        patterns = rows.get(slug, [])
        kiro = REPO / ".kiro/steering" / f"{slug}.md"
        cursor = REPO / ".cursor/rules" / ("core.mdc" if slug.startswith("01-") else f"{slug}.mdc")
        for path in (kiro, cursor):
            if not path.is_file():
                yield f"missing adapter {path.relative_to(REPO).as_posix()}"
        if not (kiro.is_file() and cursor.is_file()):
            continue
        try:
            kdata, kbody = front_matter(kiro)
            cdata, cbody = front_matter(cursor)
        except ReportError as exc:
            yield str(exc)
            continue
        if f"#[[file:{ref}]]" not in kbody:
            yield f"{kiro.name}: body does not reference #[[file:{ref}]]"
        if ref not in cbody:
            yield f"{cursor.name}: body does not reference {ref}"
        if slug.startswith("01-"):
            if kdata.get("inclusion") != "always":
                yield f"{kiro.name}: 01 must use inclusion: always"
            if cdata.get("alwaysApply") is not True:
                yield f"{cursor.name}: 01 must use alwaysApply: true"
            continue
        if cdata.get("alwaysApply") is not False:
            yield f"{cursor.name}: alwaysApply must be false"
        if not cdata.get("description"):
            yield f"{cursor.name}: description is missing"
        if patterns:
            if kdata.get("inclusion") != "fileMatch":
                yield f"{kiro.name}: rows with file patterns must use inclusion: fileMatch"
            if kdata.get("fileMatchPattern") != patterns:
                yield f"{kiro.name}: fileMatchPattern {kdata.get('fileMatchPattern')} != AGENTS.md patterns {patterns}"
            globs = [g.strip() for g in str(cdata.get("globs", "")).split(",") if g.strip()]
            if globs != patterns:
                yield f"{cursor.name}: globs {globs} != AGENTS.md patterns {patterns}"
        else:
            if kdata.get("inclusion") != "auto" or kdata.get("name") != slug or not kdata.get("description"):
                yield f"{kiro.name}: phase-only rows must use inclusion: auto with name: {slug} and a description"
            if "globs" in cdata:
                yield f"{cursor.name}: phase-only rows must not set globs"
    for name, needles in (("CLAUDE.md", ["@AGENTS.md", "@.agents/rules/01-general.md"]),
                          ("GEMINI.md", ["@AGENTS.md", "@.agents/rules/01-general.md"]),
                          (".github/copilot-instructions.md", ["AGENTS.md", ".agents/rules/01-general.md"])):
        path = REPO / name
        if not path.is_file():
            yield f"missing adapter {name}"
            continue
        text = path.read_text(encoding="utf-8")
        for needle in needles:
            if needle not in text:
                yield f"{name}: does not reference {needle}"
    aider = REPO / ".aider.conf.yml"
    if not aider.is_file():
        yield "missing adapter .aider.conf.yml"
    else:
        import yaml

        read = (yaml.safe_load(aider.read_text(encoding="utf-8")) or {}).get("read")
        if read != ["AGENTS.md", ".agents/rules/01-general.md"]:
            yield f".aider.conf.yml read list is {read}, expected [AGENTS.md, .agents/rules/01-general.md]"


def cmd_check_adapters(args):
    errors = list(adapter_errors())
    for msg in errors:
        print(f"ADAPTERS FAIL: {msg}", file=sys.stderr)
    if errors:
        print(f"ADAPTERS: FAIL ({len(errors)})", file=sys.stderr)
        return 1
    count = len(list((REPO / ".agents/rules").glob("[0-9][0-9]-*.md")))
    print(f"ADAPTERS: OK ({count} roles: Kiro steering, Cursor rules, CLAUDE.md, GEMINI.md, Copilot, Aider)")
    return 0


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    sub = parser.add_subparsers(dest="command", required=True)
    chk = sub.add_parser("check-adapters", help="tool adapters point at the installed rule files")
    chk.set_defaults(func=cmd_check_adapters)
    inv = sub.add_parser("inventory", help="list every old item at REV")
    inv.add_argument("--rev", required=True)
    inv.add_argument("--lang", choices=["EN", "VN"])
    inv.set_defaults(func=cmd_inventory)
    siz = sub.add_parser("sizes", help="typical load size before/after")
    siz.add_argument("--rev", required=True)
    siz.set_defaults(func=cmd_sizes)
    chm = sub.add_parser("check-mapping", help="mapping table covers every EN inventory item at REV")
    chm.add_argument("--rev", required=True)
    chm.add_argument("file")
    chm.set_defaults(func=cmd_check_mapping)
    args = parser.parse_args(argv)
    try:
        return args.func(args)
    except ReportError as exc:
        print(f"principles-report: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main())

#!/usr/bin/env python3
"""
Automated structural, HCL2 lexical/balance, JSON, and Floci-GCP endpoint validator
for all 50 tutorial projects.
"""
import json
import pathlib
import re
import sys

REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
PROJECTS_DIR = REPO_ROOT / "projects"

def check_hcl_balance(path: pathlib.Path) -> list[str]:
    """Lexes an HCL/TF file respecting comments, quoted strings, and heredocs, checking balanced brackets."""
    text = path.read_text(encoding="utf-8")
    errors = []
    if "__FLOCI_PROVIDER__" in text:
        errors.append("Unresolved __FLOCI_PROVIDER__ placeholder")

    # Detect unescaped %{...} HCL2 template directives (e.g. curl -w '%{http_code}' must be '%%{http_code}')
    for m in re.finditer(r'(?<!%)%\{(?!if\b|else\b|endif\b|for\b|endfor\b)([^}]+)\}', text):
        errors.append(f"Unescaped HCL2 template directive: %{{{m.group(1)}}}")

    # Detect malformed adjacent string quotes caused by unescaped inner quotes
    for idx, line in enumerate(text.splitlines(), 1):
        stripped = line.lstrip()
        if stripped.startswith("#") or stripped.startswith("//"):
            continue
        if re.search(r'^\s*(filter|data|value)\s*=\s*"(?:\\.|[^"\\])*"[a-zA-Z0-9_/\{\}\\]', line):
            errors.append(f"Line {idx}: unescaped inner quote in string assignment")

    # Check custom endpoints always end with trailing /
    for m in re.finditer(r'([a-z0-9_]+_custom_endpoint)\s*=\s*"([^"]+)"', text):
        ep_name, ep_val = m.group(1), m.group(2)
        if not ep_val.endswith("/"):
            errors.append(f"{ep_name} missing trailing slash: {ep_val}")
        if ep_name == "iam_custom_endpoint":
            errors.append("Uses tombstoned iam_custom_endpoint instead of iam_beta_custom_endpoint")

    lines = text.splitlines()
    stack = []
    pairs = {"{": "}", "[": "]", "(": ")"}
    closing = set(pairs.values())
    in_block_comment = False
    heredoc_delim = None

    for lineno, line in enumerate(lines, start=1):
        if heredoc_delim is not None:
            if line.strip() == heredoc_delim:
                heredoc_delim = None
            continue

        i = 0
        n = len(line)
        in_str = False
        while i < n:
            ch = line[i]
            nxt = line[i + 1] if i + 1 < n else ""

            if in_block_comment:
                if ch == "*" and nxt == "/":
                    in_block_comment = False
                    i += 2
                    continue
                i += 1
                continue

            if in_str:
                if ch == "\\":
                    i += 2
                    continue
                if ch == '"':
                    in_str = False
                i += 1
                continue

            # Comments outside strings
            if ch == "#":
                break
            if ch == "/" and nxt == "/":
                break
            if ch == "/" and nxt == "*":
                in_block_comment = True
                i += 2
                continue

            # Heredoc start: <<EOF or <<-EOF
            if ch == "<" and nxt == "<":
                m_hd = re.match(r"<<-?([A-Za-z_][A-Za-z0-9_]*)", line[i:])
                if m_hd:
                    heredoc_delim = m_hd.group(1)
                    break

            if ch == '"':
                in_str = True
                i += 1
                continue

            if ch in pairs:
                stack.append((ch, lineno))
            elif ch in closing:
                if not stack:
                    errors.append(f"Line {lineno}: unexpected '{ch}'")
                else:
                    open_ch, open_line = stack.pop()
                    if pairs[open_ch] != ch:
                        errors.append(f"Line {lineno}: mismatched '{ch}' for '{open_ch}' opened on line {open_line}")
            i += 1

        if in_str:
            errors.append(f"Line {lineno}: unclosed string literal")

    if heredoc_delim is not None:
        errors.append(f"Unclosed heredoc <<{heredoc_delim}")
    if stack:
        for open_ch, open_line in stack:
            errors.append(f"Unclosed '{open_ch}' opened on line {open_line}")
    return errors


def main() -> int:
    failures = []
    if not PROJECTS_DIR.is_dir():
        print("ERROR: projects/ directory missing!", file=sys.stderr)
        return 1

    dirs = sorted(p for p in PROJECTS_DIR.iterdir() if p.is_dir())
    if len(dirs) != 50:
        failures.append(f"Expected 50 project directories, found {len(dirs)}")

    seen_nums = []
    total_hcl = 0
    total_json = 0

    for d in dirs:
        m = re.match(r"^(\d{2})-", d.name)
        if not m:
            failures.append(f"Invalid project folder prefix: {d.name}")
            continue
        seen_nums.append(int(m.group(1)))

        readme = d / "README.md"
        if not readme.is_file() or readme.stat().st_size < 200:
            failures.append(f"{d.name}: missing or too-short README.md")

        hcl_files = list(d.rglob("*.tf")) + list(d.rglob("*.hcl")) + list(d.rglob("*.tfvars"))
        if not hcl_files:
            failures.append(f"{d.name}: contains no .tf/.hcl files")

        for hf in hcl_files:
            total_hcl += 1
            errs = check_hcl_balance(hf)
            for e in errs:
                failures.append(f"{hf.relative_to(REPO_ROOT)}: {e}")

        for jf in d.rglob("*.json"):
            total_json += 1
            try:
                json.loads(jf.read_text(encoding="utf-8"))
            except Exception as exc:
                failures.append(f"{jf.relative_to(REPO_ROOT)}: invalid JSON ({exc})")

    expected_nums = list(range(1, 51))
    if seen_nums != expected_nums:
        missing = set(expected_nums) - set(seen_nums)
        failures.append(f"Project numbering mismatch! Missing: {sorted(missing)}")

    if failures:
        print(f"FAILED with {len(failures)} issue(s):", file=sys.stderr)
        for f in failures:
            print(f"  - {f}", file=sys.stderr)
        return 1

    print(f"SUCCESS: Verified all 50 projects (01..50), {total_hcl} HCL/TF files, and {total_json} JSON files with 0 errors!")
    return 0


if __name__ == "__main__":
    sys.exit(main())

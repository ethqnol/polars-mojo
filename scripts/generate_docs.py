#!/usr/bin/env python3
"""Generate API reference markdown from Mojo docstrings (`docs/api-reference.md`)."""

import json
import subprocess
import sys
from pathlib import Path

ROOT_DIR = Path(__file__).resolve().parent.parent
DOCS_DIR = ROOT_DIR / "docs"
API_MD_FILE = DOCS_DIR / "api-reference.md"


def run_mojo_doc() -> dict:
    cmd = ["mojo", "doc", "-I", ".", "molars"]
    res = subprocess.run(cmd, cwd=ROOT_DIR, capture_output=True, text=True, check=True)
    return json.loads(res.stdout)


def format_docstring(summary: str, description: str) -> str:
    parts = []
    if summary:
        parts.append(summary.strip())
    if description:
        parts.append(description.strip())
    return "\n\n".join(parts)


def generate_markdown(doc_json: dict) -> str:
    lines = [
        "---",
        "title: API Reference",
        "sidebar_label: API Reference",
        "---",
        "",
        "# API Reference (Auto-Generated)",
        "",
        "*Generated from source docstrings via `mojo doc`.*",
        "",
    ]

    decl = doc_json.get("decl", {})
    modules = decl.get("modules", [])

    for module in sorted(modules, key=lambda m: m.get("name", "")):
        mod_name = module.get("name", "")
        if mod_name.startswith("__"):
            continue

        lines.append(f"## Module `molars.{mod_name}`\n")

        structs = module.get("structs", [])
        for st in sorted(structs, key=lambda s: s.get("name", "")):
            st_name = st.get("name", "")
            lines.append(f"### `struct {st_name}`\n")

            traits = [t.get("name") for t in st.get("parentTraits", []) if t.get("name")]
            if traits:
                lines.append(f"**Implemented Traits**: `{', '.join(traits)}`\n")

            summary = format_docstring(st.get("summary", ""), st.get("description", ""))
            if summary:
                lines.append(f"{summary}\n")

            functions = st.get("functions", [])
            if functions:
                lines.append("#### Methods\n")

            for fn in functions:
                for ov in fn.get("overloads", []):
                    sig = ov.get("signature", "")
                    fn_summary = format_docstring(ov.get("summary", ""), ov.get("description", ""))

                    lines.append(f"##### `{sig}`\n")
                    if fn_summary:
                        lines.append(f"{fn_summary}\n")

                    args = [a for a in ov.get("args", []) if a.get("name") != "self"]
                    if args:
                        lines.append("**Arguments:**\n")
                        for arg in args:
                            a_name = arg.get("name", "")
                            a_type = arg.get("type", "")
                            a_desc = arg.get("description", "").strip()
                            type_str = f" (`{a_type}`)" if a_type else ""
                            desc_str = f": {a_desc}" if a_desc else ""
                            lines.append(f"- `{a_name}`{type_str}{desc_str}")
                        lines.append("")

                    ret = ov.get("returns")
                    if ret and (ret.get("type") or ret.get("doc")):
                        ret_type = ret.get("type", "")
                        ret_doc = ret.get("doc", "").strip()
                        lines.append(
                            f"**Returns:** `{ret_type}`"
                            + (f" - {ret_doc}" if ret_doc else "")
                            + "\n"
                        )

                    if ov.get("raises") and ov.get("raisesDoc"):
                        lines.append(f"**Raises:** {ov.get('raisesDoc').strip()}\n")

                    lines.append("---\n")

    return "\n".join(lines)


def main():
    print("Running `mojo doc` to extract docstrings...")
    try:
        doc_json = run_mojo_doc()
    except subprocess.CalledProcessError as e:
        print(f"Error running mojo doc: {e.stderr}", file=sys.stderr)
        sys.exit(1)

    print(f"Writing auto-generated reference to {API_MD_FILE}...")
    api_md = generate_markdown(doc_json)
    DOCS_DIR.mkdir(parents=True, exist_ok=True)
    API_MD_FILE.write_text(api_md, encoding="utf-8")
    print("Done.")


if __name__ == "__main__":
    main()

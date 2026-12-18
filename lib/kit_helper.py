#!/usr/bin/env python3
"""Zero-dependency helper CLI for install-agent-kit.sh:
- infer-meta: infer project name & slug from existing repo files
- detect-stack / print-stack / render-detected-overlay: delegated to stack_detector.py
- extract-verify-local / splice-verify-local: preserve .agents/verification.md §1.1
- render-file: template placeholder substitution
"""
import json
import os
import re
import shutil
import sys

from stack_detector import detect_stack, print_stack_summary, render_detected_overlay

OLD_DEFAULT_VERIFY_SNIPPET = "按本项目技术栈追加静态检查、单元测试、构建与端到端。把真实命令写在这里"
LOCAL_START = "<!-- agent-kit-local:start -->"
LOCAL_END = "<!-- agent-kit-local:end -->"


def slugify(raw: str) -> str:
    s = re.sub(r"^@[^/]+/", "", raw.strip())
    s = re.sub(r"[^a-zA-Z0-9]+", "-", s).strip("-").lower()
    if not s:
        return "my-app"
    return s if re.match(r"^[a-z]", s) else f"app-{s}"


def read_text(path: str) -> str:
    try:
        with open(path, encoding="utf-8", errors="ignore") as f:
            return f.read()
    except OSError:
        return ""


def read_json(path: str):
    try:
        with open(path, encoding="utf-8") as f:
            return json.load(f)
    except Exception:
        return None


def infer_meta(root: str, given_name: str = "", given_slug: str = "") -> dict:
    name, slug = given_name.strip(), given_slug.strip()
    if name and not slug:
        return {"name": name, "slug": slugify(name)}
    for d in (".grok/rules", ".trae/rules"):
        full = os.path.join(root, d)
        if os.path.isdir(full):
            for fn in sorted(os.listdir(full)):
                m = re.match(r"^00-([a-z][a-z0-9-]*)-rules\.md$", fn)
                if m:
                    slug = m.group(1)
                    break
        if slug:
            break
    for rel in ("AGENTS.md", "CLAUDE.md", ".agents/README.md", ".agent/README.md"):
        m = re.search(r"产品名：\*\*([^*]+)\*\*", read_text(os.path.join(root, rel)))
        if m and m.group(1).strip() != "{{PROJECT_NAME}}":
            name = m.group(1).strip()
            break
    pkg = read_json(os.path.join(root, "package.json"))
    if isinstance(pkg, dict):
        pkg_name = str(pkg.get("displayName") or pkg.get("name") or "").strip()
        if pkg_name:
            name = name or pkg_name
            slug = slug or slugify(str(pkg.get("name") or pkg_name))
    if not name or not slug:
        for mf, pat in (
            ("pyproject.toml", r'(?m)^\s*name\s*=\s*["\']([^"\']+)["\']'),
            ("Cargo.toml", r'(?m)^\s*name\s*=\s*["\']([^"\']+)["\']'),
            ("go.mod", r"(?m)^\s*module\s+(\S+)"),
        ):
            m = re.search(pat, read_text(os.path.join(root, mf)))
            if m:
                val = m.group(1).rstrip("/").split("/")[-1]
                name, slug = name or val, slug or slugify(val)
                break
    base = os.path.basename(os.path.abspath(root)) or "my-app"
    return {"name": name or base, "slug": slug or slugify(base)}


def extract_verify_local(path: str) -> str:
    txt = read_text(path)
    if not txt:
        return ""
    m = re.search(rf"{re.escape(LOCAL_START)}\r?\n?(.*?)\r?\n?{re.escape(LOCAL_END)}", txt, flags=re.S)
    if m:
        body = m.group(1).strip()
        return "" if OLD_DEFAULT_VERIFY_SNIPPET in body else body
    m2 = re.search(r"(?m)^### 1\.1[^\n]*\n(.*?)(?=^## 2\.)", txt, flags=re.S)
    if m2:
        body = m2.group(1).strip()
        return "" if (not body or OLD_DEFAULT_VERIFY_SNIPPET in body) else body
    return "__EXTRACT_FAILED__"


def splice_verify_local(rendered_text: str, local_body: str) -> str:
    if not local_body or local_body == "__EXTRACT_FAILED__":
        return rendered_text
    pat = re.compile(rf"({re.escape(LOCAL_START)}\n)(.*?)(\n{re.escape(LOCAL_END)})", flags=re.S)
    return pat.sub(lambda m: f"{m.group(1)}{local_body}{m.group(3)}", rendered_text, count=1) if pat.search(rendered_text) else rendered_text


def copy_missing_tree(src_root: str, dst_root: str) -> None:
    if not os.path.isdir(src_root):
        return
    for dp, _, fns in os.walk(src_root):
        rel_dir = os.path.relpath(dp, src_root)
        target_dir = dst_root if rel_dir == "." else os.path.join(dst_root, rel_dir)
        os.makedirs(target_dir, exist_ok=True)
        for fn in fns:
            dst_f = os.path.join(target_dir, fn)
            if not os.path.exists(dst_f):
                shutil.copy2(os.path.join(dp, fn), dst_f)


def main() -> int:
    if len(sys.argv) < 2:
        return 2
    cmd = sys.argv[1]
    if cmd == "infer-meta":
        g_name = sys.argv[3] if len(sys.argv) > 3 else ""
        g_slug = sys.argv[4] if len(sys.argv) > 4 else ""
        print(json.dumps(infer_meta(sys.argv[2], g_name, g_slug), ensure_ascii=False))
    elif cmd == "copy-missing-tree":
        copy_missing_tree(sys.argv[2], sys.argv[3])
    elif cmd == "detect-stack":
        print(json.dumps(detect_stack(sys.argv[2]), ensure_ascii=False))
    elif cmd == "print-stack":
        print_stack_summary(json.loads(sys.argv[2]))
    elif cmd == "extract-verify-local":
        sys.stdout.write(extract_verify_local(sys.argv[2]))
    elif cmd == "splice-verify-local":
        out = splice_verify_local(read_text(sys.argv[2]), read_text(sys.argv[3]).strip())
        os.makedirs(os.path.dirname(sys.argv[4]) or ".", exist_ok=True)
        open(sys.argv[4], "w", encoding="utf-8").write(out)
    elif cmd == "render-file":
        text = read_text(sys.argv[2])
        for k, env_k in (("{{PROJECT_NAME}}", "KIT_PROJECT_NAME"), ("{{PROJECT_SLUG}}", "KIT_PROJECT_SLUG"), ("{{KIT_VERSION}}", "KIT_VERSION"), ("{{MCP_CLI}}", "KIT_MCP_CLI")):
            text = text.replace(k, os.environ.get(env_k, ""))
        os.makedirs(os.path.dirname(sys.argv[3]) or ".", exist_ok=True)
        open(sys.argv[3], "w", encoding="utf-8").write(text)
    elif cmd == "render-detected-overlay":
        render_detected_overlay(sys.argv[2], sys.argv[3], sys.argv[4])
    else:
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())

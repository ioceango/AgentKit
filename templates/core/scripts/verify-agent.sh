#!/usr/bin/env bash
# agent-kit-core: {{KIT_VERSION}}
# Stack-agnostic docs & security gate: .agents core files, 00-15 rules, pointer purity,
# FEAT/BUG four-docs, template/variable placeholders, handoff/review-report, PNG links, and secret scan.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
AGENT_DIR="$ROOT_DIR/.agents"
FEATURES_DIR="$ROOT_DIR/docs/features"
BUGFIX_DIR="$ROOT_DIR/docs/bug-fix"
REQUIRED_AGENT=(README.md architecture.md rules.md constraints.md workflow.md verification.md design.md collaboration.md)
REQUIRED_RULES=(
  00-how-to-read.md
  01-code-standards.md
  02-logging.md
  03-engineering-principles.md
  04-layering-and-patterns.md
  05-iteration.md
  06-automated-testing.md
  07-database.md
  08-git.md
  09-deployment.md
  10-context-and-tokens.md
  11-multi-model-collaboration.md
  12-frontend-engineering.md
  13-middleware-and-integration.md
  14-api-and-security.md
  15-system-security.md
)
REQUIRED_DOCS=(spec.md plan.md checklist.md test-report.md)

DOC_ISSUES=()
add_issue() { DOC_ISSUES+=("$1"); }

has_unfilled_markers() {
  local file="$1" mode="${2:-all}"
  python3 -c '
import re, sys
text = open(sys.argv[1], encoding="utf-8", errors="ignore").read()
mode = sys.argv[2]
text = re.sub(r"\x60{3}.*?\x60{3}", "", text, flags=re.S)
text = re.sub(r"\x60[^\x60\n]+\x60", "", text)
var_pat = r"\{\{(?:PROJECT_NAME|PROJECT_SLUG|KIT_VERSION|MCP_CLI)\}\}"
if mode == "vars":
    sys.exit(0 if re.search(var_pat, text) else 1)
full_pat = (
    var_pat
    + r"|TODO|待填写|待补充|FIXME|<占位|XXX-占位"
    + r"|<一句话标题>|<条目\s*1>|<可观测的具体结果>|<可判定真假的具体结果>"
    + r"|<在此内嵌|<Step\s*1>|<模型名>|<git commit sha"
    + r"|FEAT-NNN-slug|BUG-NNN-slug|FEAT-000-example|BUG-000-example"
    + r"|R<序号>|<YYYY-MM-DD>|豁免理由：_{3,}"
    + r"|⬜ 未确认 / ✅ 已确认|✅ 通过 / ⚠️ 有条件通过 / ❌ 不通过"
    + r"|进行中 / 连败升级 / 待审查 / 待验证 / 已交接完成|可合入 / 须先修阻塞 / 有条件合入"
)
sys.exit(0 if re.search(full_pat, text) else 1)
' "$file" "$mode"
}

check_secret_leaks() {
  local hit
  while IFS= read -r hit; do
    [ -n "$hit" ] || continue
    add_issue "检测到疑似明文私钥或高危凭证泄漏（违反脱敏红线）：${hit}"
  done < <(python3 -c '
import os, re, sys
root = sys.argv[1]
pat = re.compile(
    r"-----BEGIN (?:RSA |EC |DSA |OPENSSH |ENCRYPTED )?PRIVATE KEY-----"
    r"|\bAKIA[0-9A-Z]{16}\b"
    r"|\bgh[pousr]_[A-Za-z0-9]{36,}\b"
    r"|\bgithub_pat_[A-Za-z0-9_]{50,}\b"
    r"|\bglpat-[A-Za-z0-9_-]{20,}\b"
    r"|\bsk-(?:proj|ant|live)-[A-Za-z0-9_-]{20,}\b"
    r"|\bxox[baprs]-[A-Za-z0-9-]{20,}\b"
)
targets = ["AGENTS.md", "CLAUDE.md"]
for sub in (".agents", ".grok/rules", ".trae/rules", "docs/rules/custom", "docs/features", "docs/bug-fix"):
    p = os.path.join(root, sub)
    if not os.path.isdir(p):
        continue
    for dp, dns, fns in os.walk(p):
        dns[:] = [d for d in dns if not d.startswith(".backup-")]
        for fn in sorted(fns):
            if fn.endswith((".md", ".toml", ".json", ".yml", ".yaml")):
                targets.append(os.path.relpath(os.path.join(dp, fn), root))
for rel in targets:
    fp = os.path.join(root, rel)
    if os.path.isfile(fp):
        txt = open(fp, encoding="utf-8", errors="ignore").read()
        m = pat.search(txt)
        if m:
            label = m.group(0)[:14] + "..."
            print(f"{rel} ({label})")
' "$ROOT_DIR")
}

check_agent_spec() {
  local doc present=0
  if [ ! -d "$AGENT_DIR" ]; then
    add_issue ".agents/ 规约目录缺失（跨工具单一事实源，必须存在）"
    return
  fi
  for doc in "${REQUIRED_AGENT[@]}"; do
    if [ ! -f "$AGENT_DIR/$doc" ]; then
      add_issue "缺少跨工具规约文件：.agents/${doc}"
      continue
    fi
    if [ ! -s "$AGENT_DIR/$doc" ]; then
      add_issue "跨工具规约文件为空：.agents/${doc}"
      continue
    fi
    if has_unfilled_markers "$AGENT_DIR/$doc" vars; then
      add_issue "跨工具规约仍含未替换模板变量：.agents/${doc}"
      continue
    fi
    present=$((present + 1))
  done
  echo "  跨工具规约(.agents)：${present}/${#REQUIRED_AGENT[@]} 份文件就绪"
}

check_generic_rules() {
  local doc present=0
  local rules_dir="$ROOT_DIR/docs/rules"
  if [ ! -d "$rules_dir" ]; then
    add_issue "缺少通用细则目录：docs/rules/"
    return
  fi
  for doc in "${REQUIRED_RULES[@]}"; do
    if [ ! -f "$rules_dir/$doc" ]; then
      add_issue "缺少通用细则：docs/rules/${doc}"
      continue
    fi
    if [ ! -s "$rules_dir/$doc" ]; then
      add_issue "通用细则为空：docs/rules/${doc}"
      continue
    fi
    present=$((present + 1))
  done
  echo "  通用细则(docs/rules)：${present}/${#REQUIRED_RULES[@]} 份文件就绪"
}

check_custom_rules() {
  local custom_dir="$ROOT_DIR/docs/rules/custom"
  [ -d "$custom_dir" ] || return 0
  local index_file="$custom_dir/README.md"
  local f base count=0
  shopt -s nullglob
  for f in "$custom_dir"/*.md; do
    [ -f "$f" ] || continue
    base="$(basename "$f")"
    [ "$base" = "README.md" ] && continue
    count=$((count + 1))
    if [ ! -s "$f" ]; then
      add_issue "自定义细则为空：docs/rules/custom/${base}"
      continue
    fi
    if has_unfilled_markers "$f" all; then
      add_issue "自定义细则仍含未完成占位标记：docs/rules/custom/${base}"
    fi
    if [ -f "$index_file" ]; then
      if ! grep -q "$base" "$index_file"; then
        add_issue "自定义细则未登记到索引 docs/rules/custom/README.md：${base}"
      fi
    fi
  done
  shopt -u nullglob
  if [ "$count" -gt 0 ] && [ ! -f "$index_file" ]; then
    add_issue "缺少自定义细则索引文件：docs/rules/custom/README.md"
  fi
  echo "  自定义细则(docs/rules/custom)：发现 ${count} 份扩展细则"
}

collect_pointers() {
  POINTERS=(AGENTS.md CLAUDE.md)
  local f
  shopt -s nullglob
  if [ -d "$ROOT_DIR/.grok/rules" ]; then
    for f in "$ROOT_DIR/.grok/rules"/00-*-rules.md; do
      [ -f "$f" ] || continue
      POINTERS+=("${f#"$ROOT_DIR"/}")
    done
  fi
  if [ -d "$ROOT_DIR/.trae/rules" ]; then
    for f in "$ROOT_DIR/.trae/rules"/00-*-rules.md; do
      [ -f "$f" ] || continue
      POINTERS+=("${f#"$ROOT_DIR"/}")
    done
  fi
  shopt -u nullglob
}

check_tool_pointers() {
  local pointer pointer_path ok=0 grok_n=0 trae_n=0
  collect_pointers
  for pointer in "${POINTERS[@]}"; do
    pointer_path="$ROOT_DIR/$pointer"
    case "$pointer" in
      .grok/rules/*) grok_n=$((grok_n + 1)) ;;
      .trae/rules/*) trae_n=$((trae_n + 1)) ;;
    esac
    if [ ! -f "$pointer_path" ]; then
      add_issue "缺少工具入口指针文件：${pointer}"
      continue
    fi
    if [ ! -s "$pointer_path" ]; then
      add_issue "工具入口指针文件为空：${pointer}"
      continue
    fi
    if ! grep -q '\.agents/' "$pointer_path"; then
      add_issue "工具入口指针未指向 .agents/：${pointer}（须包含 .agents/ 必读清单）"
      continue
    fi
    if grep -q '^## 关键红线摘要' "$pointer_path"; then
      add_issue "工具入口指针含红线条款拷贝：${pointer}（须为纯路标，条款只写在 .agents/）"
      continue
    fi
    if has_unfilled_markers "$pointer_path" vars; then
      add_issue "工具入口指针仍含未替换模板变量：${pointer}"
      continue
    fi
    ok=$((ok + 1))
  done
  if [ "$grok_n" -lt 1 ]; then
    add_issue "缺少 Grok 入口指针：.grok/rules/00-<slug>-rules.md"
  fi
  if [ "$trae_n" -lt 1 ]; then
    add_issue "缺少 Trae 入口指针：.trae/rules/00-<slug>-rules.md"
  fi
  echo "  工具入口指针：${ok}/${#POINTERS[@]} 份有效并指向 .agents/"
}

check_diagram_links() {
  local dir="$1" base="$2" doc="$3"
  local doc_path="$dir/$doc"
  [ -f "$doc_path" ] || return 0
  local item rel target
  while IFS= read -r item; do
    [ -n "$item" ] || continue
    if [ "$item" = "__MISSING_ML_DIAGRAM__" ]; then
      add_issue "M/L 级迭代缺少 ./diagrams/*.png 设计图表引用：${base}/${doc}"
      continue
    fi
    rel="${item#LINK:}"
    target="$dir/${rel#./}"
    if [ ! -f "$target" ]; then
      add_issue "设计图表断链（文件不存在）：${base}/${doc} -> ${rel}"
    elif [ ! -s "$target" ]; then
      add_issue "设计图表为空文件：${base}/${doc} -> ${rel}"
    fi
  done < <(python3 -c '
import re, sys
raw = open(sys.argv[1], encoding="utf-8", errors="ignore").read()
no_fence = re.sub(r"\x60{3}.*?\x60{3}", "", raw, flags=re.S)
text = re.sub(r"\x60[^\x60\n]+\x60", "", no_fence)
links = []
for m in re.finditer(r"!\[[^\]]*\]\(([^)\s]+)\)", text):
    p = m.group(1)
    if (p.startswith("./diagrams/") or p.startswith("diagrams/")) and p.lower().endswith(".png"):
        links.append(p)
        print(f"LINK:{p}")
is_ml = bool(re.search(r"(?m)^\|\s*[*_\x60]*复杂度分档[*_\x60]*\s*\|\s*[*_\x60]*[ML](?:[^A-Za-z]|$)", no_fence))
exempt = bool(re.search(r"豁免(?:设计)?(?:PNG\s*)?图表|S\s*级微改动豁免", no_fence))
if is_ml and not links and not exempt:
    print("__MISSING_ML_DIAGRAM__")
' "$doc_path")
}

check_test_screenshots() {
  local dir="$1" base="$2"
  local doc_path="$dir/test-report.md"
  [ -f "$doc_path" ] || return 0
  local rel target
  while IFS= read -r rel; do
    [ -n "$rel" ] || continue
    target="$dir/${rel#./}"
    if [ ! -f "$target" ]; then
      add_issue "验收截图断链（文件不存在）：${base}/test-report.md -> ${rel}"
    elif [ ! -s "$target" ]; then
      add_issue "验收截图为空文件：${base}/test-report.md -> ${rel}"
    fi
  done < <(python3 -c '
import re, sys
text = open(sys.argv[1], encoding="utf-8", errors="ignore").read()
text = re.sub(r"\x60{3}.*?\x60{3}", "", text, flags=re.S)
pat = r"(?:\./)?test-report/S[0-9]{2}-[A-Za-z0-9_-]+\.png"
seen = set()
for line in text.splitlines():
    src = line if line.lstrip().startswith("|") else re.sub(r"\x60[^\x60\n]+\x60", "", line)
    for p in re.findall(pat, src):
        if p not in seen:
            seen.add(p)
            print(p)
' "$doc_path")
}

check_iteration_dir() {
  local dir="$1" pattern="$2" index_file="$3" index_rel="$4"
  local base doc doc_path extra extra_rel
  base="$(basename "$dir")"
  if ! [[ "$base" =~ $pattern ]]; then
    add_issue "目录命名不合规：${base}（应匹配 ${pattern}）"
    return
  fi
  for doc in "${REQUIRED_DOCS[@]}"; do
    doc_path="$dir/$doc"
    if [ ! -f "$doc_path" ]; then
      add_issue "缺少文档：${base}/${doc}"
      continue
    fi
    if [ ! -s "$doc_path" ]; then
      add_issue "文档为空：${base}/${doc}"
      continue
    fi
    if has_unfilled_markers "$doc_path" all; then
      add_issue "文档仍含未完成占位标记：${base}/${doc}"
    fi
  done
  if [ -f "$index_file" ] && ! grep -q "$base" "$index_file"; then
    add_issue "未登记到索引 ${index_rel}：${base}"
  fi
  shopt -s nullglob
  for extra in "$dir"/handoff-*.md "$dir"/review*.md "$dir"/review-report/*.md; do
    [ -f "$extra" ] || continue
    extra_rel="${extra#"$dir"/}"
    if [ ! -s "$extra" ]; then
      add_issue "交接/审查文档为空：${base}/${extra_rel}"
      continue
    fi
    if has_unfilled_markers "$extra" all; then
      add_issue "交接/审查文档仍含未完成占位标记：${base}/${extra_rel}"
    fi
    if [[ "$extra_rel" == handoff-*.md ]] && [ "$(wc -l < "$extra" | tr -d ' ')" -gt 80 ]; then
      add_issue "交接文档超出 80 行上限（collaboration.md §4）：${base}/${extra_rel}"
    fi
  done
  shopt -u nullglob
  check_diagram_links "$dir" "$base" "spec.md"
  check_diagram_links "$dir" "$base" "plan.md"
  check_test_screenshots "$dir" "$base"
}

scan_category() {
  local root="$1" pattern="$2" index_rel="$3" label="$4"
  local index_file="$root/README.md"
  local dir count=0 ids=() id
  if [ ! -d "$root" ]; then
    add_issue "${label} 目录不存在：${index_rel} 的上级目录缺失"
    return
  fi
  if [ ! -f "$index_file" ]; then
    add_issue "${label} 索引文件缺失：${index_rel}"
  fi
  shopt -s nullglob
  for dir in "$root"/*/; do
    [ -d "$dir" ] || continue
    count=$((count + 1))
    check_iteration_dir "${dir%/}" "$pattern" "$index_file" "$index_rel"
    id="$(basename "${dir%/}" | cut -d- -f1-2)"
    ids+=("$id")
  done
  shopt -u nullglob
  if [ "${#ids[@]}" -gt 0 ]; then
    local dup
    dup="$(printf '%s\n' "${ids[@]}" | sort | uniq -d)"
    if [ -n "$dup" ]; then
      add_issue "${label} 存在重复编号：$(echo "$dup" | tr '\n' ' ')"
    fi
  fi
  echo "  ${label} 发现 ${count} 个编号目录"
}

echo "==== 文档合规 gate（verify-agent.sh）===="
check_agent_spec
check_generic_rules
check_custom_rules
check_tool_pointers
scan_category "$FEATURES_DIR" '^FEAT-[0-9]{3}-[a-z0-9]+(-[a-z0-9]+)*$' "docs/features/README.md" "需求(FEAT)"
scan_category "$BUGFIX_DIR" '^BUG-[0-9]{3}-[a-z0-9]+(-[a-z0-9]+)*$' "docs/bug-fix/README.md" "缺陷(BUG)"
check_secret_leaks

if [ "${#DOC_ISSUES[@]}" -gt 0 ]; then
  echo "文档合规校验未通过，共 ${#DOC_ISSUES[@]} 项问题："
  printf '  - %s\n' "${DOC_ISSUES[@]}"
  exit 1
fi
echo ".agents 规约齐全、00–15 全栈与安全细则就绪、工具指针有效、编号目录/图表/密钥防泄漏全部通过"
echo "✓ 文档合规 gate 通过"
exit 0

#!/usr/bin/env bash
# Install or upgrade the AgentKit governance skeleton in a target repository.
# Overlay files & third-party .agents/ subdirs are never overwritten silently.
set -euo pipefail

KIT_HOME="$(cd "$(dirname "$0")" && pwd)"
HELPER="$KIT_HOME/lib/kit_helper.py"
KIT_VERSION="$(tr -d ' \n' < "$KIT_HOME/VERSION")"
ROOT="." NAME="" SLUG="" PROFILE="auto" MCP_CLI=""
FORCE_CORE=0 UPGRADE=0 DRY_RUN=0 MIGRATE_DOT_AGENT=0 ADOPT_AGENTS=0
DETECT_STACK=-1 WITH_MCP=0 WITH_CI=0 WITH_REVIEW=0
TS="$(date +%Y%m%d-%H%M%S)"
WORK_TMP="$(mktemp -d "${TMPDIR:-/tmp}/agentkit-inst.XXXXXX")"
trap 'rm -rf "$WORK_TMP"' EXIT

usage() {
  cat <<'EOF'
Usage: install-agent-kit.sh [options]
  --root PATH            Target project root (default: .)
  --name TEXT            Product display name (auto-inferred if omitted)
  --slug SLUG            Lowercase hyphen slug (auto-inferred if omitted)
  --upgrade              One-click upgrade (implies --force-core, preserves overlay & verification §1.1)
  --force-core           Overwrite core files and valid pointer adapters (preserves verification §1.1)
  --dry-run              Preview planned changes without modifying any files
  --migrate-dot-agent    Safely migrate legacy 1.0/1.1 .agent/ -> .agents/ (implies --force-core)
  --adopt-agents         Backup unmarked conflicting files before adopting (implies --force-core)
  --detect-stack         Force read-only stack/DB/middleware/script detection
  --no-detect-stack      Skip automatic stack detection on existing codebases
  --profile PRESET       auto | web-fullstack | backend-api | frontend | cli-lib | monorepo
  --with-mcp             Write .mcp.json and Grok MCP block (requires --mcp-cli)
  --mcp-cli RELPATH      Playwright MCP cli path relative to --root
  --with-ci              Write .github/workflows/agent-docs.yml
  --with-review-skill    Copy generic code-review skill under .agents/skills/
EOF
}

parse_args() {
  while [ $# -gt 0 ]; do
    case "$1" in
      --root) ROOT="$2"; shift 2 ;;
      --name) NAME="$2"; shift 2 ;;
      --slug) SLUG="$2"; shift 2 ;;
      --force-core) FORCE_CORE=1; shift ;;
      --upgrade) UPGRADE=1; FORCE_CORE=1; shift ;;
      --dry-run) DRY_RUN=1; shift ;;
      --migrate-dot-agent) MIGRATE_DOT_AGENT=1; FORCE_CORE=1; shift ;;
      --adopt-agents) ADOPT_AGENTS=1; FORCE_CORE=1; shift ;;
      --detect-stack) DETECT_STACK=1; shift ;;
      --no-detect-stack) DETECT_STACK=0; shift ;;
      --profile) PROFILE="$2"; shift 2 ;;
      --with-mcp) WITH_MCP=1; shift ;;
      --mcp-cli) MCP_CLI="$2"; shift 2 ;;
      --with-ci) WITH_CI=1; shift ;;
      --with-review-skill) WITH_REVIEW=1; shift ;;
      -h|--help) usage; exit 0 ;;
      *) echo "unknown argument: $1" >&2; usage >&2; exit 2 ;;
    esac
  done
}

validate_args() {
  case "$PROFILE" in
    auto|web-fullstack|backend-api|frontend|cli-lib|monorepo) ;;
    *) echo "invalid --profile: ${PROFILE}" >&2; exit 2 ;;
  esac
  if [ "$WITH_MCP" -eq 1 ] && [ -z "$MCP_CLI" ]; then
    echo "--with-mcp requires --mcp-cli (path relative to --root)" >&2; exit 2
  fi
  [ -d "$ROOT" ] || { echo "--root is not a directory: ${ROOT}" >&2; exit 2; }
  ROOT="$(cd "$ROOT" && pwd)"
  if [ -z "$NAME" ] || [ -z "$SLUG" ]; then
    local meta
    meta="$(python3 "$HELPER" infer-meta "$ROOT" "$NAME" "$SLUG")"
    NAME="$(python3 -c 'import json,sys; print(json.loads(sys.argv[1])["name"])' "$meta")"
    SLUG="$(python3 -c 'import json,sys; print(json.loads(sys.argv[1])["slug"])' "$meta")"
  fi
  if ! [[ "$SLUG" =~ ^[a-z][a-z0-9-]*$ ]]; then
    echo "--slug must match ^[a-z][a-z0-9-]*$ (got: ${SLUG})" >&2; exit 2
  fi
  export KIT_PROJECT_NAME="$NAME" KIT_PROJECT_SLUG="$SLUG" KIT_VERSION KIT_MCP_CLI="$MCP_CLI"
}

subst() { python3 "$HELPER" render-file "$1" "$2"; }

should_write_core() { [ ! -f "$1" ] || [ "$FORCE_CORE" -eq 1 ]; }

emit_render() {
  local tag="$1" src="$2" dest="$3" force="$4" suffix="${5:-}"
  local rel="${dest#"$ROOT"/}"
  if [ -f "$dest" ] && [ "$force" -eq 0 ]; then
    printf '%-8s skip   %s\n' "$tag" "$rel"
    return
  fi
  if [ "$DRY_RUN" -eq 1 ]; then
    printf '%-8s plan   %s%s\n' "$tag" "$rel" "$suffix"
    return
  fi
  subst "$src" "$dest"
  if [ -x "$src" ] || [[ "$dest" == *.sh ]]; then chmod +x "$dest"; fi
  printf '%-8s write  %s%s\n' "$tag" "$rel" "$suffix"
}

read_kit_version() {
  [ -f "$1" ] || return 0
  head -n 3 "$1" | sed -n 's/.*agent-kit-core:[[:space:]]*\([0-9][0-9A-Za-z._-]*\).*/\1/p' | head -n 1
}

detect_repo_state() {
  OLD_VERSION="" REPO_STATE="no-agents"
  if [ -d "$ROOT/.agent" ] && [ ! -d "$ROOT/.agents" ]; then
    REPO_STATE="legacy-dot-agent"
    OLD_VERSION="$(read_kit_version "$ROOT/.agent/README.md")"
    if [ "$MIGRATE_DOT_AGENT" -eq 0 ]; then
      echo "error: 检测到旧版 .agent/ 目录（未存在 .agents/），拒绝静默建立双目录。" >&2
      echo "请使用安全迁移参数：bash \"$0\" --root \"$ROOT\" --upgrade --migrate-dot-agent" >&2
      exit 1
    fi
  elif [ -d "$ROOT/.agents" ]; then
    if [ -d "$ROOT/.agent" ]; then
      echo "warn: 仓库同时存在旧 .agent/ 与 .agents/，建议核对后归档或移除旧 .agent/ 防双源漂移。" >&2
    fi
    OLD_VERSION="$(read_kit_version "$ROOT/.agents/README.md")"
    if [ -n "$OLD_VERSION" ]; then
      REPO_STATE="agent-kit-${OLD_VERSION}"
    else
      REPO_STATE="third-party-agents"
    fi
  fi
}

check_unmarked_conflicts() {
  CONFLICTS=()
  local f rel dest adapter
  local pair src_sub dst_sub
  for pair in "agents:.agents" "scripts:scripts"; do
    src_sub="${KIT_HOME}/templates/core/${pair%%:*}"
    dst_sub="${pair##*:}"
    while IFS= read -r f; do
      rel="${f#"$src_sub"/}"
      dest="$ROOT/${dst_sub}/${rel}"
      if [ -f "$dest" ] && ! head -n 5 "$dest" | grep -q 'agent-kit-core:'; then
        CONFLICTS+=("${dst_sub}/${rel}")
      fi
    done < <(find "$src_sub" -type f | sort)
  done

  for adapter in "AGENTS.md" "CLAUDE.md" ".grok/rules/00-${SLUG}-rules.md" ".trae/rules/00-${SLUG}-rules.md"; do
    dest="$ROOT/$adapter"
    [ -f "$dest" ] || continue
    if grep -q '^## 关键红线摘要' "$dest"; then
      echo "refusing to overwrite adapter that contains copied red-lines: ${adapter}" >&2; exit 1
    fi
    if ! grep -q '\.agents/' "$dest"; then
      if [ "$MIGRATE_DOT_AGENT" -eq 1 ] && grep -q '\.agent/' "$dest"; then
        continue
      fi
      if [ "$ADOPT_AGENTS" -eq 1 ]; then
        CONFLICTS+=("$adapter")
      else
        echo "refusing to overwrite adapter that does not point at .agents/: ${adapter}" >&2
        echo "提示：若需备份原文件并接入 AgentKit，请加参数 --adopt-agents。" >&2
        exit 1
      fi
    fi
  done

  if [ "${#CONFLICTS[@]}" -gt 0 ] && [ "$ADOPT_AGENTS" -eq 0 ]; then
    echo "error: 检测到无 agent-kit-core 受控标记的同名文件，默认拒绝静默覆盖：" >&2
    printf '  - %s\n' "${CONFLICTS[@]}" >&2
    echo "说明：第三方子目录（如 .agents/rules/、.agents/workflows/、.agents/skills/*）将始终只读保留。" >&2
    echo "请确认后加参数重试：bash \"$0\" --root \"$ROOT\" --upgrade --adopt-agents" >&2
    exit 1
  fi
}

backup_conflicts() {
  if [ "${#CONFLICTS[@]}" -eq 0 ]; then
    return 0
  fi
  local rel dst
  for rel in "${CONFLICTS[@]}"; do
    dst="$ROOT/.agents/.backup-${TS}/$rel"
    if [ "$DRY_RUN" -eq 1 ]; then
      echo "backup   plan   ${rel} -> .agents/.backup-${TS}/${rel}"
    else
      mkdir -p "$(dirname "$dst")"
      cp -p "$ROOT/$rel" "$dst"
      echo "backup   ok     ${rel} -> .agents/.backup-${TS}/${rel}"
    fi
  done
  if [ "$DRY_RUN" -eq 0 ]; then
    echo "note: 核对并合并旧规则后，请移出或删除 .agents/.backup-${TS}/，切勿误提交进 Git。"
  fi
}

migrate_dot_agent_if_needed() {
  [ "$REPO_STATE" = "legacy-dot-agent" ] || return 0
  if [ -f "$ROOT/.agent/verification.md" ]; then
    python3 "$HELPER" extract-verify-local "$ROOT/.agent/verification.md" > "$WORK_TMP/preserved-verify-local.md"
  fi
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "migrate  plan   .agent/ -> .agents/ (backup: .agent.bak.${TS})"
    return 0
  fi
  mkdir -p "$ROOT/.agents"
  local ov
  for ov in constraints.md architecture.md design.md; do
    if [ -f "$ROOT/.agent/$ov" ] && [ ! -f "$ROOT/.agents/$ov" ]; then
      cp -p "$ROOT/.agent/$ov" "$ROOT/.agents/$ov"
      echo "migrate  copy   .agent/${ov} -> .agents/${ov}"
    fi
  done
  if [ -d "$ROOT/.agent/skills" ]; then
    python3 "$HELPER" copy-missing-tree "$ROOT/.agent/skills" "$ROOT/.agents/skills"
    echo "migrate  copy   .agent/skills/ -> .agents/skills/"
  fi
  mv "$ROOT/.agent" "$ROOT/.agent.bak.${TS}"
  echo "migrate  ok     .agent/ -> .agent.bak.${TS}"
  echo "note: 核对迁移无误后，请移出或删除 .agent.bak.${TS}/，切勿误提交进 Git。"
}

prepare_stack_and_overlay_source() {
  STACK_JSON="$(python3 "$HELPER" detect-stack "$ROOT")"
  HAS_CODE="$(python3 -c 'import json,sys; print("1" if json.loads(sys.argv[1])["has_code"] else "0")' "$STACK_JSON")"
  local has_overlay=0
  if [ -f "$ROOT/.agents/constraints.md" ] || [ -f "$ROOT/.agents/architecture.md" ] || [ -f "$ROOT/.agents/design.md" ] || \
     [ -f "$ROOT/.agent/constraints.md" ] || [ -f "$ROOT/.agent/architecture.md" ] || [ -f "$ROOT/.agent/design.md" ]; then
    has_overlay=1
  fi
  if [ "$has_overlay" -eq 1 ]; then
    MODE="existing"
  elif [ "$HAS_CODE" = "1" ]; then
    MODE="existing-code"
  elif [ "$REPO_STATE" != "no-agents" ] || [ -f "$ROOT/AGENTS.md" ]; then
    MODE="existing"
  else
    MODE="empty"
  fi
  OVERLAY_SRC="$KIT_HOME/templates/overlay/agents"
  if [ "$PROFILE" != "auto" ]; then
    OVERLAY_SRC="$KIT_HOME/templates/overlay/profiles/$PROFILE"
  fi
  if [ "$DETECT_STACK" -eq 1 ] || { [ "$DETECT_STACK" -eq -1 ] && [ "$MODE" = "existing-code" ] && [ "$PROFILE" = "auto" ]; }; then
    python3 "$HELPER" print-stack "$STACK_JSON"
    if [ "$PROFILE" = "auto" ]; then
      python3 "$HELPER" render-detected-overlay "$STACK_JSON" "$NAME" "$WORK_TMP/detected-overlay"
      OVERLAY_SRC="$WORK_TMP/detected-overlay"
    fi
  fi
}

write_verification_md() {
  local src="$1" dest="$2"
  if [ "$DRY_RUN" -eq 1 ]; then
    local note=""
    if [ -s "$WORK_TMP/preserved-verify-local.md" ]; then
      note=" (preserve §1.1)"
    fi
    printf '%-8s plan   %s%s\n' "core" "${dest#"$ROOT"/}" "$note"
    return
  fi
  subst "$src" "$WORK_TMP/verify-rendered.md"
  local marker
  marker="$(cat "$WORK_TMP/preserved-verify-local.md")"
  if [ "$marker" = "__EXTRACT_FAILED__" ] && [ -f "$dest" ]; then
    cp -p "$dest" "${dest}.bak.${TS}"
    echo "warn: 无法解析旧 verification.md §1.1，已备份至 ${dest#"$ROOT"/}.bak.${TS}" >&2
    cp "$WORK_TMP/verify-rendered.md" "$dest"
    echo "core     write  .agents/verification.md (old backed up)"
  elif [ -s "$WORK_TMP/preserved-verify-local.md" ]; then
    python3 "$HELPER" splice-verify-local "$WORK_TMP/verify-rendered.md" "$WORK_TMP/preserved-verify-local.md" "$dest"
    echo "core     write  .agents/verification.md (preserved §1.1)"
  elif [ -f "$OVERLAY_SRC/verification-local.md" ]; then
    python3 "$HELPER" splice-verify-local "$WORK_TMP/verify-rendered.md" "$OVERLAY_SRC/verification-local.md" "$dest"
    echo "core     write  .agents/verification.md (seeded §1.1)"
  else
    cp "$WORK_TMP/verify-rendered.md" "$dest"
    echo "core     write  .agents/verification.md"
  fi
}

install_core_tree() {
  [ -f "$WORK_TMP/preserved-verify-local.md" ] || {
    if [ -f "$ROOT/.agents/verification.md" ]; then
      python3 "$HELPER" extract-verify-local "$ROOT/.agents/verification.md" > "$WORK_TMP/preserved-verify-local.md"
    else
      : > "$WORK_TMP/preserved-verify-local.md"
    fi
  }
  local src="$KIT_HOME/templates/core" f rel dest
  while IFS= read -r f; do
    rel="${f#"$src"/}"
    case "$rel" in
      agents/*) dest="$ROOT/.agents/${rel#agents/}" ;;
      scripts/*) dest="$ROOT/scripts/${rel#scripts/}" ;;
      docs/*) dest="$ROOT/docs/${rel#docs/}" ;;
      *) dest="$ROOT/$rel" ;;
    esac
    if [ "$rel" = "agents/verification.md" ]; then
      if should_write_core "$dest"; then
        write_verification_md "$f" "$dest"
      else
        echo "core     skip   .agents/verification.md"
      fi
    else
      emit_render "core" "$f" "$dest" "$FORCE_CORE"
    fi
  done < <(find "$src" -type f | sort)
}

install_overlay_tree() {
  local ov src f rel
  for ov in architecture.md constraints.md design.md; do
    src="$OVERLAY_SRC/$ov"
    [ -f "$src" ] || src="$KIT_HOME/templates/overlay/agents/$ov"
    emit_render "overlay" "$src" "$ROOT/.agents/$ov" 0
  done
  while IFS= read -r f; do
    rel="${f#"$KIT_HOME/templates/overlay/docs"/}"
    emit_render "overlay" "$f" "$ROOT/docs/$rel" 0
  done < <(find "$KIT_HOME/templates/overlay/docs" -type f | sort)
}

install_adapters_and_optional() {
  emit_render "adapter" "$KIT_HOME/templates/adapters/AGENTS.md" "$ROOT/AGENTS.md" "$FORCE_CORE"
  emit_render "adapter" "$KIT_HOME/templates/adapters/CLAUDE.md" "$ROOT/CLAUDE.md" "$FORCE_CORE"
  emit_render "adapter" "$KIT_HOME/templates/adapters/grok-rules.md" "$ROOT/.grok/rules/00-${SLUG}-rules.md" "$FORCE_CORE"
  emit_render "adapter" "$KIT_HOME/templates/adapters/trae-rules.md" "$ROOT/.trae/rules/00-${SLUG}-rules.md" "$FORCE_CORE"

  if [ "$UPGRADE" -eq 1 ]; then
    if [ -f "$ROOT/.github/workflows/agent-docs.yml" ]; then WITH_CI=1; fi
    if [ -f "$ROOT/.agents/skills/code-review/SKILL.md" ]; then WITH_REVIEW=1; fi
  fi

  local grok_cfg="$ROOT/.grok/config.toml"
  if [ "$WITH_MCP" -eq 1 ]; then
    emit_render "optional" "$KIT_HOME/templates/optional/mcp.json" "$ROOT/.mcp.json" 1
    emit_render "optional" "$KIT_HOME/templates/optional/grok.config.toml" "$grok_cfg" 1 " (mcp)"
  elif [ -f "$grok_cfg" ] && grep -q '\[mcp_servers' "$grok_cfg"; then
    if [ "$MIGRATE_DOT_AGENT" -eq 1 ] && grep -q '\.agent/skills' "$grok_cfg"; then
      if [ "$DRY_RUN" -eq 1 ]; then
        echo "optional plan   .grok/config.toml (migrate .agent/skills -> .agents/skills)"
      else
        python3 -c 'import sys; p=sys.argv[1]; s=open(p,encoding="utf-8").read().replace(".agent/skills",".agents/skills"); open(p,"w",encoding="utf-8").write(s)' "$grok_cfg"
        echo "optional write  .grok/config.toml (migrated .agent/skills -> .agents/skills)"
      fi
    else
      echo "optional skip   .grok/config.toml (custom mcp_servers preserved)"
      if grep -q '\.agent/skills' "$grok_cfg"; then
        echo "warn: .grok/config.toml 仍引用旧路径 .agent/skills，请手动改为 .agents/skills。" >&2
      fi
    fi
  else
    emit_render "optional" "$KIT_HOME/templates/optional/grok.skills.toml" "$grok_cfg" "$FORCE_CORE"
  fi

  if [ "$WITH_CI" -eq 1 ]; then
    emit_render "optional" "$KIT_HOME/templates/optional/agent-docs.yml" "$ROOT/.github/workflows/agent-docs.yml" "$FORCE_CORE"
  fi

  if [ "$WITH_REVIEW" -eq 1 ]; then
    local f rel src="$KIT_HOME/templates/optional/skills/code-review"
    while IFS= read -r f; do
      rel="${f#"$src"/}"
      emit_render "optional" "$f" "$ROOT/.agents/skills/code-review/$rel" "$FORCE_CORE"
    done < <(find "$src" -type f | sort)
  fi
}

parse_args "$@"
validate_args
detect_repo_state
check_unmarked_conflicts
prepare_stack_and_overlay_source

echo "agent-kit ${KIT_VERSION} -> ${ROOT}  name=${NAME} slug=${SLUG}  mode=${MODE} state=${REPO_STATE} profile=${PROFILE}"
if [ -n "$OLD_VERSION" ]; then echo "version transition: ${OLD_VERSION} -> ${KIT_VERSION}"; fi
migrate_dot_agent_if_needed
backup_conflicts
install_core_tree
install_overlay_tree
install_adapters_and_optional
if [ "$DRY_RUN" -eq 1 ]; then echo "dry-run ok (no files modified)"; exit 0; fi
echo "running ${ROOT}/scripts/verify-agent.sh"
bash "$ROOT/scripts/verify-agent.sh"
if [ "$UPGRADE" -eq 1 ]; then echo "upgrade ok"; else echo "install ok"; fi

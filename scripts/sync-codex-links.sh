#!/usr/bin/env bash

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: sync-codex-links.sh [--dry-run | --check]

Creates or refreshes symlinks from this repository into ~/.codex:
- config/codex-global-instructions.md -> ~/.codex/AGENTS.md
- skills/<name> -> ~/.codex/skills/<name>
- agents/<name>.md -> ~/.codex/agents/<name>.md

Existing conflicting files or directories are moved into a timestamped backup
directory inside ~/.codex/backups/ before links are created.

Options:
  --dry-run   Print planned actions without changing anything
  --check     Check repository-managed symlinks without changing anything
  -h, --help  Show this help
EOF
}

DRY_RUN=0
CHECK_ONLY=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --check)
      CHECK_ONLY=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ $DRY_RUN -eq 1 && $CHECK_ONLY -eq 1 ]]; then
  echo "--dry-run and --check cannot be used together." >&2
  exit 2
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd -P)"
CODEX_ROOT="${CODEX_HOME:-$HOME/.codex}"
SKILLS_SRC="$REPO_ROOT/skills"
AGENTS_SRC="$REPO_ROOT/agents"
GLOBAL_INSTRUCTIONS_SRC="$REPO_ROOT/config/codex-global-instructions.md"

timestamp="$(date +%Y%m%d-%H%M%S)"
BACKUP_ROOT="$CODEX_ROOT/backups/sync-codex-links-$timestamp"
BACKUP_CREATED=0

log() {
  printf '%s\n' "$*"
}

run() {
  if [[ $DRY_RUN -eq 1 ]]; then
    log "[dry-run] $*"
  else
    "$@"
  fi
}

ensure_dir() {
  local path="$1"
  if [[ ! -d "$path" ]]; then
    run mkdir -p "$path"
  fi
}

ensure_backup_root() {
  if [[ $BACKUP_CREATED -eq 0 ]]; then
    ensure_dir "$BACKUP_ROOT"
    BACKUP_CREATED=1
  fi
}

backup_path_for() {
  local target="$1"
  local rel="${target#/}"
  printf '%s/%s\n' "$BACKUP_ROOT" "$rel"
}

backup_existing() {
  local target="$1"
  local backup_path
  backup_path="$(backup_path_for "$target")"
  ensure_backup_root
  ensure_dir "$(dirname "$backup_path")"
  log "Backing up existing path: $target -> $backup_path"
  run mv "$target" "$backup_path"
}

link_points_into_repo() {
  local target="$1"
  local resolved=""

  if [[ ! -L "$target" ]]; then
    return 1
  fi

  resolved="$(readlink "$target" || true)"
  [[ "$resolved" == "$REPO_ROOT" || "$resolved" == "$REPO_ROOT/"* ]]
}

remove_stale_repo_links() {
  local dir="$1"

  [[ -d "$dir" ]] || return 0

  while IFS= read -r link_path; do
    [[ -n "$link_path" ]] || continue
    if link_points_into_repo "$link_path" && [[ ! -e "$link_path" ]]; then
      log "Removing stale repo-managed symlink: $link_path"
      run rm "$link_path"
    fi
  done < <(find "$dir" -maxdepth 1 -mindepth 1 -type l | sort)
}

CHECK_FAILURES=0

record_check_failure() {
  CHECK_FAILURES=$((CHECK_FAILURES + 1))
}

check_one() {
  local src="$1"
  local dst="$2"
  local current_target=""

  if [[ ! -e "$src" ]]; then
    log "MISSING_SOURCE $src"
    record_check_failure
    return
  fi

  if [[ ! -e "$dst" && ! -L "$dst" ]]; then
    log "MISSING $dst -> $src"
    record_check_failure
    return
  fi

  if [[ ! -L "$dst" ]]; then
    log "NOT_A_SYMLINK $dst"
    record_check_failure
    return
  fi

  current_target="$(readlink "$dst" || true)"
  if [[ "$current_target" != "$src" ]]; then
    log "WRONG_TARGET $dst -> $current_target (expected $src)"
    record_check_failure
    return
  fi

  log "OK $dst -> $src"
}

check_stale_repo_links() {
  local dir="$1"

  [[ -d "$dir" ]] || return 0

  while IFS= read -r link_path; do
    [[ -n "$link_path" ]] || continue
    if link_points_into_repo "$link_path" && [[ ! -e "$link_path" ]]; then
      log "STALE $link_path -> $(readlink "$link_path" || true)"
      record_check_failure
    fi
  done < <(find "$dir" -maxdepth 1 -mindepth 1 -type l | sort)
}

check_links() {
  check_one "$GLOBAL_INSTRUCTIONS_SRC" "$CODEX_ROOT/AGENTS.md"

  while IFS= read -r skill_dir; do
    [[ -n "$skill_dir" ]] || continue
    check_one "$skill_dir" "$CODEX_ROOT/skills/$(basename "$skill_dir")"
  done < <(find "$SKILLS_SRC" -mindepth 1 -maxdepth 1 -type d | sort)

  while IFS= read -r agent_file; do
    [[ -n "$agent_file" ]] || continue
    check_one "$agent_file" "$CODEX_ROOT/agents/$(basename "$agent_file")"
  done < <(find "$AGENTS_SRC" -mindepth 1 -maxdepth 1 -type f -name '*.md' | sort)

  check_stale_repo_links "$CODEX_ROOT/skills"
  check_stale_repo_links "$CODEX_ROOT/agents"

  if [[ $CHECK_FAILURES -gt 0 ]]; then
    log "Check failed: $CHECK_FAILURES symlink issue(s) found."
    return 1
  fi

  log "All repository-managed symlinks are correct."
}

link_one() {
  local src="$1"
  local dst="$2"
  local current_target=""

  if [[ ! -e "$src" ]]; then
    echo "Source does not exist: $src" >&2
    exit 1
  fi

  ensure_dir "$(dirname "$dst")"

  if [[ -L "$dst" ]]; then
    current_target="$(readlink "$dst" || true)"
    if [[ "$current_target" == "$src" ]]; then
      log "Already linked: $dst -> $src"
      return
    fi
    backup_existing "$dst"
  elif [[ -e "$dst" ]]; then
    backup_existing "$dst"
  fi

  log "Linking: $dst -> $src"
  run ln -s "$src" "$dst"
}

main() {
  if [[ $CHECK_ONLY -eq 1 ]]; then
    check_links
    return
  fi

  ensure_dir "$CODEX_ROOT"
  ensure_dir "$CODEX_ROOT/skills"
  ensure_dir "$CODEX_ROOT/agents"

  remove_stale_repo_links "$CODEX_ROOT/skills"
  remove_stale_repo_links "$CODEX_ROOT/agents"

  link_one "$GLOBAL_INSTRUCTIONS_SRC" "$CODEX_ROOT/AGENTS.md"

  while IFS= read -r skill_dir; do
    [[ -n "$skill_dir" ]] || continue
    link_one "$skill_dir" "$CODEX_ROOT/skills/$(basename "$skill_dir")"
  done < <(find "$SKILLS_SRC" -mindepth 1 -maxdepth 1 -type d | sort)

  while IFS= read -r agent_file; do
    [[ -n "$agent_file" ]] || continue
    link_one "$agent_file" "$CODEX_ROOT/agents/$(basename "$agent_file")"
  done < <(find "$AGENTS_SRC" -mindepth 1 -maxdepth 1 -type f -name '*.md' | sort)

  if [[ $DRY_RUN -eq 1 ]]; then
    log "Dry run complete."
  else
    log "Symlink sync complete."
    if [[ $BACKUP_CREATED -eq 1 ]]; then
      log "Backups saved under: $BACKUP_ROOT"
    fi
    log "Restart Codex or open a new chat to ensure new skills and agents are picked up."
  fi
}

main

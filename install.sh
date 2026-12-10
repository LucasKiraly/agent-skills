#!/usr/bin/env bash
set -euo pipefail

REPO_OWNER="LucasKiraly"
REPO_NAME="agent-toolkit"
REPO_BRANCH="main"

AGENT=""
AGENT_IDS=("antigravity" "copilot")
AGENT_LABELS=("Antigravity" "GitHub Copilot")
SOURCE_DIR=""
TMP_DIR=""
CURSOR_HIDDEN=0
STTY_SAVED=""

ITEM_TYPES=()
ITEM_NAMES=()
ITEM_PATHS=()
ITEM_DESCS=()
ITEM_SELECTED=()

FM_TRIGGER=""
FM_GLOBS=""
FM_DESCRIPTION=""

usage() {
  echo "Usage: install.sh" >&2
}

cleanup() {
  if [ "$CURSOR_HIDDEN" -eq 1 ]; then
    printf '\033[?25h' > /dev/tty 2>/dev/null || true
    CURSOR_HIDDEN=0
  fi
  if [ -n "$STTY_SAVED" ]; then
    stty "$STTY_SAVED" < /dev/tty 2>/dev/null || true
    STTY_SAVED=""
  fi
  if [ -n "$TMP_DIR" ] && [ -d "$TMP_DIR" ]; then
    rm -rf "$TMP_DIR"
  fi
}

trap cleanup EXIT INT TERM

parse_args() {
  if [ "$#" -gt 0 ]; then
    echo "Error: Unknown argument: $1" >&2
    usage
    exit 1
  fi
}

resolve_source_dir() {
  local script_ref="${BASH_SOURCE[0]:-}"
  if [ -n "$script_ref" ] && [ -e "$script_ref" ]; then
    local script_dir
    script_dir="$(cd "$(dirname "$script_ref")" && pwd)"
    if [ -d "$script_dir/rules" ] || [ -d "$script_dir/skills" ]; then
      SOURCE_DIR="$script_dir"
      return 0
    fi
  fi

  if ! command -v curl >/dev/null 2>&1; then
    echo "Error: curl is required for remote installation." >&2
    exit 1
  fi
  if ! command -v tar >/dev/null 2>&1; then
    echo "Error: tar is required for remote installation." >&2
    exit 1
  fi

  TMP_DIR="$(mktemp -d)"
  local archive_url="https://github.com/${REPO_OWNER}/${REPO_NAME}/archive/refs/heads/${REPO_BRANCH}.tar.gz"
  curl -fsSL "$archive_url" | tar -xz -C "$TMP_DIR"

  if [ -d "$TMP_DIR/${REPO_NAME}-${REPO_BRANCH}" ]; then
    SOURCE_DIR="$TMP_DIR/${REPO_NAME}-${REPO_BRANCH}"
  else
    local entry
    for entry in "$TMP_DIR"/*; do
      if [ -d "$entry" ]; then
        SOURCE_DIR="$entry"
        break
      fi
    done
  fi

  if [ -z "$SOURCE_DIR" ] || [ ! -d "$SOURCE_DIR" ]; then
    echo "Error: Failed to locate downloaded repository contents." >&2
    exit 1
  fi
}

trim_ws() {
  local s="$1"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  printf '%s' "$s"
}

strip_matching_quotes() {
  local s="$1"
  local len="${#s}"
  if [ "$len" -ge 2 ]; then
    local first="${s:0:1}"
    local last="${s:$((len - 1)):1}"
    if { [ "$first" = '"' ] && [ "$last" = '"' ]; } || { [ "$first" = "'" ] && [ "$last" = "'" ]; }; then
      s="${s:1:$((len - 2))}"
    fi
  fi
  printf '%s' "$s"
}

yaml_escape() {
  local s="$1"
  s="${s//\\/\\\\}"
  s="${s//\"/\\\"}"
  printf '%s' "$s"
}

# Parses YAML frontmatter from $1 into FM_TRIGGER, FM_GLOBS, FM_DESCRIPTION.
# If $2 is "print_body", writes all lines after the closing --- to stdout.
parse_rule_frontmatter() {
  local file="$1"
  local mode="${2:-metadata}"
  FM_TRIGGER=""
  FM_GLOBS=""
  FM_DESCRIPTION=""

  local in_fm=0
  local done_fm=0
  local line_num=0
  local multiline_key=""
  local multiline_buf=""
  local line

  while IFS= read -r line || [ -n "$line" ]; do
    line="${line%$'\r'}"
    line_num=$((line_num + 1))

    if [ "$done_fm" -eq 1 ]; then
      if [ "$mode" = "print_body" ]; then
        printf '%s\n' "$line"
      fi
      continue
    fi

    if [ "$line_num" -eq 1 ]; then
      if [ "$line" = "---" ]; then
        in_fm=1
        continue
      else
        done_fm=1
        if [ "$mode" = "print_body" ]; then
          printf '%s\n' "$line"
        fi
        continue
      fi
    fi

    if [ "$in_fm" -eq 1 ]; then
      if [ "$line" = "---" ]; then
        if [ "$multiline_key" = "description" ]; then
          FM_DESCRIPTION="$(trim_ws "$multiline_buf")"
        fi
        in_fm=0
        done_fm=1
        continue
      fi

      if [ -n "$multiline_key" ]; then
        case "$line" in
          [[:space:]]*)
            local trimmed_cont
            trimmed_cont="$(trim_ws "$line")"
            if [ -n "$trimmed_cont" ]; then
              if [ -n "$multiline_buf" ]; then
                multiline_buf="${multiline_buf} ${trimmed_cont}"
              else
                multiline_buf="$trimmed_cont"
              fi
            fi
            continue
            ;;
          *)
            if [ "$multiline_key" = "description" ]; then
              FM_DESCRIPTION="$(trim_ws "$multiline_buf")"
            fi
            multiline_key=""
            multiline_buf=""
            ;;
        esac
      fi

      case "$line" in
        trigger:*)
          FM_TRIGGER="$(strip_matching_quotes "$(trim_ws "${line#trigger:}")")"
          ;;
        globs:*)
          FM_GLOBS="$(strip_matching_quotes "$(trim_ws "${line#globs:}")")"
          ;;
        description:*)
          local raw_desc
          raw_desc="$(trim_ws "${line#description:}")"
          case "$raw_desc" in
            ">"|">-"|"|"|"|-")
              multiline_key="description"
              multiline_buf=""
              ;;
            *)
              FM_DESCRIPTION="$(strip_matching_quotes "$raw_desc")"
              ;;
          esac
          ;;
      esac
    fi
  done < "$file"
}

discover_items() {
  local f base name

  if [ -d "$SOURCE_DIR/rules" ]; then
    for f in "$SOURCE_DIR"/rules/*.md; do
      [ -f "$f" ] || continue
      base="$(basename "$f")"
      name="${base%.md}"
      parse_rule_frontmatter "$f" "metadata"
      ITEM_TYPES+=("rule")
      ITEM_NAMES+=("$name")
      ITEM_PATHS+=("$f")
      ITEM_DESCS+=("$FM_DESCRIPTION")
      ITEM_SELECTED+=(0)
    done
  fi

  if [ -d "$SOURCE_DIR/skills" ]; then
    for f in "$SOURCE_DIR"/skills/*/SKILL.md; do
      [ -f "$f" ] || continue
      name="$(basename "$(dirname "$f")")"
      parse_rule_frontmatter "$f" "metadata"
      ITEM_TYPES+=("skill")
      ITEM_NAMES+=("$name")
      ITEM_PATHS+=("$f")
      ITEM_DESCS+=("$FM_DESCRIPTION")
      ITEM_SELECTED+=(0)
    done
  fi

  if [ "${#ITEM_NAMES[@]}" -eq 0 ]; then
    echo "Error: No rules or skills found in $SOURCE_DIR." >&2
    exit 1
  fi
}

truncate_line() {
  local text="$1"
  local max_len="$2"
  if [ "$max_len" -le 0 ]; then
    printf ''
    return
  fi
  if [ "${#text}" -le "$max_len" ]; then
    printf '%s' "$text"
  elif [ "$max_len" -le 3 ]; then
    printf '%s' "${text:0:$max_len}"
  else
    printf '%s...' "${text:0:$((max_len - 3))}"
  fi
}

ensure_tty() {
  if [ ! -r /dev/tty ] || [ ! -w /dev/tty ] || ! stty -g < /dev/tty >/dev/null 2>&1; then
    echo "Error: Interactive terminal required." >&2
    exit 1
  fi
}

get_max_line_len() {
  local cols
  cols="$(tput cols < /dev/tty 2>/dev/null || echo 80)"
  if [ -z "$cols" ] || [ "$cols" -lt 20 ]; then
    cols=80
  fi
  printf '%d' "$((cols - 2))"
}

get_esc_timeout() {
  if [ "${BASH_VERSINFO[0]}" -lt 4 ]; then
    printf '1'
  else
    printf '0.05'
  fi
}

begin_tty_menu() {
  ensure_tty
  STTY_SAVED="$(stty -g < /dev/tty)"
  stty -echo < /dev/tty
  printf '\033[?25l' > /dev/tty
  CURSOR_HIDDEN=1
}

end_tty_menu() {
  if [ "$CURSOR_HIDDEN" -eq 1 ]; then
    printf '\033[?25h' > /dev/tty
    CURSOR_HIDDEN=0
  fi
  if [ -n "$STTY_SAVED" ]; then
    stty "$STTY_SAVED" < /dev/tty
    STTY_SAVED=""
  fi
}

render_agent_menu() {
  local cursor="$1"
  local prev_lines="$2"

  local max_len
  max_len="$(get_max_line_len)"

  local lines=()
  lines+=("$(truncate_line "Select target agent:" "$max_len")")
  lines+=("$(truncate_line "  (↑/↓ or j/k move, Enter confirm, q cancel)" "$max_len")")

  local total="${#AGENT_IDS[@]}"
  local i=0
  while [ "$i" -lt "$total" ]; do
    local pointer=" "
    if [ "$i" -eq "$cursor" ]; then
      pointer=">"
    fi
    local row="  ${pointer} ${AGENT_LABELS[$i]} (${AGENT_IDS[$i]})"
    lines+=("$(truncate_line "$row" "$max_len")")
    i=$((i + 1))
  done

  if [ "$prev_lines" -gt 0 ]; then
    printf '\033[%dA' "$prev_lines" > /dev/tty
  fi

  local line
  for line in "${lines[@]}"; do
    printf '\033[2K%s\n' "$line" > /dev/tty
  done

  RENDERED_LINES="${#lines[@]}"
}

select_agent() {
  begin_tty_menu

  local esc_timeout
  esc_timeout="$(get_esc_timeout)"

  local total="${#AGENT_IDS[@]}"
  local cursor=0
  RENDERED_LINES=0

  render_agent_menu "$cursor" "$RENDERED_LINES"

  local key seq1 seq2
  while true; do
    key=""
    IFS= read -rsn1 key < /dev/tty || true

    if [ "$key" = $'\x1b' ]; then
      seq1=""
      seq2=""
      IFS= read -rsn1 -t "$esc_timeout" seq1 < /dev/tty || true
      IFS= read -rsn1 -t "$esc_timeout" seq2 < /dev/tty || true
      if [ "$seq1" = "[" ] || [ "$seq1" = "O" ]; then
        case "$seq2" in
          A)
            cursor=$(( (cursor - 1 + total) % total ))
            ;;
          B)
            cursor=$(( (cursor + 1) % total ))
            ;;
        esac
      fi
    elif [ "$key" = "k" ] || [ "$key" = "K" ]; then
      cursor=$(( (cursor - 1 + total) % total ))
    elif [ "$key" = "j" ] || [ "$key" = "J" ]; then
      cursor=$(( (cursor + 1) % total ))
    elif [ "$key" = "q" ] || [ "$key" = "Q" ]; then
      end_tty_menu
      echo "Installation cancelled."
      exit 0
    elif [ "$key" = "" ]; then
      AGENT="${AGENT_IDS[$cursor]}"
      break
    fi

    render_agent_menu "$cursor" "$RENDERED_LINES"
  done

  if [ "$RENDERED_LINES" -gt 0 ]; then
    printf '\033[%dA\033[J' "$RENDERED_LINES" > /dev/tty
  fi

  end_tty_menu
}

render_menu() {
  local cursor="$1"
  local status_msg="$2"
  local prev_lines="$3"

  local max_len
  max_len="$(get_max_line_len)"

  local lines=()
  lines+=("$(truncate_line "Select items to install for ${AGENT}:" "$max_len")")
  lines+=("$(truncate_line "  (↑/↓ or j/k move, Space toggle, a toggle all, Enter confirm, q cancel)" "$max_len")")

  local has_rules=0
  local has_skills=0
  local i=0
  local total="${#ITEM_NAMES[@]}"
  while [ "$i" -lt "$total" ]; do
    if [ "${ITEM_TYPES[$i]}" = "rule" ]; then
      has_rules=1
    else
      has_skills=1
    fi
    i=$((i + 1))
  done

  if [ "$has_rules" -eq 1 ]; then
    lines+=("$(truncate_line "Rules:" "$max_len")")
    i=0
    while [ "$i" -lt "$total" ]; do
      if [ "${ITEM_TYPES[$i]}" = "rule" ]; then
        local pointer=" "
        local mark="[ ]"
        if [ "$i" -eq "$cursor" ]; then
          pointer=">"
        fi
        if [ "${ITEM_SELECTED[$i]}" -eq 1 ]; then
          mark="[x]"
        fi
        local row="  ${pointer} ${mark} ${ITEM_NAMES[$i]}"
        if [ -n "${ITEM_DESCS[$i]}" ]; then
          row="${row} - ${ITEM_DESCS[$i]}"
        fi
        lines+=("$(truncate_line "$row" "$max_len")")
      fi
      i=$((i + 1))
    done
  fi

  if [ "$has_skills" -eq 1 ]; then
    lines+=("$(truncate_line "Skills:" "$max_len")")
    i=0
    while [ "$i" -lt "$total" ]; do
      if [ "${ITEM_TYPES[$i]}" = "skill" ]; then
        local pointer=" "
        local mark="[ ]"
        if [ "$i" -eq "$cursor" ]; then
          pointer=">"
        fi
        if [ "${ITEM_SELECTED[$i]}" -eq 1 ]; then
          mark="[x]"
        fi
        local row="  ${pointer} ${mark} ${ITEM_NAMES[$i]}"
        if [ -n "${ITEM_DESCS[$i]}" ]; then
          row="${row} - ${ITEM_DESCS[$i]}"
        fi
        lines+=("$(truncate_line "$row" "$max_len")")
      fi
      i=$((i + 1))
    done
  fi

  if [ -n "$status_msg" ]; then
    lines+=("$(truncate_line "$status_msg" "$max_len")")
  else
    lines+=("")
  fi

  if [ "$prev_lines" -gt 0 ]; then
    printf '\033[%dA' "$prev_lines" > /dev/tty
  fi

  local line
  for line in "${lines[@]}"; do
    printf '\033[2K%s\n' "$line" > /dev/tty
  done

  RENDERED_LINES="${#lines[@]}"
}

run_menu() {
  begin_tty_menu

  local esc_timeout
  esc_timeout="$(get_esc_timeout)"

  local total="${#ITEM_NAMES[@]}"
  local cursor=0
  local status_msg=""
  RENDERED_LINES=0

  render_menu "$cursor" "$status_msg" "$RENDERED_LINES"

  local key seq1 seq2
  while true; do
    key=""
    IFS= read -rsn1 key < /dev/tty || true
    status_msg=""

    if [ "$key" = $'\x1b' ]; then
      seq1=""
      seq2=""
      IFS= read -rsn1 -t "$esc_timeout" seq1 < /dev/tty || true
      IFS= read -rsn1 -t "$esc_timeout" seq2 < /dev/tty || true
      if [ "$seq1" = "[" ] || [ "$seq1" = "O" ]; then
        case "$seq2" in
          A)
            cursor=$(( (cursor - 1 + total) % total ))
            ;;
          B)
            cursor=$(( (cursor + 1) % total ))
            ;;
        esac
      fi
    elif [ "$key" = "k" ] || [ "$key" = "K" ]; then
      cursor=$(( (cursor - 1 + total) % total ))
    elif [ "$key" = "j" ] || [ "$key" = "J" ]; then
      cursor=$(( (cursor + 1) % total ))
    elif [ "$key" = " " ]; then
      if [ "${ITEM_SELECTED[$cursor]}" -eq 1 ]; then
        ITEM_SELECTED[$cursor]=0
      else
        ITEM_SELECTED[$cursor]=1
      fi
    elif [ "$key" = "a" ] || [ "$key" = "A" ]; then
      local all_selected=1
      local i=0
      while [ "$i" -lt "$total" ]; do
        if [ "${ITEM_SELECTED[$i]}" -eq 0 ]; then
          all_selected=0
          break
        fi
        i=$((i + 1))
      done
      local target_val=1
      if [ "$all_selected" -eq 1 ]; then
        target_val=0
      fi
      i=0
      while [ "$i" -lt "$total" ]; do
        ITEM_SELECTED[$i]="$target_val"
        i=$((i + 1))
      done
    elif [ "$key" = "q" ] || [ "$key" = "Q" ]; then
      end_tty_menu
      echo "Installation cancelled."
      exit 0
    elif [ "$key" = "" ]; then
      local any_selected=0
      local i=0
      while [ "$i" -lt "$total" ]; do
        if [ "${ITEM_SELECTED[$i]}" -eq 1 ]; then
          any_selected=1
          break
        fi
        i=$((i + 1))
      done
      if [ "$any_selected" -eq 1 ]; then
        break
      fi
      status_msg="Select at least one item (Space) or press q to cancel."
    fi

    render_menu "$cursor" "$status_msg" "$RENDERED_LINES"
  done

  end_tty_menu
}

install_rule_antigravity() {
  local name="$1"
  local src_path="$2"
  local dest=".agents/rules/${name}.md"
  mkdir -p ".agents/rules"
  cp "$src_path" "$dest"
  echo "Installed $dest"
}

install_rule_copilot() {
  local name="$1"
  local src_path="$2"
  local dest=".github/instructions/${name}.instructions.md"
  mkdir -p ".github/instructions"

  parse_rule_frontmatter "$src_path" "metadata"

  {
    printf '%s\n' "---"
    printf 'name: "%s"\n' "$(yaml_escape "$name")"
    if [ -n "$FM_DESCRIPTION" ]; then
      printf 'description: "%s"\n' "$(yaml_escape "$FM_DESCRIPTION")"
    fi
    case "$FM_TRIGGER" in
      glob)
        if [ -n "$FM_GLOBS" ]; then
          printf 'applyTo: "%s"\n' "$(yaml_escape "$FM_GLOBS")"
        fi
        ;;
      always_on)
        printf 'applyTo: "**"\n'
        ;;
    esac
    printf '%s\n' "---"
    parse_rule_frontmatter "$src_path" "print_body"
  } > "$dest"

  echo "Installed $dest"
}

install_skill() {
  local name="$1"
  local src_path="$2"
  local skill_src_dir
  skill_src_dir="$(dirname "$src_path")"

  local dest_root
  if [ "$AGENT" = "antigravity" ]; then
    dest_root=".agents/skills"
  else
    dest_root=".github/skills"
  fi

  local dest="${dest_root}/${name}"
  mkdir -p "$dest_root"
  rm -rf "$dest"
  cp -R "$skill_src_dir" "$dest"
  echo "Installed ${dest}/"
}

install_selected() {
  local total="${#ITEM_NAMES[@]}"
  local i=0
  while [ "$i" -lt "$total" ]; do
    if [ "${ITEM_SELECTED[$i]}" -eq 1 ]; then
      if [ "${ITEM_TYPES[$i]}" = "rule" ]; then
        if [ "$AGENT" = "antigravity" ]; then
          install_rule_antigravity "${ITEM_NAMES[$i]}" "${ITEM_PATHS[$i]}"
        else
          install_rule_copilot "${ITEM_NAMES[$i]}" "${ITEM_PATHS[$i]}"
        fi
      else
        install_skill "${ITEM_NAMES[$i]}" "${ITEM_PATHS[$i]}"
      fi
    fi
    i=$((i + 1))
  done
}

main() {
  parse_args "$@"
  select_agent
  resolve_source_dir
  discover_items
  run_menu
  install_selected
}

main "$@"

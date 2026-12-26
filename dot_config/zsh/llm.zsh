# Local-LLM shell helpers (Ollama on this Mac; nothing leaves the machine).
#   Alt-g  turn the description on the command line into a command (never runs it)
#   Alt-e  explain the command on the command line
# Ctrl-_ (undo) brings back what you typed before Alt-g.

: ${LLM_URL:=http://127.0.0.1:11434/api/chat}
: ${LLM_GEN_MODEL:=gemma4:12b}
: ${LLM_EXPLAIN_MODEL:=qwen3.8:27b}

_LLM_GEN_SYSTEM="You turn a request into ONE shell command for zsh on macOS.
Reply with the command only, on a single line: no explanation, no markdown, no backticks.

macOS uses BSD tools, not GNU. Remember:
- sed -i needs an empty suffix: sed -i '' 's/a/b/' file
- find has no -printf; du has no --max-depth (use du -d 1); ps has no --sort (BSD ps: -m sorts by memory, -r by CPU)
- date, stat, xargs, grep are BSD versions
Installed and preferred when simpler: fd, rg, eza, bat, jq, fzf, zstd, uv (for Python environments), Homebrew.
Never use sudo unless asked. Prefer safe forms (e.g. kill before kill -9)."

_LLM_EXPLAIN_SYSTEM="Explain the given shell command in at most 3 short lines for an experienced user. \
Say clearly if it deletes or overwrites anything. Plain text, no markdown."

# _llm_chat MODEL SYSTEM USER [MAX_TOKENS] -> answer on stdout
_llm_chat() {
  local body
  body=$(jq -n --arg m "$1" --arg s "$2" --arg u "$3" --argjson n "${4:-200}" \
    '{model:$m, stream:false, think:false, keep_alive:"10m",
      options:{temperature:0.1, num_predict:$n},
      messages:[{role:"system",content:$s},{role:"user",content:$u}]}') || return 1
  curl -sS --max-time 90 "$LLM_URL" -H 'Content-Type: application/json' -d "$body" 2>/dev/null \
    | jq -r '.message.content // empty' 2>/dev/null
}

_llm_generate() {
  [[ -z ${BUFFER// } ]] && { zle -M "Alt-g: type what you want first, e.g. 'find big files changed this week'"; return; }
  local request=$BUFFER out line
  zle -R "  … asking $LLM_GEN_MODEL"
  out=$(_llm_chat "$LLM_GEN_MODEL" "$_LLM_GEN_SYSTEM" "$request
(current directory: $PWD)")
  # first non-empty line that is not a code fence, without surrounding backticks
  for line in ${(f)out}; do
    [[ -z ${line// } || $line == '```'* ]] && continue
    out=${${line#\`}%\`}
    break
  done
  if [[ -z $out || $out == *'```'* ]]; then
    zle -M "Alt-g: no answer from $LLM_GEN_MODEL (is Ollama running? try: ollama ps)"
    return 1
  fi
  print -s -- "# $request"   # keep the description in history too
  BUFFER=$out
  CURSOR=${#BUFFER}
  zle -M "Alt-g ($LLM_GEN_MODEL): check it, then Enter. Ctrl-_ restores your text."
}

_llm_explain() {
  [[ -z ${BUFFER// } ]] && { zle -M "Alt-e: put a command on the line first"; return; }
  zle -R "  … asking $LLM_EXPLAIN_MODEL"
  local out
  out=$(_llm_chat "$LLM_EXPLAIN_MODEL" "$_LLM_EXPLAIN_SYSTEM" "$BUFFER" 220)
  if [[ -z $out ]]; then
    zle -M "Alt-e: no answer from $LLM_EXPLAIN_MODEL (is Ollama running? try: ollama ps)"
    return 1
  fi
  zle -M -- "$out"
}

zle -N _llm_generate
zle -N _llm_explain
bindkey '^[g' _llm_generate   # Alt-g (Esc then g also works)
bindkey '^[e' _llm_explain    # Alt-e

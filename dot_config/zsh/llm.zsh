# Local-LLM shell helpers, answered by Ollama on the Mac. Nothing leaves your machines:
# on a server the requests travel back to the Mac through the SSH connection
# (RemoteForward 11434 127.0.0.1:11434 in the Mac's ~/.ssh/config).
#   Alt-g  turn the description on the command line into a command (never runs it)
#   Alt-e  explain the command on the command line
# Ctrl-_ (undo) brings back what you typed before Alt-g.

: ${LLM_URL:=http://127.0.0.1:11434/api/chat}
: ${LLM_GEN_MODEL:=gemma4:12b}
: ${LLM_EXPLAIN_MODEL:=qwen3.8:27b}

if [[ $OSTYPE == darwin* ]]; then
  _LLM_GEN_SYSTEM="You turn a request into ONE shell command for zsh on macOS.
Reply with the command only, on a single line: no explanation, no markdown, no backticks.

macOS uses BSD tools, not GNU. Remember:
- sed -i needs an empty suffix: sed -i '' 's/a/b/' file
- find has no -printf; du has no --max-depth (use du -d 1); ps has no --sort (BSD ps: -m sorts by memory, -r by CPU)
- date, stat, xargs, grep are BSD versions
Installed and preferred when simpler: fd, rg, eza, bat, jq, fzf, zstd, uv (for Python environments), Homebrew.
Never use sudo unless asked. Prefer safe forms (e.g. kill before kill -9)."
  _LLM_OFFLINE="is Ollama running? try: ollama ps"
else
  _llm_distro=$(. /etc/os-release 2>/dev/null && print -r -- "$PRETTY_NAME")
  _LLM_GEN_SYSTEM="You turn a request into ONE shell command for zsh on a Linux server (${_llm_distro:-Linux}, $(uname -m)).
Reply with the command only, on a single line: no explanation, no markdown, no backticks.

The tools are the GNU versions (find -printf, du --max-depth, ps aux --sort, sed -i without a suffix, systemctl, journalctl).
Use the package manager that fits this distribution.
Installed in ~/.local/bin and preferred when simpler: fd, rg, eza, bat, jq, fzf.
Never use sudo unless asked: this is a server. Prefer safe forms (e.g. kill before kill -9)."
  _LLM_OFFLINE="no tunnel to the Mac: connect with ssh from the Mac (RemoteForward 11434), Mac awake"
  unset _llm_distro
fi

_LLM_EXPLAIN_SYSTEM="Explain the given shell command in at most 3 short lines for an experienced user. \
Say clearly if it deletes or overwrites anything. Plain text, no markdown."

# On a server, check the tunnel first (1 s) so a missing one fails fast instead of hanging.
_llm_reachable() {
  [[ $OSTYPE == darwin* ]] && return 0
  (( $+commands[jq] && $+commands[curl] )) || { _LLM_WHY="needs jq and curl"; return 1; }
  curl -s --max-time 1 -o /dev/null "${LLM_URL%/api/*}/api/version" || { _LLM_WHY=$_LLM_OFFLINE; return 1; }
}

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
  _llm_reachable || { zle -M "Alt-g: $_LLM_WHY"; return 1; }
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
    zle -M "Alt-g: no answer from $LLM_GEN_MODEL ($_LLM_OFFLINE)"
    return 1
  fi
  print -s -- "# $request"   # keep the description in history too
  BUFFER=$out
  CURSOR=${#BUFFER}
  zle -M "Alt-g ($LLM_GEN_MODEL): check it, then Enter. Ctrl-_ restores your text."
}

_llm_explain() {
  [[ -z ${BUFFER// } ]] && { zle -M "Alt-e: put a command on the line first"; return; }
  _llm_reachable || { zle -M "Alt-e: $_LLM_WHY"; return 1; }
  zle -R "  … asking $LLM_EXPLAIN_MODEL"
  local out
  out=$(_llm_chat "$LLM_EXPLAIN_MODEL" "$_LLM_EXPLAIN_SYSTEM" "$BUFFER" 220)
  if [[ -z $out ]]; then
    zle -M "Alt-e: no answer from $LLM_EXPLAIN_MODEL ($_LLM_OFFLINE)"
    return 1
  fi
  zle -M -- "$out"
}

zle -N _llm_generate
zle -N _llm_explain
bindkey '^[g' _llm_generate   # Alt-g (Esc then g also works)
bindkey '^[e' _llm_explain    # Alt-e

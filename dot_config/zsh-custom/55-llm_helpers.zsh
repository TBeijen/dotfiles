# One nono log file per session, so nono's warnings don't draw over the agent TUI.
# Lives outside every profile's write access (unlike ~/Library/Logs). Pruned after 7 days.
_nono_session_log() {
  local dir="${XDG_STATE_HOME:-$HOME/.local/state}/nono-logs"
  mkdir -p "$dir" && chmod 700 "$dir"
  find "$dir" -name '*.log' -mtime +7 -delete 2>/dev/null
  print -r -- "$dir/$1-$(date +%Y%m%dT%H%M%S)-$$.log"
}

# Deduplicated summary of the session log after the TUI exits; drops the file if nothing was logged.
_nono_log_summary() {
  local log=$1
  [[ -s $log ]] || { rm -f -- "$log"; return 0 }
  print -u2 -- "nono log: $log"
  sed -E 's/^[^ ]+ +[A-Z]+ +//' "$log" | cut -c1-100 | sort | uniq -c | sort -rn | head -n 8 >&2
}

sclaude() {
  local profile="${NONO_PROFILE:-claude-code-tb-sso}"
  local log="$(_nono_session_log claude)"
  # Lets herdr detect the agent behind nono's PTY. Harmless outside herdr.
  local -x HERDR_AGENT=claude
  local cmd=(fnox exec -- nono run --log-file "$log" --profile "$profile" --allow-cwd -- claude "$@")
  # Exporting the startup command as env var. In case we need to experiment or troubleshoot by adding flags,
  # we can get it via `! echo $SCLAUDE_CMD`
  #
  # Also outputing to stderr, which might be visible on launch or after TUI exits.
  echo "→ ${cmd[*]}" >&2
  export SCLAUDE_CMD="${cmd[*]}"
  "${cmd[@]}"
  local rc=$?
  _nono_log_summary "$log"
  return $rc
}

sopencode() {
  local profile="${NONO_PROFILE:-opencode-tb-device-code}"
  local port=4096   # must match network.open_port in opencode-tb.json
  local url="http://127.0.0.1:$port"
  local logdir="${XDG_STATE_HOME:-$HOME/.local/state}/sopencode"
  local log="$logdir/server.log"
  local profile_file="$logdir/server.profile"
  local nono_run=(fnox exec -- nono run --profile "$profile" --allow-cwd)
  local base=("${nono_run[@]}" --)


  # (temp) Nono debug logging
  # export RUST_LOG="nono_proxy::oauth_capture=debug,nono_proxy::tls_intercept=debug"

  if ! nc -z 127.0.0.1 $port 2>/dev/null; then
    # Start the shared sandboxed server. It picks a random password on each start and prints it to its log.
    mkdir -p "$logdir" && chmod 700 "$logdir"
    (umask 077; : > "$log")   # fresh, owner-only log per server start
    print -r -- "$profile" > "$profile_file"
    local server=("${base[@]}" opencode serve --port $port)
    echo "→ (server) ${server[*]}  [log: $log]" >&2
    nohup "${server[@]}" >>"$log" 2>&1 </dev/null &!
    local i
    for i in {1..50}; do
      grep -q 'server password' "$log" 2>/dev/null && break
      sleep 0.3
    done
  else
    # The server's profile is fixed when it starts; don't attach a TUI under a different profile.
    local running="$(cat "$profile_file" 2>/dev/null)"
    if [[ -n $running && $running != "$profile" ]]; then
      echo "opencode server is running with profile '$running', not '$profile'. Run sopencode-stop first." >&2
      return 1
    fi
  fi

  local pw="$(sed -n 's/.*server password \([^[:space:]]*\).*/\1/p' "$log" 2>/dev/null | tail -n1)"
  if [[ -z $pw ]]; then
    echo "no server password found in $log; if a server from an older run is still up, run sopencode-stop" >&2
    return 1
  fi

  # Exported rather than put on the command line, so it stays out of `ps`.
  local -x OPENCODE_PASSWORD="$pw"
  local -x HERDR_AGENT=opencode
  # The server's nono output already goes to server.log; this covers the TUI's nono.
  local tui_log="$(_nono_session_log opencode)"
  local cmd=("${nono_run[@]}" --log-file "$tui_log" -- opencode --server "$url" "$@")
  echo "→ ${cmd[*]}" >&2
  export SOPENCODE_CMD="${cmd[*]}"
  "${cmd[@]}"
  local rc=$?
  _nono_log_summary "$tui_log"
  return $rc
}

sopencode-stop() {
  # Stops the shared sandboxed server; its connection is dropped with it.
  lsof -tiTCP:4096 -sTCP:LISTEN | xargs -r kill
  rm -f "${XDG_STATE_HOME:-$HOME/.local/state}/sopencode/server.profile"
}
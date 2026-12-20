{
  pkgs,
  lib,
  ...
}:

let
  statuslineFilter = pkgs.writeText "claude-statusline.jq" ''
    def reset: "\u001b[0m";
    def dim(s): "\u001b[2m\(s)\(reset)";
    def color(p): if p >= 80 then "\u001b[31m" elif p >= 50 then "\u001b[33m" else "\u001b[32m" end;
    def pct(p): "\(color(p))\(p)%\(reset)";
    def tok(n):
      if n >= 1000000 then "\((n / 100000 | floor) / 10)M"
      elif n >= 1000 then "\(n / 1000 | floor)k"
      else "\(n)"
      end;
    def dur(s):
      if s <= 0 then "now"
      elif s < 3600 then "\(s / 60 | floor)m"
      elif s < 86400 then "\(s / 3600 | floor)h\((s % 3600) / 60 | floor)m"
      else "\(s / 86400 | floor)d\((s % 86400) / 3600 | floor)h"
      end;
    def limit(name; w):
      if w.used_percentage == null then empty
      else
        "\(name) \(pct(w.used_percentage | floor))"
        + (if w.resets_at == null then "" else " " + dim("↻ \(dur(w.resets_at - now | floor))") end)
      end;

    [
      "\u001b[1m\(.model.display_name)\(reset)",
      (.workspace.current_dir // .cwd | split("/") | last),
      (select($branch != "") | "\u001b[35m⎇ \($branch)\(reset)"),
      (.context_window
        | select(.used_percentage != null)
        | "ctx \(pct(.used_percentage | floor))"
          + (if .context_window_size == null then ""
             else " " + dim("\(tok(.total_input_tokens // 0))/\(tok(.context_window_size))") end)),
      limit("5h"; .rate_limits.five_hour // {}),
      limit("7d"; .rate_limits.seven_day // {})
    ]
    | join(dim(" │ "))
  '';

  statusline = pkgs.writeShellApplication {
    name = "claude-statusline";
    runtimeInputs = [
      pkgs.jq
      pkgs.git
    ];
    # jq can't shell out: resolve the branch here
    text = ''
      input=$(cat)
      dir=$(jq -r '.workspace.current_dir // .cwd // empty' <<<"$input")
      branch=""
      if [ -n "$dir" ]; then
        branch=$(git --no-optional-locks -C "$dir" symbolic-ref --short -q HEAD 2>/dev/null \
          || git --no-optional-locks -C "$dir" rev-parse --short HEAD 2>/dev/null \
          || true)
      fi
      exec jq -r --arg branch "$branch" -f ${statuslineFilter} <<<"$input"
    '';
  };
in
{
  home.packages = [
    pkgs.unstable.claude-code
    statusline
  ];

  # settings.json is written by Claude Code: merge keys instead of owning it
  home.activation.claudeSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    settings="$HOME/.claude/settings.json"
    run mkdir -p "$HOME/.claude"
    [ -f "$settings" ] || run sh -c 'echo "{}" > "$1"' _ "$settings"
    tmp=$(mktemp)
    ${lib.getExe pkgs.jq} --arg cmd "${lib.getExe statusline}" \
      '.statusLine = { type: "command", command: $cmd, refreshInterval: 60 }
       | .extraKnownMarketplaces.agents //= { source: { source: "github", repo: "andvarfolomeev/agents" } }
       | .enabledPlugins |= ((. // {}) | if has("agent-status@agents") then . else .["agent-status@agents"] = true end)' \
      "$settings" > "$tmp"
    run sh -c 'cat "$1" > "$2"' _ "$tmp" "$settings"
    rm -f "$tmp"
  '';
}

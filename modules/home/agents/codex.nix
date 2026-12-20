{ pkgs, lib, ... }:

{
  home.packages = [ pkgs.codex ];

  # only on the first run, so plugins removed by hand stay removed
  home.activation.codexPlugins = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    codex=${lib.getExe pkgs.codex}
    export PATH="${lib.makeBinPath [ pkgs.git ]}:$PATH"
    if ! $codex plugin marketplace list 2>/dev/null | grep -q '^agents '; then
      if run $codex plugin marketplace add andvarfolomeev/agents; then
        run $codex plugin add agent-status@agents ||
          warnEcho "codex: could not install agent-status@agents"
      else
        warnEcho "codex: could not add the andvarfolomeev/agents marketplace"
      fi
    fi
  '';
}

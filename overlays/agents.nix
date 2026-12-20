inputs: final: prev: {
  tmuxPlugins = prev.tmuxPlugins // {
    agent-status = prev.tmuxPlugins.mkTmuxPlugin {
      pluginName = "agent-status";
      version = inputs.agents.shortRev or "dirty";
      src = "${inputs.agents}/plugins/agent-status/tmux";
      rtpFilePath = "agent-status.tmux";
    };
  };
}

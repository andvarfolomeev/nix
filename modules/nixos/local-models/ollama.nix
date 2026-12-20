{ pkgs, ... }:

{
  services.ollama = {
    enable = true;
    package = pkgs.ollama-rocm;
    environmentVariables = {
      # default is 4k on 16GB VRAM, tool definitions don't fit
      OLLAMA_CONTEXT_LENGTH = "64000";
    };
  };
}

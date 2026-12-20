{
  pkgs,
  lib,
  ...
}:

{
  programs.btop = {
    enable = true;
    # without rocm-smi btop can't see the AMD GPU (librocm_smi64 is dlopen'ed)
    package =
      if pkgs.stdenv.hostPlatform.system == "x86_64-linux" then
        pkgs.btop.override { rocmSupport = true; }
      else
        pkgs.btop;
    settings = {
      # preset 1 for LLM inference: `btop -p 1` or p/P
      presets = "gpu0:0:default,mem:0:default,proc:0:default";
    }
    // lib.optionalAttrs (pkgs.stdenv.hostPlatform.system == "x86_64-linux") {
      # rocm-smi reports only the PCI vendor id (0x1002)
      custom_gpu_name0 = "RX 9070";
    };
  };

  home.packages = with pkgs; [
    htop
    pfetch
  ];
}

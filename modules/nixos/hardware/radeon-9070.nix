{ pkgs, ... }:

{
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      rocmPackages.clr.icd
    ];
  };

  hardware.amdgpu.overdrive.enable = true;

  # temp fix for flip
  boot.kernelParams = [
    "amdgpu.runpm=0" # этот оставь, он работает
    "amdgpu.dcdebugmask=0x10" # воркэраунд DCN-глюков RDNA4
  ];

  boot.initrd.kernelModules = [ "amdgpu" ];

  # LACT (Linux AMDGPU Controller Tool): ставит пакет и поднимает lactd
  services.lact.enable = true;

  environment.systemPackages = with pkgs; [
    pciutils
    amdgpu_top # like nvtop
  ];
}

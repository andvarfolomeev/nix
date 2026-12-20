{ config, ... }:

{
  # Микрокод включается через hardware.enableRedistributableFirmware
  # (mkDefault в hardware-configuration.nix)
  boot.kernelParams = [ "amd_pstate=active" ];
  boot.extraModulePackages = with config.boot.kernelPackages; [
    zenergy
  ];
  # nct6683 — NCT6686D на ASRock B850I, даёт fan/температуры в sensors и OCCT
  # (nct6775 чип не видит; для новых плат нужен force=1)
  boot.kernelModules = [
    "zenergy"
    "nct6683"
  ];
  boot.extraModprobeConfig = "options nct6683 force=1";
}

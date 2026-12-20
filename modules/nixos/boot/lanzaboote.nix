{
  pkgs,
  ...
}:

{
  boot = {
    loader = {
      timeout = 10;
      efi = {
        canTouchEfiVariables = true;
        efiSysMountPoint = "/boot";
      };
    };
    supportedFilesystems = [ "ntfs" ];
    lanzaboote = {
      enable = true;
      pkiBundle = "/var/lib/sbctl";
      configurationLimit = 10;
    };
  };
  environment.systemPackages = with pkgs; [
    os-prober
    sbctl
  ];

  # lanzaboote's `default nixos-*` glob can pick an old generation:
  # pin the newest and drop LoaderEntryDefault/LoaderEntryPreferred
  system.activationScripts.pinNewestBootEntry = {
    text = ''
      newest=$(${pkgs.coreutils}/bin/ls -1 /boot/EFI/Linux/ 2>/dev/null \
        | ${pkgs.gnugrep}/bin/grep -E '^nixos-generation-[0-9]+-.*\.efi$' \
        | ${pkgs.coreutils}/bin/sort -t- -k3 -n \
        | ${pkgs.coreutils}/bin/tail -n1)
      if [ -n "$newest" ]; then
        ${pkgs.gnused}/bin/sed -i "s/^default .*/default $newest/" /boot/loader/loader.conf
      fi
      for var in /sys/firmware/efi/efivars/LoaderEntryDefault-* \
                 /sys/firmware/efi/efivars/LoaderEntryPreferred-*; do
        [ -e "$var" ] || continue
        ${pkgs.e2fsprogs}/bin/chattr -i "$var" 2>/dev/null || true
        ${pkgs.coreutils}/bin/rm -f "$var" 2>/dev/null || true
      done
    '';
  };

}

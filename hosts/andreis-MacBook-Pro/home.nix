{ ... }:
{
  home-manager = {
    useGlobalPkgs = true;
    backupFileExtension = "hmbkp";
    overwriteBackup = true;
    users.andrei = {
      programs.home-manager.enable = true;
      home.username = "andrei";
      home.homeDirectory = "/Users/andrei";
      home.stateVersion = "25.05";
      imports = [ ../../profiles/home/darwin.nix ];
    };
  };
}

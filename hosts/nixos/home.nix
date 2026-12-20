{
  home-manager = {
    useGlobalPkgs = true;
    backupFileExtension = "hmbkp";
    overwriteBackup = true;
    users.andrei = {
      programs.home-manager.enable = true;
      home.username = "andrei";
      home.homeDirectory = "/home/andrei";
      home.stateVersion = "25.05";
      # Plasma themes Qt itself; stylix only supports qtct here
      stylix.targets.qt.enable = false;
      imports = [ ../../profiles/home/desktop.nix ];
    };
  };
}

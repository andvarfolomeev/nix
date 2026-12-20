{
  home-manager = {
    useGlobalPkgs = true;
    backupFileExtension = "hmbkp";
    overwriteBackup = true;
    users.andrei = {
      programs.home-manager.enable = true;
      home.username = "andrei";
      home.homeDirectory = "/home/andrei";
      home.stateVersion = "26.11";
      imports = [ ../../profiles/home/vm.nix ];
    };
  };
}

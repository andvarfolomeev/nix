{
  pkgs,
  ...
}:

{
  virtualisation.docker = {
    enable = true;
    enableOnBoot = false;
  };
  environment.systemPackages = with pkgs; [
    docker-compose
    docker-buildx
    kubectl

    lazydocker
  ];
}

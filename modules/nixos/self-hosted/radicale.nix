{
  config,
  pkgs,
  secretsDir,
  ...
}:

{
  age.secrets.radicale-users = {
    file = "${secretsDir}/radicale-users.age";
    owner = "radicale";
  };

  services.radicale = {
    enable = true;
    package = pkgs.unstable.radicale;
    settings = {
      server.hosts = [ "0.0.0.0:5232" ];
      auth = {
        type = "htpasswd";
        htpasswd_filename = config.age.secrets.radicale-users.path;
        htpasswd_encryption = "bcrypt";
      };
      storage.filesystem_folder = "/var/lib/radicale/collections";
    };
  };
  networking.firewall.allowedTCPPorts = [ 5232 ];
}

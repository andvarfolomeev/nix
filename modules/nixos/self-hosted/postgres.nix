{
  config,
  pkgs,
  secretsDir,
  ...
}:

{
  age.secrets.postgres-env.file = "${secretsDir}/postgres-env.age";

  virtualisation.oci-containers = {
    backend = "docker";
    containers.postgres = {
      image = "postgres:18";
      ports = [ "127.0.0.1:5432:5432" ];
      volumes = [ "/var/lib/postgres-docker:/var/lib/postgresql" ];
      environmentFiles = [ config.age.secrets.postgres-env.path ];
    };
  };

  environment.systemPackages = [ pkgs.postgresql_18 ];
}

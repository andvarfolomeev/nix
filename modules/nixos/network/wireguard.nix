{
  config,
  secretsDir,
  ...
}:

{
  age.secrets."wg0.conf".file = "${secretsDir}/wg0.conf.age";

  networking.wg-quick.interfaces.wg0 = {
    configFile = config.age.secrets."wg0.conf".path;
    autostart = false;
  };
}

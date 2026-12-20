{
  config,
  secretsDir,
  ...
}:

{
  age.secrets.knock-knock-token.file = "${secretsDir}/knock-knock-token.age";

  services.knock-knock = {
    enable = true;
    interface = "wg0";
    tokenFile = config.age.secrets.knock-knock-token.path;
    allowedChatIds = [ 136177231 ];
    checkHost = "10.0.0.1";
  };
}

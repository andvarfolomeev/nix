let
  # User keys
  andrei = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAIlM3UqRjsMZsOrVLIlJYTmS7IdLgBvHQ2IH2OLRv7i";

  # Host keys
  nixos = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIK80Ghw9IzTtm8ZwvcTyA1zgcl/fXliaC1ebpKBgs082";

  allKeys = [
    andrei
    nixos
  ];
in
{
  "postgres-env.age".publicKeys = allKeys;
  "radicale-users.age".publicKeys = allKeys;
  "wg0.conf.age".publicKeys = allKeys;
  "knock-knock-token.age".publicKeys = allKeys;
}

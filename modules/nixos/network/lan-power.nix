{
  config,
  lib,
  pkgs,
  ...
}:

# Управление питанием по сети через magic packet.
#
# wake: обычный wake-on-lan. В BIOS нужен PCIE Devices Power On и выключенный ErP.
#
# hibernate / shutdown: обратный wake-on-lan, как в sleep-on-lan. Magic packet с MAC
# интерфейса, записанным задом наперёд (9c:6b:00:c5:08:a4 -> a4:08:c5:00:6b:9c).
# Обычный WoL-пакет не совпадает и игнорируется. Отправлять тем же WoL-приложением:
#   UDP 9 — гибернация, UDP 7 — выключение.
# Без авторизации: выключить ПК может любой в локальной сети.

let
  cfg = config.services.lan-power;
  inherit (cfg) iface;

  # systemctl-команда и UDP-порт для каждого действия
  actions = lib.filterAttrs (_: a: a.enable) {
    hibernate = {
      inherit (cfg.hibernate) enable;
      port = 9;
    };
    poweroff = {
      inherit (cfg.shutdown) enable;
      port = 7;
    };
  };

  handler =
    action:
    pkgs.writeShellApplication {
      name = "sleep-on-lan-${action}";
      runtimeInputs = with pkgs; [
        coreutils
        util-linux
        systemd
      ];
      text = ''
        mac=$(tr -d ':\n' < /sys/class/net/${iface}/address)
        reversed=""
        for ((i = 0; i < ''${#mac}; i += 2)); do
          reversed="''${mac:i:2}$reversed"
        done
        expected="ffffffffffff"
        for _ in $(seq 16); do expected+="$reversed"; done

        # хвост может содержать SecureOn-пароль, сравниваем по префиксу
        payload=$(head -c 108 | od -An -tx1 -v | tr -d ' \n')
        [[ $payload == "$expected"* ]] || exit 0

        # WoL-приложения шлют пакет по несколько раз: держим лок, чтобы повторы
        # не запустили вторую гибернацию после пробуждения
        exec 9>/run/sleep-on-lan.lock
        flock -n 9 || exit 0
        echo "magic packet from $SOCAT_PEERADDR, ${action}"
        systemctl ${action} --check-inhibitors=no
        sleep 10
      '';
    };
in
{
  options.services.lan-power = {
    enable = lib.mkEnableOption "power control over LAN via magic packets";
    iface = lib.mkOption {
      type = lib.types.str;
      example = "enp11s0";
      description = "Ethernet interface that receives magic packets.";
    };
    wake.enable = lib.mkEnableOption "wake-on-lan on the interface";
    hibernate.enable = lib.mkEnableOption "hibernate on a reversed magic packet (UDP 9)";
    shutdown.enable = lib.mkEnableOption "power off on a reversed magic packet (UDP 7)";
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      (lib.mkIf cfg.wake.enable {
        networking.interfaces.${iface}.wakeOnLan.enable = true;
        # NetworkManager при активации подключения перезаписывает WoL, 64 = magic
        networking.networkmanager.settings.connection."ethernet.wake-on-lan" = 64;
      })
      {
        systemd.services = lib.mapAttrs' (
          action: a:
          lib.nameValuePair "sleep-on-lan-${action}" {
            description = "Sleep-on-LAN: ${action} on reversed magic packet (UDP ${toString a.port})";
            wantedBy = [ "multi-user.target" ];
            after = [ "network.target" ];
            serviceConfig = {
              ExecStart = "${lib.getExe pkgs.socat} -u UDP4-RECVFROM:${toString a.port},reuseaddr,fork EXEC:${lib.getExe (handler action)}";
              Restart = "always";
            };
          }
        ) actions;

        networking.firewall.interfaces.${iface}.allowedUDPPorts = lib.mapAttrsToList (_: a: a.port) actions;
      }
    ]
  );
}

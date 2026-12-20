{
  pkgs,
  ...
}:

# Один вход на порту 80 вместо разных портов: http://nixos/ (или по IP) — страничка
# со ссылками, дальше /sync/, /torrent/, /jellyfin/.

let
  services = [
    {
      path = "sync";
      name = "Syncthing";
    }
    {
      path = "torrent";
      name = "qBittorrent";
    }
    {
      path = "jellyfin";
      name = "Jellyfin";
    }
    {
      path = "ollama";
      name = "Ollama";
    }
    {
      path = "whisper";
      name = "Whisper";
    }
  ];

  index = pkgs.writeTextDir "index.html" ''
    <!doctype html>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width">
    <title>nixos</title>
    <style>body{font:1.2em sans-serif;margin:2em}a{display:block;margin:.5em 0}</style>
    ${builtins.concatStringsSep "\n" (map (s: ''<a href="/${s.path}/">${s.name}</a>'') services)}
  '';
in
{
  services.nginx = {
    enable = true;
    recommendedProxySettings = true;
    virtualHosts.default = {
      default = true;
      # те же сети, что в белом списке qBittorrent: у Syncthing GUI нет пароля
      extraConfig = ''
        allow 127.0.0.1;
        allow ::1;
        allow 192.168.0.0/24;
        allow 10.0.0.0/24;
        deny all;
      '';
      locations = {
        "/".root = index;

        # Syncthing отбивает чужой Host, поэтому подставляем localhost.
        # Только с этой машины: allow/deny здесь заменяют серверные, а не дополняют.
        "/sync/" = {
          proxyPass = "http://127.0.0.1:8384/";
          recommendedProxySettings = false;
          extraConfig = ''
            allow 127.0.0.1;
            allow ::1;
            deny all;
            proxy_set_header Host localhost;
            proxy_read_timeout 600s;
          '';
        };

        "/torrent/" = {
          proxyPass = "http://127.0.0.1:8765/";
          extraConfig = ''
            client_max_body_size 100m;
          '';
        };

        "/jellyfin/" = {
          proxyPass = "http://127.0.0.1:8096/";
          proxyWebsockets = true;
          extraConfig = ''
            proxy_buffering off;
            client_max_body_size 100m;
          '';
        };

        # API: http://nixos/ollama/api/... Ollama на loopback пускает только
        # локальные Host, поэтому подставляем свой.
        "/ollama/" = {
          proxyPass = "http://127.0.0.1:11434/";
          extraConfig = ''
            proxy_set_header Host localhost:11434;
            proxy_buffering off;
            proxy_read_timeout 600s;
            client_max_body_size 100m;
          '';
        };

        # POST http://nixos/whisper/inference с полем file.
        # Форма на главной шлёт на абсолютный /inference, переписываем под префикс.
        "/whisper/" = {
          proxyPass = "http://127.0.0.1:8178/";
          extraConfig = ''
            sub_filter 'action="/inference"' 'action="/whisper/inference"';
            proxy_set_header Accept-Encoding "";
            proxy_read_timeout 600s;
            client_max_body_size 500m;
          '';
        };
      };
    };
  };
  networking.firewall.allowedTCPPorts = [ 80 ];
}

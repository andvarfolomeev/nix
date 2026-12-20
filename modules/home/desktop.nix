{
  pkgs,
  lib,
  ...
}:

{
  home.packages =
    (with pkgs; [
      keepassxc
      ledger-live-desktop
      discord
    ])
    ++ (with pkgs.kdePackages; [
      kcontacts
      merkuro
      filelight
      kjournald
      dragon
      kclock
    ])
    ++ (with pkgs.unstable; [
      vscode
    ]);

  xdg.mimeApps = {
    enable = true;

    defaultApplications = {
      # Browser
      "text/html" = "firefox.desktop";
      "x-scheme-handler/http" = "firefox.desktop";
      "x-scheme-handler/https" = "firefox.desktop";
      "x-scheme-handler/ftp" = "firefox.desktop";

      # Terminal
      "x-scheme-handler/terminal" = "kitty.desktop";

      # Text / code
      "text/plain" = "code.desktop";
      "text/x-script.python" = "code.desktop";
      "text/x-python" = "code.desktop";
      "text/x-csrc" = "code.desktop";
      "text/x-chdr" = "code.desktop";
      "text/x-c++src" = "code.desktop";
      "text/x-shellscript" = "code.desktop";
      "text/x-makefile" = "code.desktop";
      "text/x-nix" = "code.desktop";
      "text/x-go" = "code.desktop";
      "text/x-rust" = "code.desktop";
      "text/x-typescript" = "code.desktop";
      "text/x-javascript" = "code.desktop";
      "application/json" = "code.desktop";
      "application/x-yaml" = "code.desktop";
      "application/toml" = "code.desktop";
      "application/xml" = "code.desktop";
      "text/xml" = "code.desktop";
      "text/markdown" = "code.desktop";
      "text/x-markdown" = "code.desktop";

      # Images — KDE (gwenview)
      "image/jpeg" = "org.kde.gwenview.desktop";
      "image/png" = "org.kde.gwenview.desktop";
      "image/gif" = "org.kde.gwenview.desktop";
      "image/webp" = "org.kde.gwenview.desktop";
      "image/svg+xml" = "org.kde.gwenview.desktop";
      "image/bmp" = "org.kde.gwenview.desktop";
      "image/tiff" = "org.kde.gwenview.desktop";

      # Video — KDE (dragon / vlc via kde)
      "video/mp4" = "org.kde.dragonplayer.desktop";
      "video/mkv" = "org.kde.dragonplayer.desktop";
      "video/x-matroska" = "org.kde.dragonplayer.desktop";
      "video/webm" = "org.kde.dragonplayer.desktop";
      "video/avi" = "org.kde.dragonplayer.desktop";
      "video/mpeg" = "org.kde.dragonplayer.desktop";

      # Audio — KDE (elisa)
      "audio/mpeg" = "org.kde.elisa.desktop";
      "audio/ogg" = "org.kde.elisa.desktop";
      "audio/flac" = "org.kde.elisa.desktop";
      "audio/x-wav" = "org.kde.elisa.desktop";
      "audio/wav" = "org.kde.elisa.desktop";
      "audio/mp4" = "org.kde.elisa.desktop";

      # PDF — KDE (okular)
      "application/pdf" = "org.kde.okular.desktop";

      # Archives — KDE (ark)
      "application/zip" = "org.kde.ark.desktop";
      "application/x-tar" = "org.kde.ark.desktop";
      "application/x-bzip2" = "org.kde.ark.desktop";
      "application/gzip" = "org.kde.ark.desktop";
      "application/x-gzip" = "org.kde.ark.desktop";
      "application/x-xz" = "org.kde.ark.desktop";
      "application/x-7z-compressed" = "org.kde.ark.desktop";
      "application/x-rar" = "org.kde.ark.desktop";
      "application/vnd.rar" = "org.kde.ark.desktop";
      "application/zstd" = "org.kde.ark.desktop";

      # File manager — KDE (dolphin)
      "inode/directory" = "org.kde.dolphin.desktop";

      # Contacts — KDE (merkuro)
      "text/vcard" = "org.kde.merkuro.contact.desktop";
      "text/x-vcard" = "org.kde.merkuro.contact.desktop";

      # Calendar — KDE (merkuro)
      "text/calendar" = "org.kde.merkuro.calendar.desktop";
    };
  };
  xdg.configFile."mimeapps.list".force = true;

  # disable password locking after sleep or hibernate
  home.activation.plasmaLockOnResume = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 \
      --file kscreenlockerrc --group Daemon --key LockOnResume false
  '';
}

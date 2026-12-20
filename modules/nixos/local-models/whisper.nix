{ pkgs, ... }:

let
  whisperPort = 8178;

  whisperModel = pkgs.fetchurl {
    url = "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-large-v3-turbo.bin";
    hash = "sha256-H8cPd0046xaZk6w5Huo1fvR8iHV+9y7llDh5t+jivGk=";
  };
in
{
  environment.systemPackages = [ pkgs.whisper-cpp-vulkan ];
  systemd.services.whisper-server = {
    description = "whisper.cpp speech-to-text server";
    wantedBy = [ "multi-user.target" ];
    after = [ "network.target" ];
    path = [ pkgs.ffmpeg-headless ];
    environment.XDG_CACHE_HOME = "/var/cache/whisper-server";
    serviceConfig = {
      ExecStart = "${pkgs.whisper-cpp-vulkan}/bin/whisper-server --host 127.0.0.1 --port ${toString whisperPort} --model ${whisperModel} --language auto --convert --tmp-dir /run/whisper-server";
      DynamicUser = true;
      SupplementaryGroups = [
        "render"
        "video"
      ];
      CacheDirectory = "whisper-server";
      RuntimeDirectory = "whisper-server";
      Restart = "on-failure";
    };
  };
}

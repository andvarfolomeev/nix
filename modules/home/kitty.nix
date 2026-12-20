{
  lib,
  pkgs,
  ...
}:

let
  # only these shortcuts; everything else goes to the program
  mod = if pkgs.stdenv.hostPlatform.isDarwin then "cmd" else "ctrl+shift";
in

{
  programs.kitty = {
    enable = true;
    settings = {
      enable_audio_bell = false;
      close_on_child_death = true;
      cursor_blink_interval = 0;
      confirm_os_window_close = 0;
      enabled_layouts = "fat, tall, vertical";
      wayland_titlebar_color = "background";
      allow_remote_control = true;
      listen_on = "unix:/tmp/kitty";
      dynamic_background_opacity = true;
      window_padding_width = 0;
      tab_bar_margin_width = 5;
      notify_on_cmd_finish = "unfocused";
      scrollback_pager = "less --chop-long-lines --raw-control-chars +INPUT_LINE_NUMBER";
      # left ⌥ = Alt, right ⌥ types special characters
      macos_option_as_alt = "left";
      clear_all_shortcuts = true;
    };
    keybindings = {
      "${mod}+t" = "new_tab";
      "${mod}+n" = "new_os_window";
      "${mod}+c" = "copy_to_clipboard";
      "${mod}+v" = "paste_from_clipboard";
      "${mod}+equal" = "change_font_size all +2.0";
      "${mod}+plus" = "change_font_size all +2.0";
      "${mod}+minus" = "change_font_size all -2.0";
    }
    // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
      "cmd+q" = "quit";
    };
  };
}

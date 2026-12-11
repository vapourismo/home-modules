{
  lib,
  pkgs,
  config,
  ...
}:
{
  programs.ghostty = {
    enable = true;
    package = null;
    clearDefaultKeybinds = true;
    systemd.enable = false;
    settings = {
      theme = "Catppuccin Mocha";
      font-family = "Iosevka Term SS02";
      font-size = if pkgs.stdenv.isDarwin then 13 else 11;
      font-thicken = true;
      adjust-cell-height = 3;
      adjust-cursor-thickness = 2;
      macos-option-as-alt = "left";
      quit-after-last-window-closed = true;
      window-inherit-working-directory = false;
      confirm-close-surface = false;
      auto-update = "check";
      mouse-hide-while-typing = true;
      keybind = [
        "cmd+q=close_surface"
        "cmd+shift+,=reload_config"
        "cmd+shift+n=new_window"
        "cmd+shift+w=close_window"
        "chain=goto_window:previous"
        "alt+tab=goto_window:next"
        "alt+shift+tab=goto_window:previous"
      ];
    }
    // lib.optionalAttrs pkgs.stdenv.isDarwin {
      command = "${config.programs.fish.package}/bin/fish -c nvim";
    }
    // lib.optionalAttrs pkgs.stdenv.isLinux {
      window-decoration = "none";
    };
  };
}

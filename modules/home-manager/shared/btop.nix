{
  lib,
  ...
}: {
  programs.btop = {
    enable = true;
    settings = {
      color_theme = lib.mkDefault "TTY";
      theme_background = lib.mkDefault false;
      update_ms = lib.mkDefault 500;
    };
  };
}

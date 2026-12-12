{
  pkgs,
  lib,
  config,
  inputs,
  ...
}: {
  imports = [inputs.stylix.homeModules.default];

  options.theme = {
    fontSize = lib.mkOption {
      type = lib.types.int;
      default = 12;
      description = "Base font size for all applications";
    };

    themeName = lib.mkOption {
      type = lib.types.str;
      default = "gruvbox-material-dark-hard";
      description = "Base16 theme name (if using external theme)";
    };

    useCustomGruvbox = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Use custom Gruvbox color scheme instead of base16-schemes";
    };
  };

  config = let
    cfg = config.theme;
  in {
    stylix = {
      enable = lib.mkDefault true;
      polarity = "dark";

      base16Scheme =
        if cfg.useCustomGruvbox
        then {
          system = "base16";
          name = "Rodey Gruvb0x";
          author = "Rodey";
          variant = "dark";
          palette = {
            base00 = "#1D2021";
            base01 = "#3C3836";
            base02 = "#504945";
            base03 = "#665C54";
            base04 = "#BDAE93";
            base05 = "#D5C4A1";
            base06 = "#EBDBB2";
            base07 = "#FBF1C7";
            base08 = "#FB4934";
            base09 = "#FE8019";
            base0A = "#D79921";
            base0B = "#458588";
            base0C = "#689D6A";
            base0D = "#98971A";
            base0E = "#D16286";
            base0F = "#D65D0E";
          };
        }
        else "${pkgs.base16-schemes}/share/themes/${cfg.themeName}.yaml";

      cursor = {
        name = "Bibata-Modern-Ice";
        package = pkgs.bibata-cursors;
        size = 24;
      };

      fonts = {
        serif = {
          package = pkgs.maple-mono.NF-CN;
          name = "Maple Mono NF CN";
        };
        sansSerif = {
          package = pkgs.maple-mono.NF-CN;
          name = "Maple Mono NF CN";
        };
        monospace = {
          package = pkgs.maple-mono.NF-CN;
          name = "Maple Mono NF CN";
        };
        emoji = {
          package = pkgs.noto-fonts-color-emoji;
          name = "Noto Emoji";
        };
        sizes = {
          applications = cfg.fontSize;
          desktop = cfg.fontSize;
          popups = cfg.fontSize;
          terminal = cfg.fontSize;
        };
      };

      opacity = {
        terminal = 0.75;
      };

      icons = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        enable = true;
        package = pkgs.papirus-icon-theme;
        light = "Papirus-Dark";
        dark = "Papirus-Dark";
      };

      targets.zen-browser = {
        profileNames = ["default"];
      };
      targets.firefox = {
        profileNames = ["default"];
      };
    };

    # Stylix's x11 and gtk targets switch on `home.pointerCursor.x11.enable`
    # and `home.pointerCursor.gtk.enable`, but stylix only defines
    # `home.pointerCursor.name`/`package` on Linux (stylix/hm/cursor.nix is
    # guarded by `isLinux`). home-manager's `home.pointerCursor` module exists
    # on every platform, but its body is gated by a Linux-only assertion, so
    # on Darwin `home.pointerCursor.name` would be forced while undefined,
    # which fails the build with "The option `home.pointerCursor.name` was
    # accessed but has no value defined". Disable the module explicitly.
    # The cursor theme itself is an X11/Wayland concept, so there is nothing
    # else to configure on Darwin.
    home.pointerCursor = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
      enable = false;
    };
  };
}

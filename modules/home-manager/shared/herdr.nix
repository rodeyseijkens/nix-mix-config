{
  pkgs,
  lib,
  config,
  ...
}:
with lib; let
  cfg = config.modules.herdr;
  herdrConfig = ''
    # Gruvb0x — Rodey's gruvbox-material-dark-hard variant of herdr's built-in gruvbox theme.
    # Base palette is gruvbox-dark (Pavel Pertsev), recoloured to match the Rodey Gruvb0x
    # base16 scheme defined in modules/home-manager/shared/stylix.nix (gruvbox-material-dark-hard
    # with base0B swapped to #458588). panel_bg is pinned to a solid gruvbox-material bg so the
    # sidebar/tab bar/status bar are fully opaque; the pane area stays translucent via the
    # terminal emulator (ghostty).

    # Skip the first-run onboarding prompt.
    onboarding = false

    [theme]
    name = "gruvbox"

    [theme.custom]
    panel_bg = "#282828"
    surface0 = "#665C54"
    surface1 = "#504945"
    surface_dim = "#3C3836"
    overlay0 = "#EBDBB2"
    overlay1 = "#BDAE93"
    text = "#FBF1C7"
    subtext0 = "#EBDBB2"
    accent = "#D79921"
    mauve = "#D16286"
    green = "#98971A"
    yellow = "#D79921"
    red = "#FB4934"
    blue = "#458588"
    teal = "#689D6A"
    peach = "#FE8019"

    [keys]
    prefix = "ctrl+i"
    focus_agent = "prefix+ctrl+1..9"
    switch_workspace = "prefix+shift+1..9"

    [[keys.command]]
    key = "prefix+ctrl+g"
    type = "pane"
    command = "lazygit"
    description = "lazygit: open"

    # codey: review-first git TUI sidebar (rodeyseijkens/codey, installed with the
    # `herdr-install-plugins` helper). Toggle on prefix+shift+r.
    [[keys.command]]
    key = "prefix+shift+r"
    type = "plugin_action"
    command = "codey.toggle"
    description = "codey: toggle sidebar"

    [ui]
    pane_gaps = false
    status_indicators = "symbols"
    show_agent_labels_on_pane_borders = true

    [ui.sound]
    enabled = true

    [experimental]
    # Reveal the focused pane's cursor for the listed agent panes so CJK input
    # methods keep tracking the candidate window.
    cjk_ime_agents = ["kilo"]

    [session]
  '';

  # codey TUI configuration, symlinked to ~/.config/codey/config.toml. The herdr
  # plugin pane runs the same binary and reads this on every start. The plugin
  # itself is installed with the `herdr-install-plugins` helper.
  codeyConfig = ''
    # Theme ids are bundled Shiki theme names; "auto" follows the terminal.
    theme = "gruvbox-dark-hard"

    # Diff layout: "split", "stack", or "auto".
    mode = "auto"

    # Sidebar view: "tree" (default) or "list".
    view = "tree"

    # Show line numbers in the diff pane.
    lineNumbers = true

    # Sidebar width in columns (16-80).
    sidebarWidth = 32
  '';
in {
  options.modules.herdr = {
    enable = mkEnableOption "herdr";
  };

  config = mkIf cfg.enable {
    home.packages = [pkgs.herdr];

    xdg.configFile."herdr/config.toml".text = herdrConfig;
    xdg.configFile."codey/config.toml".text = codeyConfig;
  };
}

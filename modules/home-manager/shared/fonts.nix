{pkgs, ...}: {
  fonts.fontconfig = {
    enable = true;

    defaultFonts = {
      monospace = [
        "Maple Mono"
        "Maple Mono NF CN"
        "JetBrainsMono Nerd Font"
      ];
      sansSerif = ["Public Sans"];
      serif = ["Noto Serif"];
      emoji = ["Noto Color Emoji"];
    };
  };

  home.packages = with pkgs; [
    maple-mono.truetype-autohint
    maple-mono.NF-CN

    noto-fonts
    public-sans

    nerd-fonts.jetbrains-mono
    nerd-fonts.symbols-only

    twemoji-color-font
    noto-fonts-color-emoji
  ];
}

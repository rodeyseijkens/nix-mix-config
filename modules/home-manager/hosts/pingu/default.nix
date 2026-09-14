{...}: {
  imports = [
    ./scripts/scripts.nix
    ./walker
    ./waybar
    ./swaync/swaync.nix
    ./swayosd.nix
    ./gtk.nix
    ./gnome.nix
    ./viewnior.nix
    ./tiled.nix
    ./nautilus.nix
    ./3d-printing.nix
    ./t3code.nix
    ./xdg-mimes.nix
  ];
}

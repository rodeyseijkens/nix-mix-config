{
  bootloader = import ./bootloader.nix;
  amd-drivers = import ./drivers/amd-drivers.nix;
  nvidia-drivers = import ./drivers/nvidia-drivers.nix;
  flatpak = import ./flatpak.nix;
  gaming-star-citizen = import ./gaming/star-citizen.nix;
  gaming-steam = import ./gaming/steam.nix;
  hardware = import ./hardware.nix;
  locale = import ./locale.nix;
  networking = import ./networking.nix;
  nh = import ./nh.nix;
  pipewire = import ./pipewire.nix;
  pkgs = import ./pkgs.nix;
  program = import ./program.nix;
  security = import ./security.nix;
  secrets = import ./secrets.nix;
  services = import ./services.nix;
  system = import ./system.nix;
  users = import ./users.nix;
  wayland = import ./wayland.nix;
  xserver = import ./xserver.nix;
}

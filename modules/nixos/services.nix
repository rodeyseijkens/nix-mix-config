{pkgs, ...}: {
  services = {
    devmon.enable = true;
    gvfs.enable = true;
    udisks2.enable = true;
    gnome.gnome-keyring.enable = true;
    dbus.enable = true;
    fstrim.enable = true;

    # needed for GNOME services outside of GNOME Desktop
    # gnome-keyring's D-Bus prompter needs an explicit ABI version: gcr_3 on
    # newer nixpkgs (where the unversioned `gcr` attribute was removed), with a
    # fallback to `gcr` on older pins.
    dbus.packages = with pkgs; [
      (pkgs.gcr_3 or pkgs.gcr)
      gnome-settings-daemon
    ];

    logind.settings.Login.HandlePowerKey = "ignore";
  };
}

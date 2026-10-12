{config, ...}: {
  sops.age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";

  sops.secrets.git-credentials = {
    mode = "0400";
  };
}

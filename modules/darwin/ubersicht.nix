{
  config,
  lib,
  vars,
  ...
}:
with lib; let
  cfg = config.core.ubersicht;
  trampoline = "${config.users.users.${vars.username}.home}/Applications/Home Manager Trampolines/Übersicht.app";
in {
  options.core.ubersicht = {
    enable = mkEnableOption "Übersicht at login";
  };

  config = mkIf cfg.enable {
    launchd.user.agents.ubersicht = {
      serviceConfig = {
        ProgramArguments = ["/usr/bin/open" trampoline];
        RunAtLoad = true;
      };
    };
  };
}

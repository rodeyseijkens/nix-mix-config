{pkgs, ...}: {
  programs.bat = {
    enable = true;
    config = {
      pager = "less -RFL";
    };
    extraPackages = with pkgs.bat-extras; [
      batman
      batpipe
      batgrep
      # batdiff
    ];
  };
}

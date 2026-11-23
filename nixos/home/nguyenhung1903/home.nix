{ config, pkgs, ... }:

{
  home.username = "nguyenhung1903";

  home.homeDirectory = "/home/nguyenhung1903";

  home.stateVersion = "26.05";


  # --------------------------------------------------
  # Modules
  # --------------------------------------------------

  imports = [
    ./obs-nvidia.nix
    ./zoom.nix
    #./vscode.nix
  ];

  home.packages = [
     pkgs.google-chrome
     pkgs.vscode
     pkgs.sqlite
     pkgs.dbeaver-bin
  ];
  # --------------------------------------------------
  # Home Manager
  # --------------------------------------------------

  programs.home-manager.enable = true;
}

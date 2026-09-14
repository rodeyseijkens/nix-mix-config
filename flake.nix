{
  description = "rodey's flake";

  inputs = {
    nixpkgs = {
      url = "github:nixos/nixpkgs/nixos-unstable";
    };
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mac-app-util = {
      url = "github:hraban/mac-app-util";
    };
    nix-homebrew = {
      url = "github:zhaofengli-wip/nix-homebrew";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak = {
      url = "github:gmodena/nix-flatpak";
    };
    impermanence = {
      url = "github:nix-community/impermanence";
    };
    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    firefox-gnome-theme = {
      url = "github:rafaelmardojai/firefox-gnome-theme";
      flake = false;
    };
    spicetify-nix = {
      url = "github:gerg-l/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs-firefox-darwin = {
      url = "github:bandithedoge/nixpkgs-firefox-darwin";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    alejandra = {
      url = "github:kamadorueda/alejandra/4.0.0";
    };
    nix-gaming = {
      url = "github:fufexan/nix-gaming";
    };
    nix-citizen = {
      url = "github:LovingMelody/nix-citizen";
      inputs.nix-gaming.follows = "nix-gaming";
    };
    hyprland = {
      url = "github:hyprwm/Hyprland";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hyprmag = {
      url = "github:SIMULATAN/hyprmag";
    };
    hypr-contrib = {
      url = "github:hyprwm/contrib";
      inputs.nixpkgs.follows = "hyprland/nixpkgs";
    };
    hyprpicker = {
      url = "github:hyprwm/hyprpicker";
      inputs.nixpkgs.follows = "hyprland/nixpkgs";
    };
    stylix = {
      url = "github:danth/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ghostty = {
      url = "github:ghostty-org/ghostty";
    };
    gen-commit = {
      url = "github:rodeyseijkens/gen-commit";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    worktrunk = {
      url = "github:max-sixty/worktrunk";
    };
    elephant = {
      url = "github:abenz1267/elephant";
    };
    walker = {
      url = "github:abenz1267/walker";
      inputs.elephant.follows = "elephant";
    };
    cursor-editor = {
      url = "github:tomsch/cursor-nix";
    };
    t3code = {
      url = "github:rodeyseijkens/t3code-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    nix-darwin,
    mac-app-util,
    nix-homebrew,
    home-manager,
    sops-nix,
    impermanence,
    ...
  } @ inputs: let
    inherit (self) outputs;

    forAllSystems = nixpkgs.lib.genAttrs [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];

    nixosModules = import ./modules/nixos;
    darwinModules = import ./modules/darwin;
    homeManagerModules = import ./modules/home-manager;

    legacyPackages = forAllSystems (
      system:
        import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        }
    );

    createNixOS = system: hostname: (
      let
        vars = import (./. + "/hosts/${hostname}/vars.nix");
        specialArgs = {
          inherit
            hostname
            inputs
            outputs
            system
            vars
            ;
          host = hostname;
          username = vars.username;
          stateVersion = "24.11";
        };
        modules =
          (builtins.attrValues nixosModules)
          ++ [
            (./. + "/hosts/${hostname}")
            impermanence.nixosModules.impermanence
            home-manager.nixosModules.home-manager
            sops-nix.nixosModules.sops
            {
              home-manager.sharedModules = [
                sops-nix.homeManagerModules.sops
              ];
              home-manager.useGlobalPkgs = false;
              home-manager.useUserPackages = true;
              home-manager.backupFileExtension = "backup";
              home-manager.users."${vars.username}" = homeManagerModules;
              home-manager.extraSpecialArgs = specialArgs;
            }
          ];
      in
        nixpkgs.lib.nixosSystem {inherit system modules specialArgs;}
    );

    createDarwin = system: hostname: (
      let
        vars = import (./. + "/hosts/${hostname}/vars.nix");
        specialArgs = {
          inherit
            hostname
            inputs
            outputs
            system
            vars
            ;
          host = hostname;
        };
        modules =
          (builtins.attrValues darwinModules)
          ++ [
            (./. + "/hosts/${hostname}")
            mac-app-util.darwinModules.default
            home-manager.darwinModules.home-manager
            {
              home-manager.sharedModules = [
                sops-nix.homeManagerModules.sops
                mac-app-util.homeManagerModules.default
              ];
              home-manager.useGlobalPkgs = false;
              home-manager.useUserPackages = true;
              home-manager.backupFileExtension = "backup";
              home-manager.users."${vars.username}" = homeManagerModules;
              home-manager.extraSpecialArgs = specialArgs;
            }
            nix-homebrew.darwinModules.nix-homebrew
            {
              nix-homebrew = {
                enable = true;
                user = vars.username;
                enableRosetta = true;
                autoMigrate = true;
                # mutableTaps = false;
              };
            }
          ];
      in
        nix-darwin.lib.darwinSystem {inherit specialArgs modules;}
    );
  in {
    inherit legacyPackages;

    nixosConfigurations = {
      pingu = createNixOS "x86_64-linux" "pingu";
    };

    darwinConfigurations = {
      malus = createDarwin "aarch64-darwin" "malus";
    };

    darwinPackages = self.darwinConfigurations.${outputs.networking.hostName}.pkgs;
  };
}

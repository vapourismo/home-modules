{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    jujutsu.url = "github:jj-vcs/jj/v0.48.0";
    flake-utils.url = "github:numtide/flake-utils";
    neovim = {
      url = "github:neovim/neovim/v0.13.0";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      flake-utils,
      ...
    }@inputs:
    {
      homeModules = {
        cargo = import ./cargo.nix;
        common-packages = import ./common-packages.nix;
        darwin-defaults = import ./darwin-defaults.nix;
        git = import ./git.nix;
        home = import ./home.nix;
        jujutsu = import ./jujutsu.nix;
        neovim = import ./neovim.nix;
        nixpkgs = import ./nixpkgs.nix;
        terminal = import ./terminal.nix;
        mergiraf = import ./mergiraf.nix;
        radicle = import ./radicle.nix;
        telemetry-opt-out = import ./telemetry-opt-out.nix;
        zed = import ./zed.nix;
        codex = import ./codex.nix;
        oyui = import ./oyui.nix;
        ghostty = import ./ghostty.nix;
      };

      homeConfigurations = {
        personal = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages."aarch64-darwin";

          modules = [
            self.homeModules.cargo
            self.homeModules.codex
            self.homeModules.common-packages
            self.homeModules.darwin-defaults
            self.homeModules.ghostty
            self.homeModules.git
            self.homeModules.home
            self.homeModules.jujutsu
            self.homeModules.mergiraf
            self.homeModules.neovim
            self.homeModules.nixpkgs
            self.homeModules.oyui
            self.homeModules.telemetry-opt-out
            self.homeModules.terminal
            self.homeModules.zed

            {
              home = {
                username = "ole";
                stateVersion = "26.05";
              };

              ole = {
                jj.sshSignKey = "~/.ssh/id_ed25519";
                sccache = false;
              };
            }
          ];

          extraSpecialArgs = { inherit inputs; };
        };

        gaming = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages."x86_64-linux";

          modules = [
            self.homeModules.cargo
            self.homeModules.common-packages
            self.homeModules.git
            self.homeModules.home
            self.homeModules.jujutsu
            self.homeModules.mergiraf
            self.homeModules.neovim
            self.homeModules.nixpkgs
            self.homeModules.oyui
            self.homeModules.telemetry-opt-out
            self.homeModules.terminal

            (
              { config, ... }:
              {
                home = {
                  username = "ole";
                  stateVersion = "26.05";
                };

                ole = {
                  sccache = false;
                };
              }
            )
          ];

          extraSpecialArgs = { inherit inputs; };
        };
      };
    }
    // flake-utils.lib.eachDefaultSystem (system: {
      formatter = nixpkgs.legacyPackages.${system}.nixfmt-tree;
    });
}

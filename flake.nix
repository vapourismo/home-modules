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
      nixpkgs,
      home-manager,
      flake-utils,
      ...
    }@inputs:
    let
      personalHome = {
        imports = [
          ./antigravity.nix
          ./cargo.nix
          ./codex.nix
          ./common-packages.nix
          ./darwin-defaults.nix
          ./ghostty.nix
          ./git.nix
          ./home.nix
          ./jujutsu.nix
          ./mergiraf.nix
          ./neovim.nix
          ./nixpkgs.nix
          ./oyui.nix
          ./telemetry-opt-out.nix
          ./terminal.nix
          ./zed.nix
        ];

        home = {
          username = "ole";
          stateVersion = "26.05";
        };

        ole = {
          jj.sshSignKey = "~/.ssh/id_ed25519";
          sccache = false;
        };
      };

      gamingHome = {
        imports = [
          ./cargo.nix
          ./common-packages.nix
          ./git.nix
          ./home.nix
          ./jujutsu.nix
          ./mergiraf.nix
          ./neovim.nix
          ./nixpkgs.nix
          ./oyui.nix
          ./telemetry-opt-out.nix
          ./terminal.nix
          ./ghostty.nix
        ];

        home = {
          username = "ole";
          stateVersion = "26.05";
        };

        ole.sccache = false;
      };
    in
    {
      homeModules = {
        antigravity = import ./antigravity.nix;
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
          modules = [ personalHome ];
          extraSpecialArgs = { inherit inputs; };
        };

        gaming = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages."x86_64-linux";
          modules = [ gamingHome ];
          extraSpecialArgs = { inherit inputs; };
        };
      };

      nixosConfigurations.gaming = nixpkgs.lib.nixosSystem {
        modules = [
          ./nixos/gaming
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              extraSpecialArgs = { inherit inputs; };
              users.ole = gamingHome;
            };

            # Home activation fetches packages with nix profile add.
            systemd.services.home-manager-ole = {
              wants = [ "network-online.target" ];
              after = [ "network-online.target" ];
            };
          }
        ];
      };
    }
    // flake-utils.lib.eachDefaultSystem (system: {
      formatter = nixpkgs.legacyPackages.${system}.nixfmt-tree;
    });
}

{
  description = "Marco's Nix Flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nix-darwin = {
      url = "github:lnl7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # master tracks nixpkgs-unstable; release branches pair with release nixpkgs
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-homebrew.url = "github:zhaofengli/nix-homebrew";

    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    pi = {
      url = "github:earendil-works/pi/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Code-graph MCP server for Claude Code (home-manager/programs/codebase-memory.nix); pinned to a tag
    codebase-memory-mcp = {
      url = "github:DeusData/codebase-memory-mcp/v0.13.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Kubernetes TUI (<leader>k in nvim); nixpkgs lags upstream, so pinned to a tag
    lfk = {
      url = "github:janosmiko/lfk/v0.19.24";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Stable, so `nix flake update nixpkgs` on the Mac doesn't redeploy the Pi
    nixpkgs-rpi.url = "github:NixOS/nixpkgs/nixos-26.05";
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs-rpi";
    };
    deploy-rs = {
      # Tagged release; the CLI and the Pi's activation tool both come from here so they always match
      url = "github:serokell/deploy-rs/v1.0.0";
      inputs.nixpkgs.follows = "nixpkgs-rpi";
    };
  };

  outputs =
    inputs@{
      self,
      nix-darwin,
      home-manager,
      nix-homebrew,
      nixpkgs,
      nixpkgs-rpi,
      sops-nix,
      deploy-rs,
      ...
    }:
    let
      system = "aarch64-darwin";
      user = "marco";

      mkRpi =
        host:
        nixpkgs-rpi.lib.nixosSystem {
          specialArgs = { inherit inputs user; };

          modules = [
            "${nixpkgs-rpi}/nixos/modules/installer/sd-card/sd-image-aarch64.nix"
            sops-nix.nixosModules.sops
            ./systems/rpi
            host
            { nixpkgs.hostPlatform = "aarch64-linux"; }
          ];
        };

    in
    {
      darwinConfigurations.Marcos-MacBook-Pro = nix-darwin.lib.darwinSystem {
        specialArgs = { inherit inputs user; };

        modules = [
          ./systems/marco
          home-manager.darwinModules.home-manager
          nix-homebrew.darwinModules.nix-homebrew
          {
            nixpkgs = {
              hostPlatform = system;
              config = {
                allowUnfree = true;
                # Radicle's node protocol is unencrypted and peer auth is spoofable, which only
                # breaks private repos; publish public ones only.
                # Exact version on purpose: a newer still-flagged release fails again and gets re-checked.
                permittedInsecurePackages = [ "radicle-node-1.10.3" ];
              };
            };

            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "hm-backup";
              extraSpecialArgs = { inherit inputs; };
              users.${user} = import ./home-manager;
            };

            nix-homebrew = {
              enable = true;
              enableRosetta = true;
              inherit user;
              autoMigrate = true;
            };
          }
        ];
      };

      nixosConfigurations = {
        rpi-1 = mkRpi ./systems/rpi/hosts/rpi-1.nix;
        rpi-2 = mkRpi ./systems/rpi/hosts/rpi-2.nix;
      };

      # Deployed from the Mac: `deploy .` for every Pi, `deploy .#rpi-1` for one.
      deploy.nodes = builtins.mapAttrs (name: cfg: {
        hostname = "${name}.local.casasulgorgo.net";
        sshUser = user;
        profiles.system = {
          user = "root";
          path = deploy-rs.lib.aarch64-linux.activate.nixos cfg;
        };
      }) self.nixosConfigurations;

      # `nix flake check` validates the deploy config and builds every Pi
      checks.${system} = deploy-rs.lib.${system}.deployChecks self.deploy;

      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt-tree;
    };
}

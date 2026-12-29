{
  description = "Modular Flake-based Home Manager Configuration for etheisen";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    local-accounts = {
      url = "path:/persist/home-manager";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      treefmt-nix,
      local-accounts,
      ...
    }:
    let
      supportedSystems = [
        "aarch64-linux"
        "x86_64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;

      treefmtEval = forAllSystems (
        system: treefmt-nix.lib.evalModule nixpkgs.legacyPackages.${system} ./treefmt.nix
      );

      accountsData = import "${local-accounts}/local-accounts.nix";

      mkHome =
        {
          system ? "aarch64-linux",
          isNixOS ? true,
        }:
        home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.${system};
          extraSpecialArgs = {
            inherit isNixOS;
            localAccounts = accountsData;
          };
          modules = [ ./home.nix ];
        };
    in
    {
      formatter = forAllSystems (system: treefmtEval.${system}.config.build.wrapper);

      checks = forAllSystems (system: {
        formatting = treefmtEval.${system}.config.build.check self;
      });

      homeConfigurations = {
        # NixOS hosts (auto-selected by `nh home switch`)
        "etheisen@aarch64-linux" = mkHome {
          system = "aarch64-linux";
          isNixOS = true;
        };
        "etheisen@x86_64-linux" = mkHome {
          system = "x86_64-linux";
          isNixOS = true;
        };

        # Non-NixOS aarch64 Linux hosts (Pop!_OS / Ubuntu)
        "etheisen@pop-os" = mkHome {
          system = "aarch64-linux";
          isNixOS = false;
        };
        "etheisen@meerkat" = mkHome {
          system = "aarch64-linux";
          isNixOS = false;
        };

        # Default fallback
        "etheisen" = mkHome {
          system = "aarch64-linux";
          isNixOS = true;
        };
      };
    };
}

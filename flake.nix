{
  description = "Modular Flake-based Home Manager Configuration for etheisen";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, ... }:
    let
      system = "aarch64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      homeConfigurations = {
        "etheisen" = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;

          # Explicitly pass pkgs into the internal module evaluation loop
          extraSpecialArgs = { inherit pkgs; };

          modules = [ ./home.nix ];
        };
      };
    };
}

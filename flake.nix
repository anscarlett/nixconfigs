{
  description = "Nix-on-Droid system config with home-manager and Bevy development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";

    home-manager = {
      url = "github:nix-community/home-manager/";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-on-droid = {
      url = "github:nix-community/nix-on-droid/";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    stylix = {
      url = "github:danth/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    android-nixpkgs = {
      url = "github:tadfisher/android-nixpkgs";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, flake-utils, home-manager, nix-on-droid, stylix, rust-overlay, android-nixpkgs }: 
  {
    nixOnDroidConfigurations.default = nix-on-droid.lib.nixOnDroidConfiguration {
      # Provide the required pkgs argument
      pkgs = import nixpkgs {
        system = "aarch64-linux";
        overlays = [
          nix-on-droid.overlays.default
          rust-overlay.overlays.default
        ];
        config = {
          allowUnfree = true;
          android_sdk.accept_license = true;
        };
      };
      
      modules = [
        # Comment out stylix temporarily - this was causing the nixpkgs assertion error
        # stylix.nixOnDroidModules.stylix
        
        # Main configuration
        ./nix-on-droid.nix
      ];

      # Set home-manager path
      home-manager-path = home-manager.outPath;
    };

    # Development shells
    devShells.aarch64-linux = 
      let
        pkgs = import nixpkgs {
          system = "aarch64-linux";
          overlays = [ rust-overlay.overlays.default ];
        };
        rustShells = import ./modules/rust-dev-shells.nix { inherit pkgs; };
        bevyShells = import ./modules/bevy-dev-shells.nix { inherit pkgs android-nixpkgs; };
      in
      rustShells // bevyShells;
  };
}


{
  description = "NixOS Flake with Integrated Home Manager";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    niri.url = "github:epireyn/niri-flake";
    alacritty-theme.url = "github:alexghr/alacritty-theme.nix";
    helium = {
      url = "github:oxcl/nix-flake-helium-browser";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    plugged.url = "github:shinobu-uwu/plugged";
    noctalia = {
      # This branch always points at the newest commit available from
      # Noctalia's binary cache.
      url = "github:noctalia-dev/noctalia/cachix";
    };
    noctalia-greeter = {
      url = "github:noctalia-dev/noctalia-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    niri,
    home-manager,
    alacritty-theme,
    rust-overlay,
    ...
  } @ inputs: rec {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = {inherit inputs;};
      modules = [
        ./configuration.nix
        niri.nixosModules.niri
        (
          {
            config,
            pkgs,
            ...
          }: {
            nixpkgs.overlays = [niri.overlays.niri];
          }
        )
      ];
    };
    checks.x86_64-linux = {
      home = homeConfigurations.shinobu.activationPackage;
      editor = homeConfigurations.shinobu.config.programs.nixvim.build.package;
    };
    homeConfigurations."shinobu" = home-manager.lib.homeManagerConfiguration {
      pkgs = import nixpkgs {
        system = "x86_64-linux";
        config = {
          allowUnfree = true;
          permittedInsecurePackages = [
            "pnpm-10.29.2"
          ];
        };
        overlays = [
          alacritty-theme.overlays.default
          rust-overlay.overlays.default
        ];
      };
      extraSpecialArgs = {inherit inputs;};
      modules = [
        ./home
      ];
    };
  };
}

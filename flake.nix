{
  description = "NixOS and Home Manager configuration for Milo's laptops";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.zst";
    unixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

    home-manager.url = "git+https://github.com/nix-community/home-manager?ref=release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    nix-darwin.url = "git+https://github.com/nix-darwin/nix-darwin?ref=nix-darwin-26.11";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    stylix.url = "git+https://github.com/nix-community/stylix?ref=release-26.11";
    stylix.inputs.nixpkgs.follows = "nixpkgs";

    ## Miscellaneous

    flake-parts.url = "git+https://github.com/hercules-ci/flake-parts";

    import-tree.url = "git+https://github.com/vic/import-tree";

    sops-nix.url = "git+https://github.com/Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "unixpkgs";

    disko.url = "git+https://github.com/nix-community/disko?ref=v1.13.0";
    disko.inputs.nixpkgs.follows = "nixpkgs";

    nixos-hardware.url = "git+https://github.com/nixos/nixos-hardware";
    nixos-hardware.inputs.nixpkgs.follows = "nixpkgs";

    lanzaboote.url = "git+https://github.com/nix-community/lanzaboote?ref=v1.2.0";
    lanzaboote.inputs.nixpkgs.follows = "unixpkgs";
    lanzaboote.inputs.rust-overlay.follows = "rust-overlay";

    srvos.url = "git+https://github.com/nix-community/srvos";
    srvos.inputs.nixpkgs.follows = "nixpkgs";

    ## Libraries

    net.url = "git+https://github.com/0xCCF4/nix-net-lib";
    net.inputs.nixpkgs.follows = "unixpkgs";

    rust-overlay.url = "git+https://github.com/oxalica/rust-overlay";
    rust-overlay.inputs.nixpkgs.follows = "unixpkgs";

    ## Packages

    git-leave.url = "git+https://github.com/mrnossiom/git-leave";
    git-leave.inputs.nixpkgs.follows = "unixpkgs";
    git-leave.inputs.rust-overlay.follows = "rust-overlay";

    git-pages.url = "git+https://codeberg.org/git-pages/git-pages";
    git-pages.inputs.nixpkgs.follows = "unixpkgs";

    helix.url = "git+https://github.com/helix-editor/helix";
    helix.inputs.nixpkgs.follows = "unixpkgs";
    helix.inputs.rust-overlay.follows = "rust-overlay";

    hypixel-bank-tracker.url = "git+https://github.com/pixilie/hypixel-bank-tracker";
    hypixel-bank-tracker.inputs.nixpkgs.follows = "nixpkgs";
    hypixel-bank-tracker.inputs.rust-overlay.follows = "rust-overlay";

    luciole.url = "git+https://github.com/noctalia-dev/luciole";
    luciole.inputs.nixpkgs.follows = "nixpkgs";

    nix-alien.url = "git+https://github.com/thiagokokada/nix-alien";
    nix-alien.inputs.nixpkgs.follows = "nixpkgs";

    tangled.url = "git+https://tangled.org/tangled.org/core?ref=v1.20.2";
    tangled.inputs.nixpkgs.follows = "unixpkgs";

    zen-browser.url = "git+https://github.com/0xc000022070/zen-browser-flake";
    zen-browser.inputs.nixpkgs.follows = "unixpkgs";
    zen-browser.inputs.home-manager.follows = "home-manager";

    ## Files

    wolf-alabaster-helix.url = "git+https://github.com/wolf/alabaster-for-helix";
    wolf-alabaster-helix.flake = false;
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } (
      { ... }:
      {
        systems = [
          "aarch64-darwin"
          "aarch64-linux"
          "x86_64-linux"
        ];
        imports = [
          inputs.disko.flakeModules.default
          inputs.flake-parts.flakeModules.modules
          inputs.home-manager.flakeModules.home-manager

          (inputs.import-tree ./src)
        ];
        flake = { };
        perSystem = { pkgs, ... }: {
          formatter = pkgs.nixfmt-tree;
        };
      }
    );
}

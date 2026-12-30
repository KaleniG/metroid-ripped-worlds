{
  description = "Metroid: Ripped Worlds (2005), on today's Linux";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAll (pkgs: rec {
        metroid-ripped-worlds = pkgs.callPackage ./package.nix { };
        default = metroid-ripped-worlds;
      });

      overlays.default = final: _prev: {
        metroid-ripped-worlds = final.callPackage ./package.nix { };
      };

      # programs.metroid-ripped-worlds.enable = true;
      nixosModules.default = import ./nix/module.nix [ "environment" "systemPackages" ];
      homeManagerModules.default = import ./nix/module.nix [ "home" "packages" ];

      checks = forAll (pkgs: {
        build = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
        shellcheck = pkgs.runCommand "shellcheck" { } ''
          ${pkgs.shellcheck}/bin/shellcheck ${./metroid-ripped-worlds} ${./make-zip}
          touch $out
        '';
      });
    };
}

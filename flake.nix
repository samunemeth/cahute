# Save as ~/Projects/cahute/flake.nix
# Run: git add -N flake.nix && nix build
# Output binary: ./result/bin/p7
{
  description = "Cahute CLI tools for Casio calculators";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      packages = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        rec {
          cahute = pkgs.stdenv.mkDerivation {
            pname = "cahute";
            version = "git";
            src = ./.;

            nativeBuildInputs = with pkgs; [
              cmake
              pkg-config
              (python3.withPackages (ps: [ ps.toml ]))
            ];

            buildInputs = with pkgs; [
              libusb1
            ];

            cmakeFlags = [
              "-DCAHUTE_UDEV=OFF"
              "-DCAHUTE_SDL=OFF"
            ];
          };

          default = cahute;
        }
      );
    };
}

{
  description = "a Zelda64Recomp mod";

  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    recomp.url = "git+https://github.com/N64Recomp/N64Recomp?submodules=1";
    recomp.flake = false;
  };

  outputs = inputs@{ flake-parts, recomp, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ ];
      systems =
        [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" "x86_64-darwin" ];
      perSystem = { self', pkgs, ... }:
        with pkgs;
        let
          modBuildInputs =
            [ self'.packages.recomp-mod-tool libclang gnumake lld ];
        in {
          devShells.default = mkShellNoCC {
            packages = [ self'.formatter nixd ] ++ modBuildInputs;
          };
          formatter = nixfmt-classic;
          packages.default = self'.packages.mod-archive;
          packages.mod-archive = stdenv.mkDerivation {
            src = ./.;
            name = "mm_carterisonline_keepmystuff";
            nativeBuildInputs = modBuildInputs;
            postBuild = ''
              RecompModTool mod.toml build
            '';
            installPhase = ''
              mkdir -p $out/lib
              cp build/*.nrm $out/lib
            '';
          };
          packages.recomp-mod-tool = stdenv.mkDerivation {
            src = recomp;
            name = "RecompModTool";
            nativeBuildInputs = [ cmake makeWrapper ];
            installPhase = ''
              mkdir -p $out/bin
              cp RecompModTool $out/bin
            '';
            postFixup = ''
              wrapProgram $out/bin/RecompModTool \
                --set PATH ${lib.makeBinPath [ unzip zip ]}
            '';
          };
        };
    };
}

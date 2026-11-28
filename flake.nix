{
  description = "Goose Programming Language compiler";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    goose-src = {
      url = "github:aardappel/goose";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      goose-src,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      forAllSystems = nixpkgs.lib.genAttrs systems;

      pkgsFor = forAllSystems (system: import nixpkgs { inherit system; });

    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = pkgsFor.${system};
        in
        {
          default = pkgs.stdenv.mkDerivation {
            pname = "goose";
            version = "unstable";

            src = goose-src;

            nativeBuildInputs = with pkgs; [
              cmake
              ninja
              python3
            ];

            buildInputs = with pkgs; [
              gcc
            ];

            cmakeBuildType = "Release";

            installPhase = ''
              runHook preInstall

              mkdir -p $out/bin

              if [ -f build/goose ]; then
                install -Dm755 build/goose $out/bin/goose
              elif [ -f goose ]; then
                install -Dm755 goose $out/bin/goose
              else
                echo "Goose executable not found!"
                find . -type f -executable
                exit 1
              fi

              runHook postInstall
            '';

            meta = {
              description = "The Goose programming language compiler";
              homepage = "https://aardappel.github.io/goose/";
              license = pkgs.lib.licenses.asl20;
              mainProgram = "goose";
            };
          };

        }
      );
    };
}

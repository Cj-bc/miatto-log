{
  description = "miatto-log: Typst で書かれた PDF のビルド環境";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      # `nix build` で result/master.pdf を生成する
      packages = forAllSystems (pkgs: rec {
        default = pdf;
        pdf = pkgs.stdenvNoCC.mkDerivation {
          pname = "miatto-log";
          version = "0.1.0";
          src = self;

          nativeBuildInputs = [ pkgs.typst ];

          buildPhase = ''
            runHook preBuild
            typst compile --font-path assets/fonts master.typ
            runHook postBuild
          '';

          installPhase = ''
            runHook preInstall
            install -Dm644 master.pdf $out/master.pdf
            runHook postInstall
          '';
        };
      });

      # `nix develop` で typst が使えるシェルに入る
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = [ pkgs.typst ];
        };
      });
    };
}

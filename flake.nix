{
  description = "miatto-log: master.typ を PDF にビルドする";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      forAllSystems =
        f: nixpkgs.lib.genAttrs nixpkgs.lib.systems.flakeExposed (system: f nixpkgs.legacyPackages.${system});
    in
    {
      # `nix build` で result/master.pdf が生成される
      packages = forAllSystems (pkgs: {
        default = pkgs.stdenvNoCC.mkDerivation {
          pname = "miatto-log-pdf";
          version = "0.1.0";
          src = self;

          nativeBuildInputs = [ pkgs.typst ];

          buildPhase = ''
            runHook preBuild
            # Nix サンドボックス内では HOME が書き込めないためキャッシュ先を用意する
            export XDG_CACHE_HOME="$TMPDIR/cache"
            typst compile --font-path assets/fonts master.typ master.pdf
            runHook postBuild
          '';

          installPhase = ''
            runHook preInstall
            install -Dm644 master.pdf "$out/master.pdf"
            runHook postInstall
          '';
        };
      });

      # `nix develop` で typst が使えるシェル
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = [ pkgs.typst ];
        };
      });

      formatter = forAllSystems (pkgs: pkgs.nixfmt-rfc-style);
    };
}

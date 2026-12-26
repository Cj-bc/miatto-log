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
      # typst 本体と、.typ から `@preview/...` で import している外部パッケージ。
      # Nix サンドボックス内ではダウンロードできないため、ここで渡す。
      # import を増やしたり版を変えたりしたら、ここも合わせる
      typstFor = pkgs: pkgs.typst.withPackages (ps: [ ps.rubby_0_10_2 ]);
    in
    {
      # `nix build` で result/master.pdf（フルカラー）、result/master-mono.pdf（一色刷り）、result/cover.pdf（表紙）が生成される
      packages = forAllSystems (pkgs: {
        default = pkgs.stdenvNoCC.mkDerivation {
          pname = "miatto-log-pdf";
          version = "0.1.0";
          src = self;

          nativeBuildInputs = [ (typstFor pkgs) ];

          buildPhase = ''
            runHook preBuild
            # Nix サンドボックス内では HOME が書き込めないためキャッシュ先を用意する
            export XDG_CACHE_HOME="$TMPDIR/cache"
            # フルカラー版と一色刷り版（theme.typ の print 入力で切り替え）
            typst compile --font-path assets/fonts master.typ master.pdf
            typst compile --font-path assets/fonts --input print=mono master.typ master-mono.pdf
            # 表紙・背表紙・裏表紙（cover.typ）
            typst compile --font-path assets/fonts cover.typ cover.pdf
            runHook postBuild
          '';

          installPhase = ''
            runHook preInstall
            install -Dm644 master.pdf "$out/master.pdf"
            install -Dm644 master-mono.pdf "$out/master-mono.pdf"
            install -Dm644 cover.pdf "$out/cover.pdf"
            runHook postInstall
          '';
        };
      });

      # `nix develop` で typst が使えるシェル
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = [ (typstFor pkgs) ];
        };
      });

      formatter = forAllSystems (pkgs: pkgs.nixfmt-rfc-style);
    };
}

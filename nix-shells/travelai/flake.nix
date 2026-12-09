{
  # travel.ai 用 dev shell。
  # .node-version / package.json engines が node 24.11.1 完全一致指定のため、
  # 24.11.1 を含む nixpkgs commit に固定している (nixhub.io で検索)。
  # バージョンを上げるときは新しい commit を nixhub で探して差し替える。
  #
  # pnpm は js/package.json の packageManager (pnpm@12.4.1) に合わせる。
  # pnpm 12 系は nixpkgs では Rust ソースからのビルドで version override が効かず、
  # npm の `pnpm` パッケージは native バイナリを実行時 DL するランチャーで
  # read-only の nix store では動かないため、native バイナリ配布パッケージ
  # `@pnpm/exe.linux-x64` を直接取り込んで autoPatchelf している。
  # バージョンを上げるときは pnpmVersion と hash を差し替える。hash の取得:
  #   nix store prefetch-file https://registry.npmjs.org/@pnpm/exe.linux-x64/-/exe.linux-x64-<ver>.tgz
  description = "travel.ai dev shell (node 24.11.1 / pnpm 12.4.1)";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/af84f9d270d404c17699522fab95bbf928a2d92f";

  outputs = { self, nixpkgs }:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
      nodejs = pkgs.nodejs_24;
      pnpmVersion = "12.4.1";
      pnpm = pkgs.stdenvNoCC.mkDerivation {
        pname = "pnpm";
        version = pnpmVersion;
        src = pkgs.fetchurl {
          url = "https://registry.npmjs.org/@pnpm/exe.linux-x64/-/exe.linux-x64-${pnpmVersion}.tgz";
          hash = "sha256-YU0YvcsSGoRMAmCzFddrc35oc0bAAbjgk/0KkyAsLWs=";
        };
        nativeBuildInputs = [ pkgs.autoPatchelfHook ];
        buildInputs = [ pkgs.stdenv.cc.cc.lib ];
        dontBuild = true;
        installPhase = ''
          install -Dm755 pnpm $out/bin/pnpm
        '';
      };
    in
    {
      devShells.x86_64-linux.default = pkgs.mkShell {
        packages = [ nodejs pnpm ];
      };
    };
}

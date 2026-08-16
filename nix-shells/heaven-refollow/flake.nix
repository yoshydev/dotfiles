{
  # work/heaven-refollow 用 dev shell。
  # Playwright (python) と nixpkgs 提供のブラウザバンドルを固定する。
  # バージョン厳密指定は不要なので nixos-unstable を flake.lock で固定する運用。
  description = "heaven-refollow dev shell (python3 + playwright)";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
    in
    {
      devShells.x86_64-linux.default = pkgs.mkShell {
        packages = [
          (pkgs.python3.withPackages (ps: [ ps.playwright ps.pytest ]))
        ];
        env = {
          # nixpkgs が用意したブラウザを使う（playwright install 不要）
          PLAYWRIGHT_BROWSERS_PATH = "${pkgs.playwright-driver.browsers}";
          PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS = "true";
        };
      };
    };
}

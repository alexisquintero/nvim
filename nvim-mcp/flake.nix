{
  description = "waldnzwrld/nvim-mcp packaged with Nix";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nvim-mcp-src = {
      url = "github:waldnzwrld/nvim-mcp/v0.6.0";
      flake = false;
    };
  };

  outputs = { nixpkgs, nvim-mcp-src, ... }:
    let
      systems = [ "x86_64-linux" "aarch64-darwin" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f system);

      mkNvimMcp = pkgs: pkgs.buildGoModule {
        pname = "nvim-mcp";
        version = "0.6.0";
        src = nvim-mcp-src;
        vendorHash = "sha256-derpfbt3lgQzc0ONoXvWrBtLs/pib1phwPBRzzVFGrI=";

        meta = {
          mainProgram = "nvim-mcp";
        };
      };
    in
    {
      packages = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          nvim-mcp = mkNvimMcp pkgs;
        in {
          default = nvim-mcp;
          inherit nvim-mcp;
        });

      devShells = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in {
          default = pkgs.mkShell {
            packages = [ (mkNvimMcp pkgs) ];
          };
        });
    };
}

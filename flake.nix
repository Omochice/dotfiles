# https://github.com/renovatebot/renovate/issues/29721
# Trick renovate into working: "github:NixOS/nixpkgs/nixpkgs-unstable"
{
  description = "Omochice dotfiles";

  nixConfig = {
    extra-substituters = [
      "https://omochice.cachix.org"
      "https://cache.numtide.com"
      "https://cclens.cachix.org"
      "https://nix-cache.natsukium.com"
      "https://eval-exec.cachix.org"
      "https://vicinae.cachix.org"
    ];
    extra-trusted-public-keys = [
      "omochice.cachix.org-1:d+cdfbGVPgtxxdGSkGf3hhaCdfziMtZ6FSHUWxwUTo8="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "cclens.cachix.org-1:0QUNU6PuVyf+yXOvg3n1rd3FksBoB3s3/Jty50iKRNQ="
      "niks3-1:SoIFTPtiPoCW3/OzUkIBKlLG5znMZfbihlr11XAOles="
      "eval-exec.cachix.org-1:xvopUI7X7+Vt1gaSsWJ0PQFPP66vs8v5iIaz6boxf64="
      "vicinae.cachix.org-1:1kDrfienkGHPYbkpNj1mWTr7Fm1+zcenzgTizIcI3oc="
    ];
  };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixpkgs-unstable";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-utils.url = "github:numtide/flake-utils";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nur-packages = {
      url = "github:Omochice/nur-packages";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mcp-servers-nix = {
      url = "github:natsukium/mcp-servers-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    llm-agents.url = "github:numtide/llm-agents.nix";
    org-babel.url = "github:emacs-twist/org-babel";
    git-surgeon = {
      url = "github:raine/git-surgeon";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    cclens.url = "github:lambdalisue/cclens";
    felis.url = "github:felis-terminal/felis";
    neomacs.url = "github:eval-exec/neomacs";
    neru = {
      url = "github:y3owk1n/neru";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Not following nixpkgs keeps hits on vicinae.cachix.org instead of building Qt locally.
    vicinae.url = "github:vicinaehq/vicinae";
  };

  outputs =
    {
      self,
      nixpkgs,
      nix-darwin,
      home-manager,
      treefmt-nix,
      flake-utils,
      git-hooks,
      nur-packages,
      mcp-servers-nix,
      ...
    }@inputs:
    {
      templates.default = {
        path = ./templates/default;
        description = "Flake with formatting, linting and Renovate, plus Claude Code settings";
      };
    }
    // flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config = {
            allowUnfree = true;
          };
          overlays = [
            (final: prev: { mcp = mcp-servers-nix.overlays.default final prev; })
            (final: prev: { nur = import nur-packages { pkgs = prev; }; })
            (final: prev: import ./pkgs/default.nix { pkgs = final; })
            (final: prev: {
              cclens = inputs.cclens.packages.${final.stdenv.hostPlatform.system}.default;
              llm-pkgs = inputs.llm-agents.packages.${final.stdenv.hostPlatform.system};
              dotfiles-sources = final.callPackage ./_sources/generated.nix { };
              git-surgeon = inputs.git-surgeon.packages.${final.stdenv.hostPlatform.system}.default;
            })
          ];
        };
        treefmt = treefmt-nix.lib.evalModule pkgs (
          { ... }:
          {
            projectRootFile = "flake.nix";
            settings.global.excludes = [
              "**/aqua.yaml"
              "_sources/**"
              # It will update by colima when `colima start`
              "config/colima/**.yaml"
              # They hold a sonictemplate expression instead of the language of their extension
              "config/nvim/templates/json/base-claude.json"
              "config/nvim/templates/json5/base-renovate.json5"
              "config/nvim/templates/nix/base-flake.nix"
            ];
            settings.formatter.rumdl-format.options = [
              "--config"
              "${./config/rumdl/rumdl.toml}"
            ];
            programs = {
              # keep-sorted start block=yes
              deno = {
                enable = true;
                includes = [
                  "*.ts"
                  "*.js"
                ];
              };
              fish_indent.enable = true;
              formatjson5 = {
                enable = true;
                indent = 2;
              };
              keep-sorted.enable = true;
              nixfmt.enable = true;
              rumdl-format.enable = true;
              shfmt.enable = true;
              stylua = {
                enable = true;
                includes = [
                  "*.lua"
                  "*.luau"
                ];
                settings = ./config/stylua/stylua.toml |> builtins.readFile |> fromTOML;
              };
              taplo = {
                enable = true;
              };
              yamlfmt = {
                enable = true;
                settings = {
                  formatter = {
                    type = "basic";
                    retain_line_breaks_single = true;
                  };
                };
              };
              # keep-sorted end
            };
          }
        );
        runHooks =
          hooks:
          git-hooks.lib.${system}.run {
            src = ./.;
            package = pkgs.prek;
            inherit hooks;
          };
        actions-check = runHooks {
          actionlint.enable = true;
          ghalint = {
            enable = true;
            package = pkgs.ghalint;
            entry = "${pkgs.lib.getExe pkgs.ghalint} run";
            files = "^[.]github/workflows/";
            pass_filenames = false;
          };
          zizmor = {
            enable = true;
            files = "^[.]github/(workflows/[^/]+|actions/.+/action)[.]ya?ml$";
          };
        };
        renovate-check = runHooks {
          renovate-config-validator = {
            enable = true;
            package = pkgs.renovate;
            entry = "${pkgs.lib.getExe' pkgs.renovate "renovate-config-validator"} --strict";
            files = "^renovate[.]json5$";
          };
        };
        runAs =
          name: runtimeInputs: text:
          let
            program = pkgs.writeShellApplication {
              inherit name runtimeInputs text;
            };
          in
          {
            type = "app";
            program = "${program}/bin/${name}";
          };
        host =
          if builtins.pathExists ./host.json then
            ./host.json |> builtins.readFile |> builtins.fromJSON
          else
            {
              user = "omochice";
              home = "/Users/omochice";
            };
        update = pkgs.writeShellApplication {
          name = "update";
          runtimeInputs = [
            pkgs.jq
            pkgs.git
            pkgs.nh
          ];
          text = ''
            jq -n --arg home "$HOME" --arg user "$USER" '{home: $home, user: $user}' > host.json
            git add host.json --force
            trap 'git reset -- host.json && rm host.json' EXIT
            nh home switch . --configuration omochice --backup-extension backup
          ''
          + (
            ''
              nh darwin switch . --hostname omochice
            ''
            |> pkgs.lib.strings.optionalString pkgs.stdenv.hostPlatform.isDarwin
          );
        };
      in
      {
        # keep-sorted start block=yes
        apps = {
          # keep-sorted start block=yes
          default = {
            type = "app";
            program = "${update}/bin/update";
          };
          install-check =
            ''
              jq -n --arg home "$HOME" --arg user "$USER" '{home: $home, user: $user}' > host.json
              git add host.json --force
              trap 'git reset -- host.json && rm host.json' EXIT
              nh home switch . --configuration omochice --backup-extension backup "$@"
            ''
            |> runAs "update-script" [
              pkgs.jq
              pkgs.git
              pkgs.nh
            ];
          sync =
            ''
              nvfetcher "$@"
            ''
            |> runAs "sync" [ pkgs.nvfetcher ];
          update = {
            type = "app";
            program = "${update}/bin/update";
          };
          # keep-sorted end
        };
        checks = {
          # keep-sorted start
          actions = actions-check;
          formatting = treefmt.config.build.check self;
          renovate = renovate-check;
          # keep-sorted end
        };
        formatter = treefmt.config.build.wrapper;
        legacyPackages = {
          darwinConfigurations = pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
            omochice = nix-darwin.lib.darwinSystem {
              modules = [ ./config/nix/nix-darwin/default.nix ];
              specialArgs = {
                inherit (host) user home;
              };
            };
          };
          homeConfigurations = {
            omochice = home-manager.lib.homeManagerConfiguration {
              inherit pkgs;
              extraSpecialArgs = {
                inherit (host) user home;
                inherit inputs;
              };
              modules = [
                ./config/nix/home-manager/home.nix
              ]
              ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
                ./config/nix/home-manager/darwin.nix
              ];
            };
          };
        };
        # keep-sorted end
      }
    );
}

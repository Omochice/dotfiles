{
  lib,
  neovim-src,
  pkgs,
}:
let
  stdenv =
    if pkgs.stdenv.hostPlatform.isDarwin then pkgs.clangStdenv else pkgs.useMoldLinker pkgs.clangStdenv;

  moldRC =
    name: env:
    pkgs.runCommandWith {
      inherit name stdenv;
      runLocal = false;
      derivationArgs = env;
    };
  sources =
    "${neovim-src}/cmake.deps/deps.txt"
    |> builtins.readFile
    |> lib.strings.splitString "\n"
    |> builtins.filter builtins.isString
    |> map (builtins.match "([0-9A-Z_]+)_(URL|SHA256) (.+)")
    |> builtins.filter builtins.isList
    |> map (m: {
      "${lib.toLower (builtins.elemAt m 0)}" = {
        "${lib.toLower (builtins.elemAt m 1)}" = builtins.elemAt m 2;
      };
    })
    |> builtins.foldl' lib.recursiveUpdate { };
  deps =
    sources
    |> lib.mapAttrs' (
      name: value: {
        name = "${name}/${baseNameOf value.url}";
        value = builtins.fetchurl value;
      }
    )
    |> pkgs.linkFarm "deps";
  buildpath = builtins.path {
    path = neovim-src;
    name = "neovim-deps-build-path";
    filter =
      path: type:
      let
        list = builtins.filter builtins.isString (builtins.split "/" path);
        base = builtins.elemAt list 4;
      in
      base == "Makefile" || base == "cmake" || base == "cmake.deps";
    recursive = true;
  };
in
moldRC "neovim-deps"
  {
    buildInputs = [
      pkgs.cmake
      pkgs.zig
    ]
    # zig archives libghostty-vt with Apple's libtool on darwin.
    ++ lib.optional stdenv.hostPlatform.isDarwin pkgs.cctools;
  }
  ''
    export ZIG_GLOBAL_CACHE_DIR=$TMPDIR/zig-cache
    cp -a ${buildpath}/* .
    mkdir -p .deps/build
    cp -a ${deps} .deps/build/downloads
    make -j$NIX_BUILD_CORES deps
    cp -a .deps $out
  ''

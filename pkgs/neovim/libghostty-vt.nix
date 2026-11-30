/**
  libghostty-vt at the ghostty revision that neovim's deps.txt pins.

  # Inputs

  `source`
  : The ghostty entry of deps.txt.
*/
{
  lib,
  pkgs,
  source,
}:
let
  src = pkgs.runCommand "ghostty-source" { } ''
    mkdir $out
    tar xzf ${builtins.fetchurl source} -C $out --strip-components=1
  '';
in
pkgs.stdenv.mkDerivation (finalAttrs: {
  pname = "libghostty-vt";
  version = lib.removeSuffix ".tar.gz" (baseNameOf source.url);
  inherit src;

  # zig build would fetch build.zig.zon dependencies over the network, which the sandbox forbids.
  # zig.fetchDeps cannot stand in for it, because zig reads CA certificates only from fixed system paths that the sandbox hides.
  # The zon2nix expression that ghostty ships follows its own build.zig.zon, at the cost of importing from a derivation.
  deps = pkgs.callPackage "${src}/deps/packages.nix" { zig_0_17 = pkgs.zig; };

  nativeBuildInputs = [
    pkgs.gitMinimal
    pkgs.pkg-config
    pkgs.zig
  ]
  ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
    pkgs.cctools
    pkgs.fixDarwinDylibNames
    pkgs.xcbuild
  ];

  # The darwin sandbox does not expose the absolute tool paths that ghostty's build calls.
  postPatch = lib.optionalString pkgs.stdenv.hostPlatform.isDarwin ''
    substituteInPlace src/build/LibtoolStep.zig \
      --replace-fail /bin/cp cp \
      --replace-fail /usr/bin/ranlib ranlib
    substituteInPlace src/build/GhosttyLibVt.zig \
      --replace-fail /bin/ln ln
    substituteInPlace pkg/apple-sdk/native_link.zig \
      --replace-fail /usr/bin/xcrun xcrun
  '';

  dontSetZigDefaultFlags = true;
  zigBuildFlags = [
    "--system"
    "${finalAttrs.deps}"
    "-Dcpu=baseline"
    "-Doptimize=ReleaseFast"
    "-Dapp-runtime=none"
    "-Demit-lib-vt=true"
  ]
  ++ lib.optional pkgs.stdenv.hostPlatform.isDarwin "-Demit-xcframework=false";
})

{
  source,
  tree-sitter-moonbit,
  pkgs,
}:
let
  # callPackage would add override attributes that linkFarm then takes as dependencies.
  sources = import ./deps-txt.nix {
    inherit (pkgs) lib;
    neovim-src = source.src;
  };
  deps = pkgs.callPackage ./deps.nix {
    neovim-src = source.src;
    inherit sources;
  };
  libghostty-vt = pkgs.callPackage ./libghostty-vt.nix { source = sources.ghostty; };
  env =
    if pkgs.stdenv.hostPlatform.isDarwin then pkgs.clangStdenv else pkgs.useMoldLinker pkgs.clangStdenv;
  treesitter-parsers = pkgs.runCommand "treesitter-parsers" { } ''
    mkdir -p $out
    for grammar in ${
      pkgs.lib.concatMapStringsSep " " (
        g: "${pkgs.neovimUtils.grammarToPlugin g}"
      ) pkgs.vimPlugins.nvim-treesitter.allGrammars
    }; do
      for so in "$grammar"/parser/*.so; do
        [ -e "$so" ] && ln -sf "$so" "$out/$(basename "$so")"
      done
    done
    # Custom grammars not in nixpkgs
    for so in "${pkgs.neovimUtils.grammarToPlugin tree-sitter-moonbit}"/parser/*.so; do
      [ -e "$so" ] && ln -sf "$so" "$out/$(basename "$so")"
    done
  '';
in
env.mkDerivation {
  inherit (source) src;
  name = source.pname;
  buildInputs = with pkgs; [
    cmake
    gettext
    libghostty-vt
  ];
  patches = [
    ./patches/delete-rg-executable.patch
  ];
  postPatch = ''
    cp -a ${deps} .deps
    chmod -R +w .deps
  '';
  postInstall = ''
    # Remove default plugins
    rm -f $out/share/nvim/runtime/plugin/gzip.vim
    rm -f $out/share/nvim/runtime/plugin/health.vim
    rm -f $out/share/nvim/runtime/plugin/matchit.vim
    rm -f $out/share/nvim/runtime/plugin/matchparen.vim
    rm -f $out/share/nvim/runtime/plugin/netrwPlugin.vim
    rm -f $out/share/nvim/runtime/plugin/shada.lua
    rm -f $out/share/nvim/runtime/plugin/spellfile.vim
    rm -f $out/share/nvim/runtime/plugin/tarPlugin.vim
    rm -f $out/share/nvim/runtime/plugin/tohtml.lua
    rm -f $out/share/nvim/runtime/plugin/tutor.vim
    rm -f $out/share/nvim/runtime/plugin/zipPlugin.vim

    # Remove ftplugin.vim if exists
    rm -f $out/share/nvim/runtime/ftplugin.vim

    # Install pre-compiled Tree-sitter parsers
    for parser in ${treesitter-parsers}/*.so; do
      ln -sf "$parser" "$out/lib/nvim/parser/$(basename "$parser")"
    done

    # Install Tree-sitter queries from nvim-treesitter
    cp -rn ${pkgs.vimPlugins.nvim-treesitter}/runtime/queries/. $out/share/nvim/runtime/queries/

    # Install Tree-sitter queries for custom grammars
    cp -r ${pkgs.neovimUtils.grammarToPlugin tree-sitter-moonbit}/queries/moonbit $out/share/nvim/runtime/queries/moonbit

    # Create vim alias symlink
    ln -s $out/bin/nvim $out/bin/vim
  '';
  # installPhaseでもビルド走るのでbuildPhaseを潰す
  buildPhase = "true";
}

/**
  Parse neovim's cmake.deps/deps.txt into an attrset keyed by the lower-cased dependency name.

  # Inputs

  `neovim-src`
  : The neovim source tree.

  # Output

  An attrset of `{ url, sha256 }` that `builtins.fetchurl` accepts as is.
*/
{ lib, neovim-src }:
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
|> builtins.foldl' lib.recursiveUpdate { }

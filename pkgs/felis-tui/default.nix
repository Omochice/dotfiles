{
  fetchgit,
  rustPlatform,
}:
rustPlatform.buildRustPackage {
  pname = "felis-tui";
  version = "0.1.0-unstable-2026-12-31";
  # A flake input would be bumped every day and drift away from the patches.
  src = fetchgit {
    url = "https://git.natsukium.com/natsukium/felis-tui";
    rev = "38ec2b7112a7bd01555c3d36027f7876e9249212";
    hash = "sha256-BffGBDlYRP1EJx1uBrjodZZdMZaHcJYS23LFdKhjk5k=";
  };
  cargoHash = "sha256-8RppUJcrDIn/M36tjtW0yi40dbj1Kgc7G205Q+HWoMc=";
  patches = [
    ./patches/session-arg.patch
    ./patches/status-line.patch
  ];
  meta.mainProgram = "felis-tui";
}

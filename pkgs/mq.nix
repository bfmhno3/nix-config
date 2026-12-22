{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  aws-lc,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mq";
  version = "0.12.0";

  src = fetchFromGitHub {
    owner = "harehare";
    repo = "mq";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ieRhpsfh6dGz6QpksaJRFTyv5xt3GZ78HdKe7cRNn7w=";
  };

  cargoHash = "sha256-H7+KiLdah9mrEHqru63wZt9bnNq7/bn+6p0VylxrjE4=";

  # Upstream's package tests the whole workspace. Its reqwest clients require
  # system CA roots, which do not exist in the Nix build sandbox, so every test
  # that constructs a client fails before making a request. Select the release
  # CLI crates explicitly; the remaining members are libraries, benchmarks, and
  # fuzz harnesses.
  doCheck = false;
  cargoBuildFlags = [
    "--package"
    "mq-run"
    "--package"
    "mq-check"
    "--package"
    "mq-crawler"
    "--package"
    "mq-formatter"
    "--package"
    "mq-lint"
    "--package"
    "mq-lsp"
    "--package"
    "mq-test"
    "--features"
    "mq-run/debugger,mq-check/cli,mq-lint/cli"
  ];

  # nixpkgs' aws-lc-sys crate override does not reach vendored-crate builds,
  # while the Rust setup hook still sets AWS_LC_SYS_USE_SYSTEM=1.
  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ aws-lc ];

  meta = {
    description = "jq-like command-line tool for Markdown processing";
    homepage = "https://github.com/harehare/mq";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
  };
})

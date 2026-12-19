{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  aws-lc,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mq";
  version = "0.11.1";

  src = fetchFromGitHub {
    owner = "harehare";
    repo = "mq";
    tag = "v${finalAttrs.version}";
    hash = "sha256-K1ZP+QZwNbF3n/K1p9ECRm2HTx6KKXobNAzf3uQNWT8=";
  };

  cargoHash = "sha256-P8ggYLd2VOnp27yxmkgzAitHvRR8dqVhqcs0stzaljQ=";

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

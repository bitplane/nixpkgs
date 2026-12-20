{
  lib,
  stdenv,
  rustPlatform,
  fetchCrate,
  installShellFiles,
  python3,
  tzdata,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rars-cli";
  version = "0.13.5";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    unpack = false;
    hash = "sha256-RK5n9we4C6dbwU0tIpI4VVKn2XQmFFFJ1WlfNtIULE4=";
  };

  cargoHash = "sha256-Pb/mgY67zCraocWsge+7H50M+6IvNY032fpOPjNGkUg=";

  nativeBuildInputs = [ installShellFiles ];
  nativeCheckInputs = [ python3 ] ++ lib.optional stdenv.hostPlatform.isDarwin python3.pkgs.xattr;
  env.TZDIR = "${tzdata}/share/zoneinfo";

  # The CLI tests use fixtures from the sibling library crate.
  prePatch = ''
    ln -s "$cargoDepsCopy"/source-registry-*/rars-* ../rars
  '';

  postInstall = ''
    installManPage man/*.1
    installShellCompletion --cmd rars \
      --bash completions/rars.bash \
      --fish completions/rars.fish \
      --zsh completions/_rars
  '';

  doInstallCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;
  installCheckPhase = ''
    runHook preInstallCheck
    pushd "$TMPDIR"
    echo "Nixpkgs" > sample.txt
    "$out/bin/rars" a sample.rar sample.txt
    "$out/bin/unrars" t sample.rar
    "$out/bin/rars" x sample.rar out/
    cmp sample.txt out/sample.txt
    popd
    runHook postInstallCheck
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--url"
      "https://crates.io/api/v1/crates/rars-cli"
    ];
  };

  meta = {
    description = "Create, extract, test and repair RAR archives";
    homepage = "https://github.com/bitplane/rars";
    changelog = "https://github.com/bitplane/rars/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.bitplane ];
    mainProgram = "rars";
  };
})

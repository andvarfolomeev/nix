{
  lib,
  stdenv,
  fetchurl,
  unzip,
  python3,
  makeWrapper,
  autoPatchelfHook,
  alsa-lib,
  fontconfig,
  freetype,
  libGL,
  libx11,
  libxext,
  libxi,
  libxrender,
  libxtst,
  wayland,
  zlib,
}:

let
  version = "271.3588.0";
  baseUrl = "https://download.jetbrains.com/language-server/kotlin-server/${version}";

  # bundles its own JetBrains Runtime
  sources = {
    aarch64-darwin = {
      url = "${baseUrl}/kotlin-server-${version}-aarch64.sit";
      sha256 = "db72f02b4a70936133d66ffbe7540bbed1da3740ab4822dc6684edd04e51b296";
    };
    x86_64-linux = {
      url = "${baseUrl}/kotlin-server-${version}.tar.gz";
      sha256 = "0232cf959ff59e138c7ce2e8665018ca4622cad1088d63aa727e5b4f6ce73717";
    };
    aarch64-linux = {
      url = "${baseUrl}/kotlin-server-${version}-aarch64.tar.gz";
      sha256 = "a31835754904fb6286a974bb415edbde971a19fb81646fd431601f57cf33ff52";
    };
  };

  system = stdenv.hostPlatform.system;

  # disabled in the plugin descriptor: the server has no global inspection profile.
  # CanBeParameter makes find references slow on large repos.
  disabledInspections = [ "CanBeParameter" ];
  inspectionsJar = "plugins/kotlin/lib/modules/intellij.kotlin.codeInsight.inspections.jar";
  inspectionsXml = "intellij.kotlin.codeInsight.inspections.xml";
in
stdenv.mkDerivation {
  pname = "kotlin-lsp";
  inherit version;

  src = fetchurl (sources.${system} or (throw "kotlin-lsp: unsupported system ${system}"));

  nativeBuildInputs = [
    makeWrapper
    python3
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ unzip ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    stdenv.cc.cc.lib
    alsa-lib
    fontconfig
    freetype
    libGL
    libx11
    libxext
    libxi
    libxrender
    libxtst
    wayland
    zlib
  ];

  # headless: GUI libs of the runtime may stay unresolved
  autoPatchelfIgnoreMissingDeps = true;

  # .sit is actually a zip
  unpackPhase = lib.optionalString stdenv.hostPlatform.isDarwin ''
    runHook preUnpack
    unzip -q $src
    runHook postUnpack
  '';

  sourceRoot = "kotlin-server-${version}";

  # fails if an inspection is gone after an update
  postPatch = ''
    python3 ${./disable-inspections.py} ${inspectionsJar} ${inspectionsXml} \
      ${lib.escapeShellArgs disabledInspections}
  '';

  dontConfigure = true;
  dontBuild = true;
  # keep signed macOS binaries intact
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/libexec/kotlin-lsp $out/bin
    cp -R . $out/libexec/kotlin-lsp

    # launcher finds lib/ and jbr/ relative to itself: wrap, don't symlink
    makeWrapper $out/libexec/kotlin-lsp/bin/intellij-server $out/bin/intellij-server
    ln -s intellij-server $out/bin/kotlin-lsp

    runHook postInstall
  '';

  meta = {
    description = "Official Kotlin language server by JetBrains, based on IntelliJ IDEA";
    homepage = "https://github.com/Kotlin/kotlin-lsp";
    license = lib.licenses.asl20;
    platforms = builtins.attrNames sources;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "intellij-server";
  };
}

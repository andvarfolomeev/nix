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
  version = "271.4960.0";
  baseUrl = "https://download.jetbrains.com/language-server/kotlin-server/${version}";

  # bundles its own JetBrains Runtime
  sources = {
    aarch64-darwin = {
      url = "${baseUrl}/kotlin-server-${version}-aarch64.sit";
      sha256 = "075d383fb5401de7c57e71599ea141b83e242f1cf73280676bf742ced5169c7e";
    };
    x86_64-linux = {
      url = "${baseUrl}/kotlin-server-${version}.tar.gz";
      sha256 = "97f7b150f2e5fa99ef6839f9aa6c1d2a66a9abcce04b1a6d5ba1379f9ee5ebaf";
    };
    aarch64-linux = {
      url = "${baseUrl}/kotlin-server-${version}-aarch64.tar.gz";
      sha256 = "d65821b18221e2bcdcc6a482d0567ac178c3e3047d3491f2fead9fc23e55bb56";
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

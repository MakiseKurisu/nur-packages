{
  lib,
  stdenv,
  buildDotnetModule,
  dotnetCorePackages,
  fetchFromGitHub,
  fontconfig,
  freetype,
  libGL,
  libice,
  libsm,
  libx11,
  libxcursor,
  libxext,
  libxi,
  libxrandr,
  libxrender,
  libxtst,
  openssl,
  nix-update-script,
  testers,
  xdg-utils,
}:

buildDotnetModule (finalAttrs: {
  pname = "heroesprofile-uploader";
  version = "3.0.0";

  src = fetchFromGitHub {
    owner = "MakiseKurisu";
    repo = "HeroesProfile.Uploader";
    tag = "v${finalAttrs.version}";
    hash = "sha256-WhWBTKyGIqPtuYkVgRGc6VoZCH0726b3Nm+V/EpUIBQ=";
    fetchSubmodules = true;
  };

  dotnet-sdk = dotnetCorePackages.sdk_10_0_1xx;
  projectFile = "Heroesprofile.Uploader.Desktop/Heroesprofile.Uploader.Desktop.csproj";
  testProjectFile = "Heroesprofile.Uploader.Tests/Heroesprofile.Uploader.Tests.csproj";
  nugetDeps = ./deps.json;
  executables = [ "heroesprofile-uploader" ];

  doCheck = true;
  # The upstream xUnit v3 executable uses Microsoft.Testing.Platform rather than
  # the VSTest command-line interface used by the default dotnet check hook.
  checkPhase = ''
    runHook preCheck
    dotnet Heroesprofile.Uploader.Tests/bin/Release/net10.0/${dotnetCorePackages.systemToDotnetRid stdenv.hostPlatform.system}/Heroesprofile.Uploader.Tests.dll
    runHook postCheck
  '';

  buildInputs = [
    stdenv.cc.cc.lib
    fontconfig
  ];

  runtimeDeps = [
    fontconfig
    freetype
    libGL
    libice
    libsm
    libx11
    libxcursor
    libxext
    libxi
    libxrandr
    libxrender
    libxtst
    openssl
  ];

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ xdg-utils ])
  ];

  postInstall = ''
    install -Dm644 packaging/linux/heroesprofile-uploader.desktop \
      $out/share/applications/heroesprofile-uploader.desktop
    substituteInPlace $out/share/applications/heroesprofile-uploader.desktop \
      --replace-fail /usr/bin/heroesprofile-uploader "$out/bin/heroesprofile-uploader"
    install -Dm644 Heroesprofile.Uploader.Desktop/Gui/Assets/app-icon.png \
      $out/share/icons/hicolor/512x512/apps/heroesprofile-uploader.png
  '';

  passthru = {
    tests.version = testers.testVersion { package = finalAttrs.finalPackage; };

    updateScript = nix-update-script { };
  };

  meta = {
    description = "Upload Heroes of the Storm replays to Heroes Profile";
    homepage = "https://github.com/MakiseKurisu/HeroesProfile.Uploader";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.MakiseKurisu ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "heroesprofile-uploader";
  };
})

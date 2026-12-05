{
  lib,
  stdenvNoCC,
  makeWrapper,
  writeText,
  quickshell,
  brightnessctl,
  networkmanager,
  cliphist,
  wl-clipboard,
  hyprsunset,
  wlsunset,
  roboto-flex,
  roboto-mono,
}:
let
  runtimeDeps = [
    quickshell
    brightnessctl
    networkmanager # nmcli
    cliphist
    wl-clipboard
    hyprsunset
    wlsunset
  ];

  # Adds the design's fonts on top of the system configuration (which itself
  # includes the user's ~/.config/fontconfig), so user fonts keep working.
  fontsConf = writeText "material-morph-shell-fonts.conf" ''
    <?xml version="1.0"?>
    <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
    <fontconfig>
      <include ignore_missing="yes">/etc/fonts/fonts.conf</include>
      <dir>${roboto-flex}/share/fonts</dir>
      <dir>${roboto-mono}/share/fonts</dir>
    </fontconfig>
  '';
in
stdenvNoCC.mkDerivation {
  pname = "material-morph-shell";
  version = "0.1.0-dev";

  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [
      ../shell
      ../themes
      ../schema
    ];
  };

  nativeBuildInputs = [ makeWrapper ];

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    share=$out/share/material-morph-shell
    mkdir -p $share
    cp -r shell themes schema $share/

    makeWrapper ${lib.getExe quickshell} $out/bin/material-morph-shell \
      --add-flags "-p $share/shell" \
      --prefix PATH : ${lib.makeBinPath runtimeDeps} \
      --set FONTCONFIG_FILE ${fontsConf}

    runHook postInstall
  '';

  passthru = { inherit quickshell fontsConf; };

  meta = {
    description = "Material 3 dynamic island shell for Wayland, built on Quickshell";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "material-morph-shell";
  };
}

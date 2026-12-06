{
  pkgs,
  self,
  package,
}:
let
  inherit (pkgs) lib runCommand;
  qtTools = pkgs.qt6.qtdeclarative;
  quickshell = package.passthru.quickshell;
  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [
      ../shell
      ../scripts
      ../flake.nix
      ../nix
      ../themes
      ../schema
      ../examples
    ];
  };
  python = pkgs.python3.withPackages (ps: [ ps.jsonschema ]);
in
{
  build = package;

  qmllint = runCommand "material-morph-shell-qmllint" { nativeBuildInputs = [ qtTools ]; } ''
    export HOME=$TMPDIR
    QS_QML_PATH=${quickshell}/lib/qt-6/qml sh ${src}/scripts/qmllint.sh ${src}/shell
    touch $out
  '';

  qmlformat = runCommand "material-morph-shell-qmlformat" { nativeBuildInputs = [ qtTools ]; } ''
    export HOME=$TMPDIR
    status=0
    for f in $(find ${src}/shell -name '*.qml'); do
      if ! qmlformat "$f" | diff -u "$f" - ; then
        echo "not formatted: ''${f#${src}/}" >&2
        status=1
      fi
    done
    [ $status -eq 0 ] && touch $out
  '';

  schemas = runCommand "material-morph-shell-schemas" { nativeBuildInputs = [ python ]; } ''
    python3 ${src}/scripts/validate-schemas.py ${src}
    touch $out
  '';

  nixfmt = runCommand "material-morph-shell-nixfmt" { nativeBuildInputs = [ pkgs.nixfmt ]; } ''
    nixfmt --check ${src}/flake.nix ${src}/nix/*.nix
    touch $out
  '';
}

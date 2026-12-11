{ stdenv, host, overlay, matugen }:

stdenv.mkDerivation {
    name = "dots";
    src = ../../../dots;
    patchPhase = ''
        patchShebangs scripts
    '';
    nativeBuildInputs = [ matugen ];
    buildPhase = ''
        export HOST="${host}"
        export OVERLAY="${overlay}"
        export SOURCE="$src"
        export TARGET="$out"

        scripts/dots copy
        scripts/dots set-theme
    '';
}

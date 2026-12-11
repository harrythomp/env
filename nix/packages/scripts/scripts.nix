{ stdenv, dots }:

stdenv.mkDerivation {
    name = "scripts";
    dontUnpack = true;
    nativeBuildInputs = [ dots ];
    installPhase = ''
        mkdir -p "$out"
        cp -R "${dots}/.local/scripts" "$out/bin"
    '';
}

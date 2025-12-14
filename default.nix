{ lib
, stdenv
, fetchzip
, dpkg
, autoPatchelfHook
, makeWrapper
, xorg
, glibc
, ffmpeg
, SDL2
, alsa-lib
, libglvnd
}:

stdenv.mkDerivation rec {
  pname = "cytrencekiwi";
  version = "1.5.4";

  src = fetchzip {
    url = "https://www.cytrence.com/_files/archives/5418d8_5f6436045f46494eae6cfe9df31eae19.zip?dn=CytrenceKiwi-1.5.4-debian13_amd64.zip";
    sha256 = "ZzyDmgGZuJEWfhE1i2EOKU82OS785KuLaRmeLKPOOms=";
    stripRoot = false;
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    makeWrapper
  ];

  autoPatchelfIgnoreMissingDeps = [
    "libavcodec.so.61"
    "libavformat.so.61"
    "libavutil.so.59"
    "libswscale.so.8"
    "libswresample.so.5"
  ];

  buildInputs = [
    glibc
    xorg.libX11
    xorg.libXext
    ffmpeg
    stdenv.cc.cc.lib
    SDL2
    alsa-lib
    libglvnd
  ];

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x $src/*.deb .
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    # Create directories
    mkdir -p $out/bin
    mkdir -p $out/lib/cytrencekiwi
    mkdir -p $out/share/applications
    mkdir -p $out/share/pixmaps

    # Install main binary and libraries
    cp -r opt/cytrence/kiwi/bin/* $out/lib/cytrencekiwi/

    # Install icon
    cp opt/cytrence/kiwi/cytrencekiwi.png $out/share/pixmaps/

    # Install desktop file
    substitute usr/share/applications/cytrencekiwi.desktop $out/share/applications/cytrencekiwi.desktop \
      --replace "/usr/bin/cytrencekiwi.sh" "$out/bin/cytrencekiwi" \
      --replace "/opt/cytrence/kiwi/cytrencekiwi.png" "$out/share/pixmaps/cytrencekiwi.png"

    # Create wrapper script
    makeWrapper $out/lib/cytrencekiwi/CytrenceKiwi $out/bin/cytrencekiwi \
      --prefix LD_LIBRARY_PATH : $out/lib/cytrencekiwi:${lib.makeLibraryPath buildInputs}

    # Install EULA
    mkdir -p $out/share/doc/cytrencekiwi
    cp opt/cytrence/EULA.txt $out/share/doc/cytrencekiwi/

    runHook postInstall
  '';

  meta = with lib; {
    description = "Cytrence Kiwi - Native-like KVM development tool";
    homepage = "https://cytrence.com";
    license = licenses.unfree;
    maintainers = [ ];
    platforms = [ "x86_64-linux" ];
  };
}

{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  wrapGAppsHook3,
  alsa-lib,
  cairo,
  dbus,
  fontconfig,
  gdk-pixbuf,
  glib,
  glib-networking,
  gsettings-desktop-schemas,
  gtk3,
  libayatana-appindicator,
  libGL,
  libx11,
  libxkbcommon,
  libxcursor,
  libxi,
  libxrandr,
  libsoup_3,
  openssl,
  pulseaudio,
  vulkan-loader,
  wayland,
  webkitgtk_4_1,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "ytm-rs-bin";
  version = "0.4.1";

  src = fetchurl {
    url = "https://github.com/grapedjuice/ytm-rs/releases/download/v${finalAttrs.version}/ytm-rs-${finalAttrs.version}-linux-x86_64.tar.gz";
    hash = "sha256-XqhVMXx/VLEo/ENe4xLPkTXew1FqwXETylRWINCSSjE=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    wrapGAppsHook3
  ];

  buildInputs = [
    alsa-lib
    cairo
    dbus
    fontconfig
    gdk-pixbuf
    glib
    glib-networking
    gsettings-desktop-schemas
    gtk3
    libayatana-appindicator
    libGL
    libx11
    libxkbcommon
    libxcursor
    libxi
    libxrandr
    libsoup_3
    openssl
    vulkan-loader
    wayland
    webkitgtk_4_1
    stdenv.cc.cc.lib
  ];

  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 ytm-rs $out/bin/ytm-rs
    install -Dm644 ytm-rs.desktop $out/share/applications/ytm-rs.desktop
    install -Dm644 ytm-rs.png $out/share/icons/hicolor/256x256/apps/ytm-rs.png
    install -Dm644 LICENSE $out/share/licenses/ytm-rs/LICENSE
    runHook postInstall
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix LD_LIBRARY_PATH : "${
        lib.makeLibraryPath [
          libayatana-appindicator
          libGL
          libx11
          libxkbcommon
          libxcursor
          libxi
          libxrandr
          vulkan-loader
          wayland
        ]
      }"
      --suffix PATH : "${lib.makeBinPath [ pulseaudio ]}"
    )
  '';

  meta = {
    description = "Native YouTube Music client (prebuilt binary)";
    homepage = "https://github.com/grapedjuice/ytm-rs";
    license = lib.licenses.gpl3Only;
    mainProgram = "ytm-rs";
    platforms = [ "x86_64-linux" ];
  };
})

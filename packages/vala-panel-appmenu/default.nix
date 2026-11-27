{ lib
, stdenv
, fetchFromGitHub
, meson
, ninja
, pkg-config
, vala
 , gettext
, gobject-introspection
, gtk3
, libwnck
, xfce
}:

stdenv.mkDerivation rec {
  pname = "vala-panel-appmenu-xfce";
  version = "0.7.8";

  src = fetchFromGitHub {
    owner = "rilian-la-te";
    repo = "vala-panel-appmenu";
    rev = "d4b2300314e6be7b2654d03b8f4a909705146549";
    hash = "sha256-D5wdEtQr9LKuJnU+62IOdsuIbFDqVe1zQxu9hJycg6Y=";
  };

  nativeBuildInputs = [ meson ninja pkg-config vala gettext gobject-introspection ];
  buildInputs = [ gtk3 libwnck xfce.xfce4-panel xfce.xfconf ];

  mesonFlags = [
    "-Dwm_backend=wnck"
    "-Dxfce=enabled"
    "-Dvalapanel=disabled"
    "-Dmate=disabled"
    "-Dbudgie=disabled"
    "-Djayatana=disabled"
    "-Dregistrar=enabled"
    "-Dappmenu-gtk-module=enabled"
    "-Dappmenu-gtk-module:gtk=3"
  ];

  postPatch = ''
    substituteInPlace subprojects/appmenu-gtk-module/src/gtk-3.0/meson.build \
      --replace-fail "join_paths(gtk3.get_variable(pkgconfig:'libdir'),'gtk-3.0','modules')" \
                     "join_paths(get_option('libdir'),'gtk-3.0','modules')"
    substituteInPlace applets/meson.build \
      --replace-fail "join_paths(xp.get_variable(pkgconfig:'libdir'),'xfce4','panel','plugins')" \
                     "join_paths(get_option('libdir'),'xfce4','panel','plugins')"
    substituteInPlace data/meson.build \
      --replace-fail "join_paths(xp.get_variable(pkgconfig:'prefix'),datadir,'xfce4','panel','plugins')" \
                     "join_paths(datadir,'xfce4','panel','plugins')"
  '';

  # XFCE's plugin discovery expects the desktop filename to match the
  # X-XFCE-Module identifier (appmenu-xfce).
  postInstall = ''
    ln -sf appmenu.desktop $out/share/xfce4/panel/plugins/appmenu-xfce.desktop
  '';

  doCheck = false;

  meta = {
    description = "Global application menu plugin and GTK module for XFCE";
    homepage = "https://github.com/rilian-la-te/vala-panel-appmenu";
    license = lib.licenses.lgpl3Plus;
    platforms = lib.platforms.linux;
  };
}

{ pkgs, ... }:

{
  # Match the active system keyboard: standard PC/104, US English only.
  # German/Japanese/Chinese input methods are not currently enabled in the
  # active Fcitx profile; keep language switching out of the XKB layout list.
  services.xserver.xkb = {
    model = "pc104";
    layout = "us";
    variant = "";
  };

  # Keep Mozc and Pinyin engines installed for optional future use;
  # the active Fcitx profile currently contains US English only.
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.addons = with pkgs; [
      fcitx5-mozc
      fcitx5-chinese-addons
      fcitx5-gtk
    ];
  };
}

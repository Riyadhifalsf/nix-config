{ ... }:

{
  # Prevent automatic or manual suspend/hibernate system-wide.
  # GNOME power settings below also disable inactivity-triggered sleep.
  systemd.sleep.extraConfig = ''
    AllowSuspend=no
    AllowHibernation=no
    AllowSuspendThenHibernate=no
    AllowHybridSleep=no
  '';

  # Never suspend the laptop when the lid is closed, on battery or AC.
  # Also ignore lid events while docked or connected to an external display.
  services.logind.extraConfig = ''
    IdleAction=ignore
    IdleActionSec=0
    HandleLidSwitch=ignore
    HandleLidSwitchExternalPower=ignore
    HandleLidSwitchDocked=ignore
  '';
}

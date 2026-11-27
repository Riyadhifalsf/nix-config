{ ... }:

{
  # ASUS firmware exposes a writable battery charge threshold. Keep the
  # battery capped at 80% so AC power can run the laptop after that point.
  services.udev.extraRules = ''
    SUBSYSTEM=="power_supply", KERNEL=="BAT0", ATTR{charge_control_end_threshold}="80"
  '';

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

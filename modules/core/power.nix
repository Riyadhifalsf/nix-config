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

  # Do not let systemd-logind initiate sleep after an idle timeout.
  services.logind.extraConfig = ''
    IdleAction=ignore
    IdleActionSec=0
  '';
}

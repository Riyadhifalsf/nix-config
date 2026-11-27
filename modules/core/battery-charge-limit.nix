{ ... }:
{
  # ASUS VivoBook exposes a writable ACPI battery charge threshold.
  # The adapter powers the laptop while the battery is held at its limit.
  systemd.services.asus-battery-charge-limit = {
    description = "Limit ASUS battery charging to 80 percent";
    wantedBy = [ "multi-user.target" ];
    after = [ "systemd-udev-settle.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      threshold=/sys/class/power_supply/BAT0/charge_control_end_threshold
      for attempt in $(seq 1 15); do
        if [ -w "$threshold" ]; then
          printf '80\n' > "$threshold"
          exit 0
        fi
        sleep 1
      done
      echo "ASUS battery charge threshold is not available: $threshold" >&2
      exit 1
    '';
  };
}

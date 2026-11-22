# Power hooks

Scripts that run when AC is plugged or unplugged. Lives next to the other
dotfiles scripts under `bin/power-hooks/`.

```
bin/power-hooks/
  ac.d/        # executable scripts, run when on AC
  battery.d/   # executable scripts, run when on battery
```

## How it is wired

1. `power-hooks-monitor` (systemd user service) watches `power_supply` udev events.
2. On AC online/offline changes it calls `run-power-hooks ac` or `run-power-hooks battery`.
3. The runner executes every executable file in the matching `*.d` directory, in sorted order.

No root or system udev rules are required — it all runs in your user session (so Hyprland/`hyprctl` work).

Enable once after stow:

```bash
systemctl --user daemon-reload
systemctl --user enable --now power-hooks-monitor.service
```

Manual test:

```bash
run-power-hooks battery
run-power-hooks ac
```

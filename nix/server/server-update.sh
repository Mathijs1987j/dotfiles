# GENERATED from config.org ("Home server / Nightly updates"). Do not edit; edit config.org.
# server-update: run nightly by systemd, as root, and at once by deploy-server.
# Nix defines $user, $home, $repo and $host before this text.
as_user() { runuser -u "$user" -- env HOME="$home" "$@"; }

# 1. What the laptop pushed. --ff-only: the server never makes commits.
as_user git -C "$repo" pull --ff-only --quiet

# 2. Build that commit, as you (instant when deploy-server copied it here).
system=$(as_user nix build --no-link --print-out-paths \
  "$repo#nixosConfigurations.$host.config.system.build.toplevel")

# 3. Use it. A new kernel needs a reboot anyway, so then there is no live
#    switch first: the new system becomes the boot default, and the server
#    reboots into it. Every other change switches at once.
if [ "$(readlink -f "$system/kernel")" != "$(readlink -f /run/booted-system/kernel)" ]; then
  nix-env --profile /nix/var/nix/profiles/system --set "$system"
  "$system/bin/switch-to-configuration" boot
  echo "server-update: new kernel; rebooting into the new system in 10 seconds"
  # In 10 seconds, so this job ends normally first (deploy-server waits for it).
  systemd-run --quiet --on-active=10s "$(command -v systemctl)" reboot
elif [ "$(readlink -f /run/current-system)" != "$system" ]; then
  nix-env --profile /nix/var/nix/profiles/system --set "$system"
  "$system/bin/switch-to-configuration" switch
  echo "server-update: switched to the new system"
else
  echo "server-update: already up to date"
fi

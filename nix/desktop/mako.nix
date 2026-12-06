# GENERATED from config.org ("Desktop / Notifications"). Do not edit; edit config.org.
# nix/desktop/mako.nix: notifications.
{ pkgs, username, ... }:

{
  users.users.${username}.packages = [ pkgs.mako ];
  dotfiles.links.".config/mako/config" = "live/mako/config";

  # mako's own unit (and its D-Bus activation file), started with the
  # session. The only way mako starts: see the prose.
  systemd.packages = [ pkgs.mako ];
  services.dbus.packages = [ pkgs.mako ];
  systemd.user.services.mako.wantedBy = [ "graphical-session.target" ];
}

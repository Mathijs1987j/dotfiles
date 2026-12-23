# GENERATED from config.org ("Desktop / Boot screen"). Do not edit; edit config.org.
# nix/desktop/bootscreen.nix: Plymouth splash and a quiet console.
{ pkgs, ... }:

{
  boot.plymouth = {
    enable = true; # graphical splash and password box
    theme = "abstract_ring";
    themePackages = [
      (pkgs.adi1090x-plymouth-themes.override { selected_themes = [ "abstract_ring" ]; })
    ];
  };

  boot.consoleLogLevel = 3; # only critical kernel messages on screen
  boot.kernelParams = [
    "quiet" # no normal kernel boot messages
    "udev.log_level=3" # udev: errors only
    "rd.systemd.show_status=auto" # systemd status lines only when something is slow or fails
    "fbcon=nodefer" # the console takes the screen at boot, not at the greeter's first frame
  ];
}

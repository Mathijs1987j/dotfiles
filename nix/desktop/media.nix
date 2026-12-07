# GENERATED from config.org ("Media and music"). Do not edit; edit config.org.
# nix/desktop/media.nix: music, video, scores.
{ pkgs, username, ... }:

{
  users.users.${username}.packages = with pkgs; [
    spotify
    mpv # video
    unstable.yt-dlp # downloads; also used by mpv for links
    musescore
    shotcut
    pinta # paint-like
  ];
  dotfiles.links = {
  ".config/mpv/mpv.conf" = "live/mpv/mpv.conf";
  ".config/yt-dlp/config" = "live/yt-dlp/config";
};
}

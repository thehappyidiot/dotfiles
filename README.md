I use [Omarchy](https://omarchy.org/) btw

Setup
1. Install [stow](https://www.gnu.org/software/stow/)
2. Run stow command to symlink into intended directory
```bash
stow bashrc hypr waybar alacritty nvim audio
```
3. `audio` needs its systemd unit enabled once (stow only creates the symlink):
```bash
systemctl --user daemon-reload
systemctl --user enable --now fix-speaker-profile.service
```
   Fixes internal laptop speaker output disappearing after boot / connecting
   an external monitor (HP Spectre x360, sof-hda-dsp mutually-exclusive
   Speaker/Headphones ALSA profiles).

# My-Niri-Dotfiles

<p align="center">
  <img src="https://github.com/user-attachments/assets/07d05cd0-d5dc-4a28-9a35-51bae8f119a0" alt="niri" width="280">
</p>

<img width="1920" height="1080" alt="image" src="https://github.com/user-attachments/assets/7ce6698f-f9b9-451b-97c2-228b5ed0f6e1" />



niri, Noctalia, kitty, foot, fuzzel, fish, fastfetch, fonts, the lyrics player
(Quickshell `sidetune`) and the scripts bound to keys in niri.

    ./install.sh --dry-run        # see what would change
    ./install.sh                  # packages + configs
    ./install.sh --no-packages    # configs only
    ./install.sh --voice-models   # also download voice typing models (~730 MB)

Replaced files are saved in `~/.dotfiles-backup-<date>`.

After changing your live setup, run `./update.sh` to copy it back here.

| Path | What it is |
|---|---|
| `home/` | the files, laid out exactly as in `$HOME` |
| `files.txt` | what `update.sh` collects |
| `exclude.txt` | what it skips |
| `docs/cachy-splash/` | notes and logo generator for the login splash |

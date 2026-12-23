# My-Niri-Dotfiles

<img width="1920" height="1078" alt="Screenshot from 2026-12-23 16-06-58" src="https://github.com/user-attachments/assets/64f7570b-f0c3-4e33-a4e4-3da915c4c103" />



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

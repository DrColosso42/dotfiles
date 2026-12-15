# Dotfiles

Podešavanja za Ubuntu 24.04 + Regolith 3 (i3), bez compositora.

## Instalacija na novom računaru

```bash
git clone https://github.com/DrColosso42/dotfiles.git ~/dotfiles
~/dotfiles/setup.sh
```

Skripta instalira pakete, povezuje podešavanja simboličkim linkovima (stare fajlove sklanja u `~/dotfiles_backup_*`), uključuje korisničke servise i primenjuje sistemska podešavanja. Posle nje odjava i prijava u Regolith sesiju.

Ne prenosi se: SSH privatni ključevi, `~/.claude-kp.env`, `~/.git-credentials`, raspored monitora (`autorandr --save default` posle povezivanja monitora) i pozadina (`nitrogen`).

## Šta je gde

| Folder | Sadržaj |
|---|---|
| `shell/` | `.zshrc`, `.bashrc` |
| `nvim/` | Neovim (LazyVim) |
| `config/` | alacritty, dunst, pipewire, fontconfig, starship, redshift, gromit-mpx |
| `regolith/` | i3 `config.d`, i3xrocks blokovi (zvuk, VPN, ventilator, memorija, temperatura), Xresources |
| `bin/` | `dash-key`, `lock-helper`, popravka prevlačenja tabova, čuvar pozadine |
| `systemd-user/` | korisnički servisi za skripte iz `bin/` |
| `system/` | sysctl, `performance` profil na struji, gašenje nepotrebnih servisa; ThinkPad: thinkfan i punjenje do 80 % |
| `maintenance/` | `odrzavanje` – redovno održavanje (apt, snap, flatpak, firmver, docker, disk) |

`manifest.txt` određuje šta se povezuje: `putanja u repou|putanja u home`.

## Posle izmena na živom sistemu

Tamo gde su podešavanja linkovana, izmene su već u repou. Gde su kopije (stari računar):

```bash
~/dotfiles/update.sh
```

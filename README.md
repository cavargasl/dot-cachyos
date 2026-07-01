# Dotfiles para CachyOS + Hyprland

Dotfiles personales gestionados con [GNU Stow](https://www.gnu.org/software/stow/),
pensados para una instalación limpia de **CachyOS con Hyprland (Noctalia)**.

El repo anterior (`~/dotfiles`) estaba acoplado a [Omarchy](https://omarchy.org/).
Aquí reconstruimos el entorno pieza a pie, reutilizando ideas de ML4W, HyDE, Dank, etc.
cuando convenga.

## Objetivo

En cualquier máquina nueva:

```bash
git clone <repo-url> ~/dot-cachyos
cd ~/dot-cachyos
./setup.sh
```

…y quedar con el mismo entorno (paquetes extra, scripts, keybinds, terminal, shell).

## Cómo funciona Stow

Stow crea **symlinks** desde `~/dot-cachyos/` hacia `~/`:

```
~/.local/bin/launch-webapp     →  ~/dot-cachyos/.local/bin/launch-webapp
~/.config/hypr/config/custom.lua →  ~/dot-cachyos/.config/hypr/config/custom.lua
```

Los cambios se hacen en el repo y se reflejan al instante.

## Diferencias Omarchy → CachyOS

| En Omarchy | En CachyOS | Estado |
|---|---|---|
| `bindd = …` en `.conf` | `hl.bind(…)` en `config/keybinds.lua` | Pendiente |
| `omarchy-launch-browser` | `$BROWSER` / firefox directo | Pendiente |
| `omarchy-launch-or-focus` | script propio con `hyprctl` | Pendiente |
| `omarchy-launch-webapp` | script propio (Firefox PWA / ventana dedicada) | Pendiente |
| `omarchy-cmd-terminal-cwd` | script propio o `hyprctl activewindow` | Pendiente |
| `uwsm-app --` | `uwsm app --` (ya viene en CachyOS) | OK |
| 1Password preinstalado | no viene → instalar Bitwarden | En `setup.sh` |
| Tema Alacritty vía Omarchy | tema standalone en dotfiles | Pendiente |
| `.bashrc` → omarchy rc | `.bashrc` propio | Pendiente |
| `omarchy refresh` | no existe; cuidado con updates de `cachyos-hypr-noctalia` | — |

### Conflicto de keybinds con Noctalia

CachyOS asigna por defecto cosas que en Omarchy usabas distinto:

| Atajo CachyOS | Uso Noctalia | Tu atajo Omarchy |
|---|---|---|
| `SUPER+Return` | Terminal | Terminal (mismo) |
| `SUPER+W` | Browser | Typora (`SUPER SHIFT W`) |
| `SUPER+L` | Bloquear pantalla | Bitwarden (`SUPER SHIFT L`) |
| `SUPER+A` | Historial notificaciones | ChatGPT (`SUPER SHIFT A`) |

Al migrar keybinds conviene añadir un archivo **custom** en lugar de reemplazar
todo `keybinds.lua`, para no pelear con actualizaciones del paquete
`cachyos-hypr-noctalia`.

## Roadmap incremental

1. **Bootstrap** — `setup.sh`, stow, paquetes base (`which`, `stow`, bitwarden…)
2. **Scripts** — `.local/bin/` para launch-or-focus, webapps, terminal-cwd
3. **Keybinds** — `config/custom.lua` con tus atajos de aplicaciones
4. **Alacritty** — tema y fuentes sin depender de Omarchy
5. **Shell** — `.bashrc` / aliases sin `~/.local/share/omarchy/`
6. **Resto** — waybar, temas, autostart, etc.

## Estructura prevista

```
~/dot-cachyos/
├── setup.sh
├── packages.txt          # paquetes extra vía pacman
├── README.md
├── .local/bin/           # scripts de lanzamiento
├── .config/
│   ├── hypr/config/custom.lua
│   └── alacritty/
└── .bashrc
```

## Adoptar config antes de editar

Antes de personalizar un archivo que aún no está en el repo, **cópialo desde la
configuración viva** en `$HOME`, stowéalo, y edita solo la copia del repo.

```bash
./scripts/adopt-config.sh .config/hypr/config/keybinds.lua
```

Skill de Cursor: `.cursor/skills/adopt-config/` (flujo automático para el agente).

## Notas

- **Audio / Bluetooth**: igual que en el repo Omarchy — bloqueo BT en bootstrap,
  volumen al 100% una vez.
- **Updates de CachyOS**: si un `pacman -Syu` sobrescribe archivos en
  `~/.config/hypr/` que no sean symlinks de stow, revisa el diff y vuelve a
  `stow .` o restaura desde git.

---
name: adopt-config
description: >-
  Adopts live system config files into dot-cachyos before editing: copy from
  $HOME (or resolve symlinks), place in the repo at the mirrored path, run stow
  to symlink, then edit only the repo copy. Use when configuring dot-cachyos
  dotfiles, stow, Hyprland, bindings, alacritty, bashrc, or any config not yet
  in the project.
---

# Adopt config before edit (dot-cachyos)

When the user asks to configure something in **dot-cachyos** and the target file
is **not yet in the repo**, never invent config from scratch and never edit
`$HOME` directly. **Adopt first, then edit.**

## Workflow

```
Task Progress:
- [ ] 1. Confirm target path (repo + $HOME)
- [ ] 2. Check if already managed by stow
- [ ] 3. Copy live config into repo
- [ ] 4. Create backup copy (-copy) before symlink
- [ ] 5. Run stow (or stow --adopt)
- [ ] 6. Verify symlink
- [ ] 7. Edit repo copy only
```

### Step 1 — Resolve paths

| Role | Pattern |
|------|---------|
| Repo root | `~/dot-cachyos` |
| Repo file | `~/dot-cachyos/<path-relative-to-home>` |
| Live file | `~/<path-relative-to-home>` |

Example: bindings → `.config/hypr/config/keybinds.lua`

### Step 2 — Already in repo?

If the file exists under `~/dot-cachyos/` **and** `$HOME/<path>` is a symlink
into the repo → skip adoption; edit the repo file.

```bash
readlink "$HOME/.config/hypr/config/keybinds.lua"
# should point into ~/dot-cachyos/...
```

### Step 3 — Copy from live config (mandatory if missing in repo)

**Source priority:**

1. `$HOME/<path>` — current CachyOS/live config (default)
2. If user asks to migrate from Omarchy: `~/dotfiles/<path>` as reference only;
   prefer live CachyOS file unless user explicitly wants the Omarchy version

If `$HOME/<path>` is a symlink, resolve it and copy the **content**, not the link:

```bash
src="$HOME/.config/hypr/config/keybinds.lua"
[[ -L "$src" ]] && src="$(readlink -f "$src")"
mkdir -p "$(dirname ~/dot-cachyos/.config/hypr/config/keybinds.lua)"
cp "$src" ~/dot-cachyos/.config/hypr/config/keybinds.lua
```

Prefer the helper script when available:

```bash
~/dot-cachyos/scripts/adopt-config.sh .config/hypr/config/keybinds.lua
```

### Step 4 — Backup before symlink (mandatory)

Before creating **any** symlink, create a backup copy in the **same directory**
with the suffix `-copy`:

```bash
target="$HOME/.config/hypr/config/keybinds.lua"
cp "$target" "$target-copy"
```

If the file does not exist yet, skip the backup and proceed to stow.

### Step 5 — Stow

From repo root:

```bash
cd ~/dot-cachyos
stow . 2>/dev/null || stow --adopt .
```

Use `--adopt` when the live file still exists in `$HOME` and blocks stow.

### Step 6 — Verify

```bash
ls -la "$HOME/<path>"
# must be symlink → ~/dot-cachyos/<path>
```

Tell the user briefly: path adopted, symlink active, ready to customize.

### Step 7 — Edit

- Edit **only** `~/dot-cachyos/<path>`
- Never edit the `$HOME` copy if it is a symlink
- Do not commit unless the user asks

## Common CachyOS paths

| Config | Live path | Adopt? |
|--------|-----------|--------|
| Keybinds | `.config/hypr/config/keybinds.lua` | ✅ sí |
| Hyprland entry | `.config/hypr/hyprland.lua` | ❌ no (dejar en `$HOME`) |
| Alacritty | `.config/alacritty/alacritty.toml` | ✅ sí |
| Shell | `.bashrc` | ✅ sí |
| Bin scripts | `.local/bin/<script>` | ✅ sí |

## Hyprland keybinds — workflow preferido

Para personalizar bindings, **solo adoptar el archivo original** y editar encima.
No crear archivos overlay ni tocar la entrada de Hyprland.

```
Adoptar:  .config/hypr/config/keybinds.lua  →  stow  →  editar en repo
Dejar:    .config/hypr/hyprland.lua         →  archivo normal en $HOME (sin symlink)
No crear: .config/hypr/config/custom.lua     →  no hace falta
```

`hyprland.lua` ya hace `require("config.keybinds")`; al stowear `keybinds.lua`
los cambios se cargan sin modificar `hyprland.lua`.

Si `stow` no está instalado, crear el symlink a mano:

```bash
cp ~/.config/hypr/config/keybinds.lua \
   ~/.config/hypr/config/keybinds.lua-copy
ln -sf ~/dot-cachyos/.config/hypr/config/keybinds.lua \
       ~/.config/hypr/config/keybinds.lua
```

## Examples

### User: "Configuremos las bindings"

1. File not in repo → adopt `.config/hypr/config/keybinds.lua` from `$HOME`
2. Stow + verify symlink
3. Edit bindings directly in the adopted `keybinds.lua` (add, change, or remove `hl.bind` lines)

### User: "Configura alacritty"

1. Adopt `.config/alacritty/alacritty.toml` from `$HOME`
2. Remove Omarchy-only imports (`~/.config/omarchy/...`) when migrating content
3. Stow, then edit theme/fonts in repo

## Anti-patterns

- ❌ Writing a new config file without copying the live original first
- ❌ Editing `$HOME/.config/...` when it should be stowed
- ❌ Symlinking `hyprland.lua` into the repo when only customizing keybinds
- ❌ Creating `custom.lua` + `require()` in `hyprland.lua` for keybind changes
- ❌ Replacing entire CachyOS config trees when adopting a single file suffices
- ❌ Assuming Omarchy `.conf` bindings work verbatim (CachyOS uses Lua)

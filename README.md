# Larry Likes to Drive

A tiny retro-3D kart racer for Linux. Tux and a few other open-source mascots race a low-poly oval track, PS1-console style: chunky primitive models, low native render resolution upscaled with no smoothing, thick fog instead of real draw distance.

Named after Larry Ewing, who drew the original Tux.

## controls

| Key | Action |
|---|---|
| W / Up | Accelerate |
| S / Down | Brake / reverse |
| A / Left, D / Right | Steer |
| R | Restart the race |

3 laps, first place wins. There's a basic position/lap HUD in the corner.

## the cast

- **Tux** (Linux kernel) — player
- **GNU** (GNU Project)
- **Konqi** (KDE)
- **Wilber** (GIMP)

These are simplified, original low-poly interpretations built entirely from primitive shapes in code, not traced from any project's official artwork.

## running it

Grab the Linux build from [releases](../../releases/latest), make it executable, and run it:

```bash
chmod +x larry-likes-to-drive.x86_64
./larry-likes-to-drive.x86_64
```

## building from source

Needs [Godot 4.7+](https://godotengine.org/download). Open `project.godot` in the editor and hit Play, or export headlessly:

```bash
godot --headless --export-release "Linux" build/linux/larry-likes-to-drive.x86_64
```

## how it's built

Everything is procedural, generated at runtime from GDScript: the track is a ribbon mesh extruded along a parametric ellipse, the karts and riders are assembled from boxes/capsules/cylinders/cones, checkpoints and lap tracking are placed automatically along the same path. No imported 3D models or textures at all.

The retro look comes from rendering the 3D scene into a small fixed-resolution viewport (384x216) and scaling it up with nearest-neighbor filtering, plus flat unshaded vertex-colored materials and heavy fog.

## license

MIT, see [LICENSE](LICENSE).

# Honeybell Farm

[Play in your browser](https://lukaargit.github.io/honeybell-farm/)

Harvest the sparkling vegetables, sell them at Mira's market, then plant new seeds. Water each growing plant and click the cottage to sleep. Spring lasts as long as you like. Refreshing starts a new farm.

Click to interact, or walk with WASD / arrows and press E. Use 1–3 for seeds, 4 for water, H for help and Esc to close a menu.

## Development

Open project.godot with Godot 4.7.2. The Windows launcher expects the engine in godotexe/. To regenerate the art, run node art.js with Node 24.

With the matching Godot export templates installed, run the following from the project root.

```
godot --headless --import
godot --headless --script res://test.gd
godot --headless --export-release Web docs/index.html
```

GitHub Pages serves the checked-in docs directory on main. Commit the refreshed web build with each release.

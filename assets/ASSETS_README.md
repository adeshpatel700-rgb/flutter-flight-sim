# Flight Simulator Assets Guide

This directory contains all game assets. Currently using placeholders - replace with actual assets for production.

## Required Assets

### Models (assets/models/)
- **aircraft_cessna172.glb** - Main aircraft 3D model (~20-50K triangles)
  - Download from: Sketchfab (search "Cessna 172 CC0" or "Small Aircraft")
  - Format: GLTF 2.0 (.glb preferred)
  - Requirements: Include UV maps, should have separate propeller mesh

- **propeller.glb** - Propeller (for animation)
- **cockpit_interior.glb** - Cockpit interior view
- **runway.glb** - Optional: detailed runway markers

### Textures (assets/textures/)
- **skybox_*.png** - Skybox faces (px, nx, py, ny, pz, nz) - 2048x2048 each
  - Download from: Poly Haven (HDRI converted to cubemap)
  
- **grass_terrain.png** - Seamless grass texture - 1024x1024
- **runway_concrete.png** - Runway surface texture
- **cloud_layer.png** - Semi-transparent cloud texture

### Sounds (assets/sounds/)
Engine sounds (MP3 or OGG format):
- **engine_idle.mp3** - Low RPM engine loop (~800 RPM)
- **engine_cruise.mp3** - Mid RPM engine loop (~2200 RPM)
- **engine_high.mp3** - High RPM engine loop (~2700 RPM)

Effect sounds:
- **wind_loop.mp3** - Wind/airflow ambient (loopable)
- **stall_horn.mp3** - Stall warning horn
- **landing_gear_up.mp3** - Gear retraction sound
- **landing_gear_down.mp3** - Gear extension sound
- **flaps_move.mp3** - Flaps servo sound
- **landing_impact.mp3** - Touchdown thud
- **button_click.mp3** - UI button click

### UI Icons (assets/ui/)
- **gear_icon.png** - Landing gear indicator icon
- **flaps_icon.png** - Flaps indicator icon
- **camera_icon.png** - Camera mode icon
- **pause_icon.png** - Pause button icon

## Free Asset Sources

### 3D Models
- **Sketchfab**: https://sketchfab.com/search?q=cessna+172&type=models&licenses=7c23a1ba438d4306920229c12afcb5f9
  - Filter by "Downloadable" and "CC0/CC-BY" licenses
  - Look for GLTF export option

- **Poly Pizza**: https://poly.pizza/ (formerly Google Poly)

### Textures
- **Poly Haven**: https://polyhaven.com/hdris (for skybox)
- **Texture Haven**: https://polyhaven.com/textures (terrain textures)
- **OpenGameArt**: https://opengameart.org/

### Sounds
- **Freesound**: https://freesound.org/
  - Search: "cessna engine", "aircraft engine", "propeller"
  - Search: "wind ambient", "stall horn", "hydraulic"
  - Filter by CC0 license

- **Zapsplat**: https://www.zapsplat.com/ (free with attribution)

## Temporary Placeholder Strategy

Until real assets are added, the game uses:
- **Procedural geometry** for aircraft (enhanced wireframe or low-poly boxes)
- **Gradient skybox** (code-generated)
- **Synthesized audio** (tone generation for engine, white noise for wind)
- **Solid colors** for terrain

## Asset Integration Checklist

- [ ] Download Cessna 172 GLTF model
- [ ] Download skybox HDRI and convert to cubemap
- [ ] Download grass texture
- [ ] Download engine sound loops (idle, cruise, high)
- [ ] Download wind loop sound
- [ ] Download stall horn sound
- [ ] Download gear up/down sounds
- [ ] Download flaps sound
- [ ] Download landing impact sound
- [ ] Download UI button click
- [ ] Place all files in correct directories
- [ ] Run `flutter pub get` to update asset bundle
- [ ] Test asset loading in app

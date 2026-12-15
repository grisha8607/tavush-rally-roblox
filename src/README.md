# Tavush Rally: Apex · v1.0.0

A standalone Roblox Studio rally project with three stages, unbranded rally cars and three-lap events. Choose a solo time trial or race against computer-controlled rivals. This version does not include online matchmaking or races against other human players.

## Play

Download the `Tavush-Rally-Apex-Debed-Fix.rbxlx` asset from the project's [GitHub release](https://github.com/grisha8607/tavush-rally-roblox/releases/tag/v1.0.0). Open it in Roblox Studio and select **Play (F5)**, not Run.

- **Amber Highway**: wet asphalt and an expressway with working streetlights.
- **Debed Pass**: gravel, forest bends and a mountain overlook. This build smooths the running shoulder, improves recovery and keeps the chase camera clear of slopes.
- **Saffron Dunes**: sand, crests and a HUD arrow to the next turquoise flag pair.

Use **WASD / arrows** to drive, **Space** to handbrake, **C** for camera, **Q** to recover, **R** to restart, **M** for garage, and **G** for an automatic demo.

The visuals are procedural. The game uses simplified terrain and car geometry if detailed meshes are unavailable.

## Build from source

Run `python3 pack.py` from the extracted archive. This builds the same `Tavush-Rally-Apex-Debed-Fix.rbxlx` place. No Roblox Studio plug-in is needed to package it. The release asset SHA-256 is `0b8fe4e5f5623789c23e8a727e0f52dd655821f7236272c1af9c473fdfc38d4f`.

Offline tests use Python 3 and the Lua shared library reported by `check.py` (same folder). Run `python3 check.py`, `python3 check-debed-bench.py`, `python3 check_debed_camera.py`, and `python3 check-route-guide.py`. These tests do not replace a Roblox Studio playtest.

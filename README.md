# Tavush Rally 84 · Checkpoint Sprint

A single-player arcade rally prototype by Grigor Apinyan, set on a stylized mountain road inspired by Tavush, Armenia. Drive through four checkpoints in order and finish as quickly as you can.

[![Tavush Rally 84 concept preview](preview.gif)](tavush-rally-demo.mp4)

[Watch / download the MP4](tavush-rally-demo.mp4) · [Download the Studio place](Tavush-Rally-84.rbxlx)

**The clip is a Blender concept preview, not a recording from Roblox Studio.** It uses the detailed [Tavush Rally 84 portfolio car](https://github.com/grisha8607/blender-portfolio#01--tavush-rally-84). The included Studio project builds a lighter, parts-based version without external asset IDs.

## Open in Roblox Studio

1. Download `Tavush-Rally-84.rbxlx` and open it in Roblox Studio.
2. Start **Play** (**F5**), not **Run**. The map appears after the local scripts start.
3. Drive with **WASD** or the arrow keys, brake with **Space**, and press **R** to restart. The timer starts when you cross the start line. The best time lasts until you stop the playtest.

## Source and verification

- `Rally.client.luau` builds the road, checkpoints, car, camera and HUD. The prototype is local to one player; there is no server leaderboard or persistence.
- `pack.py` rebuilds the place XML. `check.py` checks the embedded script and exercises the checkpoint-crossing logic with a Lua 5.4 shared library (the script uses a Lua-compatible subset of Luau).
- The place XML and core crossing logic were checked offline. A Roblox Studio playtest is still needed. This is not a published Roblox experience.

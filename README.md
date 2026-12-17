# BLINDSPOT — playable MVP source

## Windows setup
Extract the contents into `C:\Users\vedha\Desktop\Code\Roblox\Blindspot`.
Install Roblox Studio and Rojo CLI plus its matching Studio plugin. From PowerShell in this directory run `rojo serve`, open a new Baseplate in Studio, and connect using the Rojo plugin. Alternatively run `rojo build -o Blindspot.rbxlx` and open that file in Studio. Disable Workspace.StreamingEnabled for this small prototype so remote CCTV views load reliably. Set the published place maximum player count to 2. Use Studio Test > Server & Clients with 2 clients (not solo Play).

The warehouse and UI are generated at runtime. No external assets are needed. Watcher: aim at a vertical wall, E places, R changes angle. During infiltration Q/E switches feeds and F marks a visible target. On-screen buttons also exist. Intruder: normal Roblox movement, reach either green pad on the east side. A valid mark must maintain visibility for 3 seconds. Roles swap each round. If testing is slow, reduce timers in Config.luau.

## Verification checklist
- Two clients get different roles; preparation lasts 45 seconds.
- Place five cameras; sixth is rejected. Aim at floor or distant walls: rejected.
- Switch CCTV feeds; verify live movement and wall occlusion.
- Mark visible target; break sight before 3 seconds; mark again after cooldown.
- Reach either exit; test timeout and role swap; disconnect a client.

## Limitations
Source has not been executed in Roblox Studio. This is an MVP, not a production release. No lobby matchmaking, blueprint UI, gadgets, ranked mode, persistence, or polished assets. Camera mounts are vertical only, with angle adjustment before placement. Detection uses a conservative circular cone rather than exact viewport edges. Standard Roblox character replication is not hardened against movement exploits; competitive publishing requires additional movement validation. Extra players are spectators without avatars; configure a two-player server. Test mobile input, map balance, and camera streaming before publishing.

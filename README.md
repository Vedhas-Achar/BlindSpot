# BLINDSPOT — playable MVP source

## Windows setup
Extract the contents into `C:\Users\vedha\Desktop\Code\Roblox\Blindspot`.
Install Roblox Studio and Rojo CLI plus its matching Studio plugin. From PowerShell in this directory run `rojo serve`, open a new Baseplate in Studio, and connect using the Rojo plugin. Alternatively run `rojo build -o Blindspot.rbxlx` and open that file in Studio. Disable Workspace.StreamingEnabled for this small prototype so remote CCTV views load reliably. Set the published place maximum player count to 2. Use Studio Test > Server & Clients with 2 clients (not solo Play).

The warehouse and UI are generated at runtime. No external assets are needed. Watcher: aim at a vertical wall, left-click places, right-click changes angle. During infiltration Q/E switches feeds and F marks a visible target. On-screen buttons also exist. Intruder: normal Roblox movement, reach either green pad on the east side. A valid mark must maintain visibility for 3 seconds. Roles swap each round. If testing is slow, reduce timers in Config.luau.

## Verification checklist
- Two clients get different roles; preparation lasts 45 seconds.
- Place five cameras; sixth is rejected. Aim at floor or distant walls: rejected.
- Switch CCTV feeds; verify live movement and wall occlusion.
- Mark visible target; break sight before 3 seconds; mark again after cooldown.
- Reach either exit; test timeout and role swap; disconnect a client.

## Limitations
Source has not been executed in Roblox Studio. This is an MVP, not a production release. No lobby matchmaking, blueprint UI, gadgets, ranked mode, persistence, or polished assets. Camera mounts are vertical only, with angle adjustment before placement. Detection uses a conservative circular cone rather than exact viewport edges. Standard Roblox character replication is not hardened against movement exploits; competitive publishing requires additional movement validation. Extra players are spectators without avatars; configure a two-player server. Test mobile input, map balance, and camera streaming before publishing.

## v0.2 gameplay update
- Watcher: cameras are fixed after placement. Left-click places; right-click cycles the preview angle by 15 degrees. Touch placement buttons remain available.
- Intruder: hold Left Shift to sprint, C to toggle slow sneak movement. Touch buttons toggle sprint/sneak. Stamina drains while moving and recovers when not sprinting; exhaustion clears at 30%.
- Sneak is a speed mode only; no crouch animation, reduced hitbox or sound mechanic yet.
- Test with two clients: mouse placement, preview rotation, fixed CCTV feeds, stamina depletion/recovery, role reset, and original escape/detection wins.
- Runtime testing pending. Merge on a development branch before replacing the working build.

## v0.2.1
Mouse placement controls; remote CCTV panning removed. Sprint and sneak retained.

## v0.3 — Intruder gadgets
Each round gives one use of each gadget: 1 jammer (22 studs, 8 seconds, no charge spent if no camera nearby), 2 smoke (9-stud radius, 7 seconds), 3 stationary avatar decoy (12 seconds). Buttons are also available. Jammed feeds display SIGNAL LOST; smoke blocks server detection geometrically; decoys cannot be marked as real intruders. Gadgets reset each round. Test each gadget, failed marks, expiry and role swaps in two-client Studio. No runtime test performed for this update.

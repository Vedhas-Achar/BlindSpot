# BLINDSPOT v0.4

v0.3 was tested successfully by the user. v0.4 builds with Rojo; Roblox Studio multiplayer testing is still pending.

## Run
```powershell
cd "C:\Users\vedha\Desktop\Code\Roblox\Blindspot"
rojo build -o Blindspot.rbxlx
Invoke-Item .\Blindspot.rbxlx
```
In Studio, use Test > Server & Clients with 2 clients. The map is generated at runtime. Disable Workspace.StreamingEnabled for reliable distant camera views. Configure published servers for two players.

## v0.4 changes
- Two sliding security doors fill existing partition gaps at (-30, 0) and (0, 19). Use the control beside each door. Closed doors block traversal and CCTV raycasts. Closing is rejected while a character occupies the doorway.
- Two paired vent passages cross partitions at (-30, -12) and (30, 18). Sneak with C, approach a grille and press E. Passage is instantaneous; there is no crawl animation or accessible duct interior yet. Blocked destinations are rejected.
- Two enclosed lockers at (-42, 12) and (18, 34). Approach the front and press E to hide; press E again to exit. The character is anchored inside solid cover. Gadgets are unavailable inside. Blocked exits are rejected and can be retried. Results release the occupant; doors and prompts reset each round.
- Native proximity prompts support keyboard, gamepad and touch. During preparation the Watcher can use door controls with E; vents and lockers remain Intruder-only. During infiltration only the Intruder sees interaction prompts. Door positions carry over into infiltration. Server checks phase, role, health, range, cooldown and destination clearance.
- New tuning: InteractionRange=8 studs, InteractionCooldown=0.6 seconds.

## Preparation updates
Watcher can open and close doors with E during camera placement. After placing at least one camera, press R (or tap Start infiltration on touch) to skip the remaining preparation time. The server validates the role, phase and camera count; the normal round transition still handles spawning. You may place all five cameras before starting.

Test with two clients: open/close both doors during preparation; verify vents/lockers cannot be used by Watcher; try R before any camera (no skip), after one camera and after five cameras (skip); verify normal timeout still works and Intruder cannot skip. Check E still switches CCTV feeds during infiltration and repeat after a role swap.

## Preserved controls
Watcher: LMB place, RMB rotate preview, Q/E change feed, F mark. Cameras remain fixed after placement. Intruder: Shift sprint, C sneak, 1 jammer, 2 smoke, 3 decoy. E interacts with the environment. Existing touch buttons remain.

## Two-client acceptance checklist (pending)
1. Confirm preparation, five-camera cap, mouse placement/rotation and fixed feeds. Watcher E must still change feeds.
2. Approach both doors from each side; open, cross and close. Attempt closure with the other avatar in the doorway during a controlled Studio test. Confirm no trapping. Aim a camera through the gap: a closed door must interrupt a mark, an open door must permit detection when visible.
3. Use both vents in both directions. Walking/sprinting must not traverse; sneaking must. Temporarily obstruct an arrival area with an anchored part in Studio and confirm traversal is rejected.
4. Enter/exit both lockers. A mark must break when enclosed; confirm the avatar is not visible through the shell. Gadgets must not consume charges while hidden. Obstruct the exit temporarily: exit is rejected, then works after removing obstruction.
5. Confirm timeout while hidden releases the avatar. Test death/disconnect while hidden and at least two role swaps. Doors start closed; nobody remains anchored after their next spawn.
6. Confirm both green extraction pads, stamina depletion/recovery, all gadget effects and expiry, mark cooldown, and feed switching still work.
7. Try interactions as Watcher, on vents/lockers during preparation, during results, and beyond eight studs (Studio server/remote inspection as needed): no state change. Check Output on server and both clients.
8. Test touch prompts and gamepad interaction, especially locker exit and overlapping vent prompts.

## Files changed from v0.3
Added src/server/EnvironmentManager.luau. Updated server Main for lifecycle and gadget gating, client Main for role-gated prompts and hints, Config for interaction tuning, README and GAME_DESIGN. Map generation, camera placement, detection and gadget modules are preserved.

## Verification and limits
Rojo packaging is not a Luau runtime test. No Studio execution or multiplayer results are claimed. New geometry, avatar sizes, touch layout and competitive balance need the checklist above. No new dependencies. Existing limitations include basic visuals, stationary decoys, speed-only sneak, no lobby/persistence and no hardened movement anti-cheat.

Prompt API and security references: https://create.roblox.com/docs/ui/proximity-prompts and https://github.com/Roblox/creator-docs/blob/main/content/en-us/scripting/security/client-server-boundary.md

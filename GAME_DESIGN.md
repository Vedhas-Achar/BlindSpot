# BLINDSPOT — Roblox Development Plan

## 1. Vision
A competitive 1v1 asymmetric stealth game. The Watcher places surveillance cameras; the Intruder navigates the map without being caught and reaches an extraction point. Strategy, observation and movement matter more than upgrades.

## 2. MVP rules
- Two players, one greybox warehouse map.
- Random initial roles; swap roles after each round.
- Preparation: 45 seconds. Watcher places up to five identical cameras; Intruder waits in a separate briefing area with a map blueprint.
- Infiltration: 180 seconds. Watcher operates one live CCTV view at a time; Intruder moves through the warehouse.
- Watcher manually marks a visible Intruder. Server validates the mark and continuous visibility for three seconds; switching feeds or losing sight resets progress. Invalid marks incur a short cooldown.
- Intruder wins by reaching either of two extraction points; Watcher wins by completing detection or surviving until timeout.
- No gadgets, paid advantages, ranked mode or persistence in the first prototype.
- All timings and quantities are provisional playtest values.

## 3. Development environment
Install Roblox Studio, Git, Rojo CLI and the matching Rojo Studio plugin. Use Cursor, Codex or another AI coding agent with access to the local repository. Create a private Git repository initially. Verify current installation instructions and tool compatibility before setup.

Workflow: specify one feature -> AI edits files -> review diff -> Rojo sync -> Studio multiplayer test -> fix -> commit.

## 4. Proposed repository
```text
Blindspot/
  default.project.json
  README.md
  GAME_DESIGN.md
  AGENTS.md
  src/
    server/
      Main.server.luau
      MatchManager.luau
      CameraManager.luau
      DetectionManager.luau
    client/
      CameraPlacement.client.luau
      Surveillance.client.luau
      UIController.client.luau
    shared/
      GameConfig.luau
  assets/
```
Rojo maps server scripts to ServerScriptService, client scripts to StarterPlayerScripts, and shared modules to ReplicatedStorage. Keep the Studio-authored map outside Rojo-managed folders unless explicitly migrating it. Back up the place file.

## 5. Architecture
- Server owns roles, round state, timers, camera inventory, camera transforms, detection and results.
- Client owns input, placement previews, HUD and local CurrentCamera changes.
- Use RemoteEvents for placement, feed selection, marking and state updates. Validate role, phase, payload, distance, ownership and rate limits on the server.
- Round state machine: Waiting -> Preparation -> Infiltration -> Results -> Reset.
- Clean up cameras, event connections, timers and player state after every round. Handle disconnects and respawns without leaving a stuck match.
- Use strict Luau typing where practical; centralize tuning constants.

## 6. Implementation milestones

### M0 — Setup
Create repository, configure Rojo, connect Studio, and verify a simple server/client script syncs. Write AGENTS.md with coding conventions and game rules.
**Done when:** two Studio test clients join and the synced scripts execute without errors.

### M1 — Match foundation
Implement roles, spawn points, state machine, countdown HUD, extraction triggers, results and role switching. Freeze or isolate the Intruder during preparation. Prevent unauthorized phase transitions.
**Done when:** two players can complete consecutive rounds without cameras, including timeout and disconnect tests.

### M2 — Warehouse greybox
Build walls, crates, corridors, cover and at least two viable routes to two extraction points. Add named spawn and extraction markers. Prevent access outside the map. Avoid a single unavoidable choke point.
**Done when:** both extraction routes are traversable and camera sightlines can be tested.

### M3 — Camera placement
Watcher aims at a surface using raycasting; show a transparent preview, rotate orientation, confirm placement. Server validates allowed surface, bounds, placement distance, camera limit and overlap. Store authoritative camera transforms and IDs.
**Done when:** five cameras can be placed, invalid placements are rejected, and cameras reset between rounds.

### M4 — CCTV interface
Use local Workspace.CurrentCamera with Scriptable camera mode and selected camera CFrame. Add next/previous feed controls, camera index and timer. Restore normal camera and movement on exit/reset. Start with one feed; test distant map streaming before enabling it for larger maps.
**Done when:** Watcher can switch feeds and see the live Intruder; Intruder retains normal controls.

### M5 — Detection
Server checks distance, camera frustum and raycast occlusion against Intruder sample points. Validate manual mark against the currently selected feed, then accumulate continuous valid visibility for the configured duration. Match rendered FOV and server checks, including aspect ratio. Add detection feedback and cooldowns.
**Done when:** visible targets can be caught; targets behind walls, out of range or outside the view cannot; forged requests fail.

### M6 — Playtest and balance
Test with friends. Record role win rates, escape times, camera placement patterns and player feedback. Adjust camera count, range, detection time, map routes and timers. Test exit camping and sprinting through exposed areas.
**Done when:** repeated matches are stable and both roles have meaningful decisions. Aim for roughly balanced win rates, not a rigid target from a tiny sample.

### M7 — Polish and expansion (after MVP)
Add sound, better UI, camera models, mobile controls, accessibility, tutorials, gadgets and new maps. Consider cosmetic monetization and ranked play only after retention and balance are demonstrated. Possible gadgets: temporary camera jammer and decoy; possible camera variants: wide-angle and rotating. Treat these as optional experiments.

## 7. AI agent instructions
- Read GAME_DESIGN.md and existing code before editing.
- Implement only the requested milestone; do not invent new features or dependencies.
- Keep authoritative gameplay on the server. Never trust client-reported hits, wins or inventory.
- Prefer small modules and explicit interfaces. Avoid duplicated state and unnecessary polling.
- Explain changed files, Studio setup steps, assumptions and manual tests.
- Do not claim Studio tests passed unless actually executed.
- Ask before destructive changes; never overwrite the authored map or commit secrets.

### First prompt for the coding agent
> Read this plan. Implement M0 and propose the exact Rojo mapping and setup steps. Create the minimal project skeleton and AGENTS.md. Do not implement camera placement or advanced features yet. List files changed, commands to run, and how to verify synchronization using two Studio clients.

## 8. Test checklist
- [ ] Two clients join; roles and spawns are correct.
- [ ] Preparation and infiltration timers transition correctly.
- [ ] Camera placement rejects invalid surfaces, excess cameras and wrong roles.
- [ ] Feed switching works and camera controls restore after the round.
- [ ] Walls block detection; FOV and range boundaries behave consistently.
- [ ] Manual marking, cooldown and detection reset work.
- [ ] Extraction and timeout award exactly one result.
- [ ] Role swap, disconnect, respawn and repeated rounds clean up correctly.
- [ ] RemoteEvent spam and forged payloads are rejected.
- [ ] Test on target devices before public release.

## 9. Risks and open decisions
- Exit camping: test multiple exits and alternate routes before adding restrictions.
- Watcher boredom: start with active feed switching and manual detection; add remote controls only if needed.
- Client exploits: Roblox clients may inspect replicated objects; server validation reduces cheating but does not guarantee secrecy. Evaluate replication and anti-cheat before ranked play.
- Map streaming may affect distant CCTV views; test early.
- Camera count, exact FOV, range, detection feedback and tie-break rules remain tuning decisions.
- Initial scope is desktop-first for development; mobile support is required before a broad release.

## 10. Estimated schedule
At 2–3 hours per day, budget roughly 2–3 weeks for a basic prototype and 1–2 months or more for a polished initial release. These are planning estimates, not guarantees. Prioritize a playable vertical slice over graphics and monetization.

## 11. Current status
Historical plan above. Current source is v0.4: environment interactions added to the user-tested v0.3 baseline. Rojo build verified; v0.4 Studio multiplayer verification pending. See README for current scope and tests.

## v0.2.1 controls
Left-click places a camera; right-click rotates the placement preview. Cameras remain fixed during infiltration. Q/E switches feeds; F marks.

## v0.3 prototype gadget rules
One charge each of jammer, smoke and stationary decoy; one-second shared cooldown. No loadout selection yet. Cameras remain fixed after placement.

# Visual Control and Runtime Evidence

Project Zomboid's Java/OpenGL presentation can make ordinary Windows capture
look current while actually showing the last composited frame. Borderless mode
does not eliminate this failure.

## Capture order

1. Use Computer Use's current screenshot when it visibly advances with game
   state.
2. If the frame is stale or ambiguous, trigger Steam's F12 screenshot shortcut.
3. Record the UTC time immediately before F12.
4. Run `scripts/Get-PZSteamScreenshot.ps1 -AfterUtc <timestamp>` and inspect the
   returned file.
5. Require a new file with a later timestamp; never reuse the newest old image
   as proof of a current state.

The helper discovers Steam roots and userdata dynamically for app `108600`; do
not hardcode a Steam account directory.

Alt-Tab may force a usable composited frame, but it is a recovery tactic rather
than the primary evidence path. Check focus before sending input after any
Alt-Tab, especially when the user has another game open.

## Input claims

Use short, observable actions. Key-down/key-up duration is required for movement
or other held controls; repeated tap helpers may produce no visible movement.
Validate before/after state or coordinates.

For a requested path or gesture:

- define the intended segments and duration;
- observe at intermediate checkpoints;
- verify displacement and return position when that matters;
- do not infer the path from input calls alone.

If the available control surface cannot sustain a key or cannot expose the
result, say that the action was attempted but not verified.

## Dialogs and overlays

Handle mod approval, save warnings, and other overlays as explicit checkpoints.
Do not click through an approval dialog without the user's intended allow/deny
decision. Persist decisions only when requested or when the agreed test profile
clearly requires it.

## Debug zombie fixture

Exact local Build 42.19 Lua in
`media/lua/client/DebugUIs/DebugContextMenu.lua` shows:

- the debug context menu requires `Capability.UseDebugContextMenu` on a client;
- the `Zombies` submenu adds `Add Zombie` in multiplayer;
- that option sends a one-zombie `/createhorde2` command at the player.

This is an optional fixture path. It requires a right-click plus a stable hover
through a nested submenu, so use it only if the menu can be navigated and the
runtime capability is confirmed. Capture the menu before selection and verify
the spawned zombie afterward. Do not generalize the multiplayer option into an
unverified single-player claim.

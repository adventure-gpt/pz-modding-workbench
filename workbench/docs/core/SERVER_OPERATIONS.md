# Server Operations

Profiles under `profiles/servers/` distinguish persistent production worlds,
reversible integration copies, focused multiplayer tests, and disposable smoke
worlds. Never infer a server's risk class from its name alone.

Before changing a profile, back up its `.ini`, sandbox variables, spawn files,
and save directory. Record exact `Mods=` and `WorkshopItems=` ordering. Never
assume Mod ID order and Workshop ID order are interchangeable.

Diagnostic bundles capture only relevant mod/load-order lines from server INI
files so passwords and unrelated private settings are not copied into the
workbench state.

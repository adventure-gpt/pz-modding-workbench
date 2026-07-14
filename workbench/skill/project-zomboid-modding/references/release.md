# Release Routing

Read workbench `docs/core/RELEASE_PROTOCOL.md` and the mod profile.

Source -> build -> disposable install -> real test -> manifest comparison ->
upload staging -> rollback snapshot -> Git tag -> Workshop/Discord. Keep metadata
and versions aligned. Reject secrets, caches, backups, logs, debug payloads, stale
JARs, and signature sidecars that contradict policy. Never publish from Steam's
download cache.

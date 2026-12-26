# Roblox Studio Doctor

A read-only Roblox Studio plugin that audits common Workspace issues.

> **Status: early MVP.** Findings are heuristics, not proof of bugs. Test in a disposable place before relying on it.

## Checks
- Fully transparent collidable BaseParts.
- Unanchored BaseParts outside character models.
- Parts with a largest dimension of at least 512 studs.
- Duplicate direct-child names under the same parent.

The scanner does not modify your place. Results can be selected in Studio and exported as a local Markdown report.

## Source layout
- `src/Scanner.lua` — diagnostic rules and report generation.
- `src/PluginMain.lua` — toolbar and dock-widget UI.
- `tests/Scanner.spec.lua` — TestEZ-style tests.
- `RobloxStudioDoctor.plugin.lua` — self-contained installable plugin.

## Install
Download `RobloxStudioDoctor.plugin.lua`, open **Plugins → Plugins Folder** in Studio, place the file there, and restart Studio.

## Privacy
No telemetry, network requests, analytics, or uploads. Scanning is read-only.

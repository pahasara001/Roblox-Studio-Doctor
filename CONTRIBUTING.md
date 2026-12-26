# Contributing

Thanks for helping improve Roblox Studio Doctor.

## Ground rules

- Keep the plugin read-only unless a future change is explicitly opt-in and undoable.
- Prefer actionable findings over noisy warnings.
- Never add telemetry or network requests without a clear, documented reason and explicit user consent.
- Do not treat heuristic findings as guaranteed bugs.
- Keep Luau strictness and readability in mind.

## Development workflow

1. Fork the repository.
2. Create a focused branch.
3. Make a small, testable change.
4. Add or update TestEZ tests.
5. Run the manual smoke test below.
6. Open a pull request describing the problem, behavior, and any false-positive risks.

## Manual smoke test

Create a test place containing a fully transparent collidable Part, an unanchored Part outside a character model, a Part with a 600-stud dimension, two sibling Parts with the same name, and a normal anchored Part.

Expected: the first four cases are reported; the normal Part is not. Click each finding and verify the corresponding instance becomes selected. Verify scanning does not change any properties.

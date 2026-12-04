# gifferent

native macOS 14+ menu bar app for recording, editing, and exporting GIFs locally. use `gifferent.xcodeproj` and the shared `gifferent` scheme.

## start here

- use `Sources/` for app, selection, capture, recording, and encoding code. use `Tests/gifferentTests/` for logic and integration and `Tests/gifferentUITests/` for user journeys.
- read only the guidance relevant to the change, in this order when it overlaps: [vision](docs/vision.md), [brand](docs/brand.md), [first release scope](docs/mvp.md), [architecture](docs/architecture.md), [definition of done](docs/definition-of-done.md), [decisions](docs/decisions.md).
- the latest architect decision governs product behavior, final artwork and sound, and release policy. the engineer owns implementation, integration, and CI. ask only about unresolved product choices and pause work that depends on the answer.
- use one working chat and integration owner. reuse the checkout, preserve existing edits, and serialize changes to shared UI state, the Xcode project, signing, and the capture pipeline. leave user chats open during verification.

## make the change

- in implementation plans and explanations, start with the user's experience. describe what they see, what they click or press, and what happens next. cover success, denied permissions, cancellation, errors, or any other errors and how they recover where relevant. include accessibility and cleanup when they affect the experience, then explain the implementation.
- keep the change small and reuse existing code.
- use public APIs and SwiftUI, with small AppKit bridges. check API availability against macOS 14. keep capture and encoding work off the main actor and bound memory and temporary files.
- keep pixels and GIF processing on the Mac. external transfer requires an explicit product decision. keep the approved mark static and follow the brand guide. use lowercase prose for copy, docs, and comments, with exact names and identifiers preserved.
- compare encoder candidates reproducibly and review licenses before bundling. preserve AGPL-3.0-or-later notices, corresponding source, and build materials.

## verify

run the checks that fit the change. see the [development guide](docs/development.md) for the Xcode pin, signing, and test selectors.

| change | command or check |
| --- | --- |
| docs only | `python3 Scripts/check-docs.py` |
| logic or integration | `bash Scripts/test-unit.sh gifferentTests/GIFEditModelTests` (use the affected suite) |
| UI wiring | `bash Scripts/test-ui.sh` with the affected journey selector |
| quality or full local rehearsal | `bash Scripts/quality.sh` or `bash Scripts/ci-local.sh` |

- test at the lowest layer that proves the behavior. use synthetic frames and isolated exports. keep normal app startup out of unit tests so crash cleanup cannot erase a live recording. reuse test builds and results only while their inputs match. preserve UI startup logs and retry only after the environment changes.
- benchmark affected paths against the same machine, OS, power mode, and fixtures. compare time, memory, bytes, and visual quality where relevant.
- merge to `main` only from an up-to-date PR with `quality` and `tests` passing and relevant local UI acceptance on the final candidate. diagnose known CI failures, rerun only transient failures, and hand off after pushing without waiting or polling.
- follow the [release checklist](docs/definition-of-done.md#release). live capture, shortcuts, animated browser paste, and native appearance need real-Mac checks. use the freshly built app for visual checks and PR screenshots.

## docs and handoff

- keep `docs/` for lasting guidance. replace stale rules in place and record lasting rationale and open product choices in [decisions](docs/decisions.md). keep plans and verification summaries in the conversation, issue, or PR, with raw output in ignored local paths or CI. keep distribution records with the release. skip dated reports and design study rounds.
- use Conventional Commits and PR titles, conventional branch names, and the repo templates. report what changed, checks and benchmarks run, privacy or permission impact, and pending acceptance. only check off verified items.

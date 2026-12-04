# definition of done

a feature is complete only when all applicable checks below have evidence. an exception is a recorded product decision, not a silent skip.

## behavior

- the implemented behavior matches [mvp.md](mvp.md), the architect's latest answers, macOS conventions, and the project's file and code conventions.
- success, cancellation, permission denial, disappeared capture targets, encoder failures, disk errors, and cleanup have defined behavior where relevant.
- app copy, accessibility text, documentation, and comments follow the lowercase voice rules in [vision.md](vision.md).
- visible branded surfaces use the architect-approved artwork and usage rules from [brand.md](brand.md). visual review checks menu bar size, light/dark appearance, and reduced motion.

## verification stages

- development feedback uses focused tests and affected quality checks. a small edit does not require a fresh full local suite and another full hosted run. reuse evidence only when relevant inputs remain unchanged.
- merge acceptance requires the `quality` and `tests` checks for the final candidate in CI. docs-only PRs check links and explicitly mapped changes run the affected unit/integration suites. other PRs, pushes to `main`, and manual runs use the full suite. run the relevant deterministic UI acceptance locally on the final candidate and report its result in the PR. UI test runner startup failures are local environment blockers and must be reported; do not describe them as passing.
- development benchmarks cover the changed path. run the complete performance matrix for release candidates and broad pipeline changes.

## verification

- unit tests cover the changed logic: geometry, timing, state transitions, size targeting, setting persistence, and error mapping as relevant.
- integration tests cover the seams touched by the change, including ScreenCaptureKit adapters, frame processing, command-line encoding, metadata, clipboard, and disk export using controlled fixtures or suitable system integration. real-Mac animated clipboard compatibility is checked locally before the first release.
- automated acceptance tests exercise representative end-to-end journeys and each affected UI interaction; exhaustive timing, metadata, and error combinations belong in unit/integration tests. exercise UI interactions with XCTest UI tests locally before merge. provide stable launch arguments and deterministic test fixtures. a real-Mac acceptance pass checks system permission, global hotkeys, multi-display selection, window movement, animated clipboard paste into GitHub, sound, and visual feel before release.
- every existing feature remains covered by its unit, integration, and acceptance tests; run the full suite before merge. a regression gets a focused test.
- build succeeds on the supported deployment target. no new compiler warnings, force unwraps in fallible capture paths, unhandled task failures, or abandoned temporary media. the latest clipboard file follows the bounded retention policy in [architecture.md](architecture.md).

## performance and quality

- for capture, encoding, compression, or UI latency changes, run repeatable benchmarks with the same source fixtures, machine, OS, and power mode. record median and high-percentile time, peak memory, output bytes, and visual comparison. compare at least two credible approaches before committing to an important encoder or pipeline choice.
- measure hotkey-to-ready, stop-to-preview, sustained 60 fps capture, CPU and memory during normal use, and compression time for short and long fixtures. meet the agreed thresholds or document the architect-approved tradeoff.
- validate GIF duration, frame ordering, loop behavior, final dimensions, size, and animation in the destinations used for acceptance.

## tooling and continuous integration

- run `xcrun swift-format format --in-place --recursive .` and `xcrun swift-format lint --strict --recursive .` on Swift sources, or the equivalent commands fixed in repository scripts once the Xcode project exists. CI runs the formatter and fails if it changes tracked files. formatting and linting are required checks.
- use the pinned macOS runner for Swift checks. restore a verified unit test build only when its input fingerprint and runner match. on a miss, use `xcodebuild build-for-testing` once, then run unit/integration tests with `test-without-building`. run UI acceptance locally with the same scripts and stale-build checks. upload `.xcresult` and relevant logs on CI failure.
- pin Xcode and runner versions deliberately. verify bundled CLI checksums, licenses, architecture support, and ad hoc code signatures in release automation. do not put signing credentials in pull-request workflows.

## release

- build from a clean, reviewed commit or tag after the full regression and performance checks pass. verify the destination limits and their scope before publishing.
- download the draft DMG in a browser and install on a clean supported Mac. verify Open Anyway on first launch and check that updating over an older build works. check first-run permission and denial, both global shortcuts, 1×/2× and multi-display selection, moving and resizing a captured window, cursor and overlay exclusion, long-recording warnings, animated GitHub paste, save, editing, compression, crash cleanup, VoiceOver, keyboard navigation, and appearance. check sound if approved and present. record the machine, OS, power conditions, and outcomes with the release candidate.
- verify bundled tools, license texts, notices, corresponding source, and pinned build materials. ad hoc sign the app and nested encoder and verify both signatures and the final DMG checksum. retain the build log, commit, toolchain, checksum, and clean-install results with the release candidate.
- publish with explicit architect approval after the release checks pass. keep release credentials out of the repository and PR workflows.

## documentation and review

- update user-facing instructions and lasting product or engineering guidance in the same change. keep the README short and operational.
- the pull request states what changed, why, tests run, benchmarks run, known limits, and any real-Mac checks pending. the architect reviews new behavior and visual choices.

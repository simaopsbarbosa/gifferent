# development

use Xcode 27.1 (build 27A9275) for local development. open `gifferent.xcodeproj` with the shared `gifferent` scheme. during development, run the tests and quality checks affected by the change:

```sh
bash Scripts/quality.sh
bash Scripts/test-unit.sh gifferentTests/GIFEditModelTests
bash Scripts/test-ui.sh gifferentUITests/MenuBarSmokeTests/testRecordingActionOpensPreviewAndKeepsExportAfterClose
```

selectors run only the named class or method, after building the test bundles. use `gifferentTests/ClassName/testMethod` or `gifferentUITests/ClassName/testMethod`; omit selectors for the full target. UI runs always include a launch preflight.

for a full local rehearsal of the merge gate:

```sh
bash Scripts/ci-local.sh
```

CI reports `quality` and `tests` once per PR update. docs-only PRs check links on Linux and skip XCTest. changes limited to explicitly mapped files run the related suites listed in the workflow summary. shared code, CI, project, and other changes run full checks. keep the mapping in `Scripts/ci-test-plan.py` current when a suite starts covering another component. pushes to `main` and manual runs always use the full suite. feature-branch pushes do not duplicate the PR run. `main` protection requires both checks from an up-to-date PR, including administrator merges. run relevant local UI acceptance on the final candidate and report it in the PR.

`Scripts/ci-local.sh` checks the pinned toolchain, runs the shared quality checks, builds the app and test bundles once, then runs unit/integration and UI acceptance without rebuilding. it stops on failure and stores logs and `.xcresult` bundles under `.build/ci/`. a UI launch preflight runs before the remaining journeys. no signing credentials are needed.

to share a build across focused checks:

```sh
bash Scripts/build-tests.sh
bash Scripts/test-unit.sh --no-build gifferentTests/GIFEditModelTests
bash Scripts/test-ui.sh --no-build gifferentUITests/MenuBarSmokeTests/testLaunchShowsIdleContentAndQuitAction
```

`--no-build` rejects missing or changed source, project, resource, toolchain, or signing inputs. rebuild after those inputs change. test artifacts use `.build/ci/TestDerivedData`, separate from manual app builds. `GIFFERENT_ARTIFACTS_DIR` changes the evidence root. `GIFFERENT_SKIP_TOOLCHAIN_CHECK=1 bash Scripts/ci-local.sh` permits a local diagnostic run with another Xcode; that result does not establish CI compatibility.

UI tests need a logged-in graphical macOS session that permits Xcode automation. scripts check that session, then run one launch test. a failure before any UI case starts records a local bootstrap blocker and stops the remaining suite. subsequent attempts in the same environment fail immediately with the evidence path. after repairing the session/signing policy, use `bash Scripts/test-ui.sh --retry-bootstrap` once to verify the repair. product assertion failures remain failures and do not create an environment blocker. test timeouts bound individual cases; there are no automatic retries to green.

deterministic UI tests use synthetic frames and injected clipboard/save adapters without screen permission. compression journeys start at an encoded fixture preview; separate journeys retain selection, record-to-export, keyboard editing, cancellation, and cleanup coverage. actual menu bar interaction, permissions, shortcut delivery, animated paste, visual feel, and release checks remain real-Mac acceptance gates in [the release checklist](definition-of-done.md#release).

test builds use ad hoc signing by default. when local policy requires the project's configured Apple Development identity, set `GIFFERENT_TEST_DEVELOPMENT_TEAM` consistently for build and test commands. a blocked runner never counts as passing UI acceptance.

for a reliable local Screen Recording permission check, choose an Apple Development team in Xcode's signing settings and run `bash Scripts/build.sh`. unsigned or ad hoc builds may lose the permission association after a rebuild. after enabling access in System Settings, quit and reopen gifferent before checking again. release packaging uses a separate ad hoc build.

hosted unit tests must not run the normal application startup routine: it cleans orphaned recordings and registers global shortcuts. the debug app detects its XCTest host before runtime startup and assigns that host a process-specific temporary workspace. UI fixtures continue using their explicit export directory. this prevents local verification from removing a recording still open in another app instance.

## prepare a release

1. choose **Hotfix** for a patch, **Minor** for a new feature, or **Major** for a breaking change after `1.0`. before `1.0`, use **Minor** for breaking changes and call them out in the notes.
2. in GitHub, open **Actions → Prepare release → Run workflow**, select `main`, and choose the release type. **Hotfix** is the default. the workflow waits for CI on that commit before building. it starts at `0.1.0` for the first release and bumps the highest published stable version thereafter. it puts the chosen version in the app, the DMG filename, and the draft tag. the workflow run number is the app build number.
3. download the DMG from the draft and follow the [release checklist](definition-of-done.md#release). edit the generated notes to describe what changed for users. publish the draft after approval, keeping the tested assets and commit. ship a new version for corrections after publication.

if the build fails, check the Actions log and run it again after fixing the failure. if an upload leaves an incomplete draft, delete that unpublished draft before running it again. the workflow rejects a version already associated with a draft, release, or tag.

for a local rehearsal from a clean checkout, install Rust with `rustup toolchain install 1.85.0 --profile minimal` and run `bash Scripts/package-release.sh 0.1.0 1` with the pinned Xcode selected. the script prints the asset folder under `.build/`. the source archive includes the exact gifferent revision, the pinned Gifski source, and the locked Rust dependencies. run `shasum -a 256 -c SHA256SUMS.txt` from the asset folder to verify both downloads.

to rebuild Gifski from the extracted source archive, open its `gifski/` directory and follow the target, Cargo, and `lipo` commands in `gifferent/Scripts/build-gifski.sh`. use `cargo +1.85.0 build --offline --locked --release --target <target>` there to use the included dependencies.

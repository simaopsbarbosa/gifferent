#!/usr/bin/env python3
"""select PR tests from the files changed by GitHub's merge commit."""

import os
from pathlib import PurePosixPath
import subprocess


HOTKEY_TESTS = ("GlobalHotkeyTests", "HotkeySettingsTests")
PERMISSION_TESTS = ("ScreenRecordingPermissionGuideTests",)
FOCUSED_SOURCES = {
    "Sources/Hotkeys/CarbonHotkeyBackend.swift": HOTKEY_TESTS,
    "Sources/Hotkeys/GlobalHotkeyController.swift": HOTKEY_TESTS,
    "Sources/Hotkeys/HotkeySettings.swift": HOTKEY_TESTS,
    "Sources/Permissions/ScreenRecordingPermissionGuide.swift": PERMISSION_TESTS,
    "Sources/App/GIFClipboard.swift": ("GIFClipboardTests", "RecordingCoordinatorTests"),
}
FOCUSED_TESTS = {
    f"Tests/gifferentTests/{suite}.swift": (suite,)
    for suite in (*HOTKEY_TESTS, *PERMISSION_TESTS, "GIFClipboardTests")
}


def plan(paths):
    suites = set()
    for path in paths:
        if path in {"README.md", "AGENTS.md"} or (
            path.startswith("docs/") and PurePosixPath(path).suffix == ".md"
        ):
            continue
        related = FOCUSED_SOURCES.get(path) or FOCUSED_TESTS.get(path)
        if related is None:
            return "full", ()
        suites.update(related)

    if suites:
        return "focused", tuple(f"gifferentTests/{suite}" for suite in sorted(suites))
    return ("docs" if paths else "full"), ()


def main():
    # compare the tested merge commit to its base parent. keep deletions and
    # both sides of renames visible so a moved file cannot hide a code change.
    changed = subprocess.check_output(
        ["git", "diff", "--name-only", "-z", "--no-renames", "HEAD^1", "HEAD", "--"]
    )
    mode, selectors = plan([os.fsdecode(path) for path in changed.split(b"\0") if path])
    with open(os.environ["GITHUB_OUTPUT"], "a") as output:
        print(f"mode={mode}", file=output)
        print(f"selectors={' '.join(selectors)}", file=output)
    with open(os.environ["GITHUB_STEP_SUMMARY"], "a") as summary:
        print(f"test plan: {mode}", file=summary)
        for selector in selectors:
            print(f"- `{selector}`", file=summary)


if __name__ == "__main__":
    main()

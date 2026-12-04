# decisions and open questions

keep the reasons and constraints that still inform changes. current behavior lives in the [first release scope](mvp.md), [brand guide](brand.md), and [architecture](architecture.md).

## capture and export

- a shortcut registration can succeed even when another app intercepts the chord. ask the user to test each shortcut from another app and clear the warning when gifferent receives it.
- use one copy action that publishes a file attachment because destinations interpret pasteboard data differently. keep one private file attachment across preview closure and app restarts so its clipboard URL stays usable. the next file copy replaces it atomically. the retained file and its temporary replacement are each capped at 512 MiB. see [architecture](architecture.md) for the storage contract.
- animated paste into GitHub is the first-release clipboard compatibility gate. verify it in the target browser on a real Mac.

## timing and compression

- capture targets 60 fps. the default and maximum export rate is 50 fps to avoid 10 ms frame delays that browsers can stretch to 100 ms. the architect accepted higher encoding cost and larger motion GIFs at the 50 fps default. see the [edit model](editing-model.md) for the timing contract.
- use the pinned Gifski CLI for local compression. the encoder comparison favored it for time, command memory, and output size on high-motion content. keep ImageIO for the original GIF. use the manifest-declared Apache-2.0 option for `gif-dispose` 5.0.1 and ship its canonical license text.
- automatic size search uses the visual floor and candidate pairs in [the first release scope](mvp.md) and [architecture](architecture.md). quality 90 is the approved minimum for automatic search. lowering it requires native-size animated review and architect approval.
- use the Apple M2 MacBook Air with 8 GB of memory as the first-release performance reference. record the actual OS, power conditions, and fixture checksums for each comparison. report median and p90 timing.

## distribution

- ship one universal DMG on GitHub Releases. use ad hoc signing for the app and bundled encoder. the DMG is unsigned and unnotarized so releases can ship without a paid Apple developer account. test the macOS Open Anyway flow on the actual download.

## open before release

- confirm the final menu bar artwork and review the preview and filmstrip on a real Mac. optional mark motion and sound need a product decision before implementation.
- verify the full [release checklist](definition-of-done.md#release), including animated GitHub paste and installation from the release DMG with complete notices and corresponding source.

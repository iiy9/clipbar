# Contributing

Bug reports, ideas and pull requests are welcome.

## Report a bug

Open an [issue](https://github.com/iiy9/clipbar/issues/new/choose) and include your macOS version. Check the [limits](README.md#limits) first.

## Change the code

1. Fork the repository and create a branch.
2. Run `./build.sh install`. This replaces the copy in `/Applications` and opens it.
3. Try your change: copy a few texts, open the list with ⌃⌘V, search, and paste one back.
4. Open a pull request that says what changed and how you tried it.

If the panel looks different, run `./Tools/demo.sh` (needs ffmpeg) and commit the new animation.

For a larger change, open an issue first so we can agree on the approach.

`Sources/MenuApp.swift` is the same file in Portbar, Clipbar and Cambar. If you fix something there, say so in the pull request and it will be copied to the others.

## Ground rules

- **Memory only.** Copied text must never be written to disk, logged or sent anywhere.
- **Respect private text.** Anything marked as concealed or transient is skipped.
- Keep it small. No third-party dependencies.

By contributing you agree that your work is released under the [MIT license](LICENSE).

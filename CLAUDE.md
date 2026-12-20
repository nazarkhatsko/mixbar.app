# MixBar

A macOS menu-bar app for sound, microphone and camera: volume, mute and output device per app, the
input device and its mute, and a camera preview (Swift package, SwiftUI + AppKit, Core Audio process
taps, AVFoundation). Architecture, build commands and conventions:
[docs/en/development.md](docs/en/development.md).

- Build and test with `make test` and `make build`; `make run` builds and relaunches the app.
- Every user-facing string goes through `L10n` in `Sources/UI/Strings.swift`, translated in
  `Resources/en.lproj` and `Resources/uk.lproj` (`Localizable.strings`, `InfoPlist.strings`).
- Keep the layering: `Core` is Foundation-only and unit-tested; `Platform` owns Core Audio;
  screens never touch windows or `NSApp`.
- The IOProc in `ProcessTap.render` runs on a real-time thread: no allocations, locks or Swift
  runtime calls that can block.
- Apps nobody touched must keep their normal audio path: only take over a process when its
  settings need it (`AppSettings.needsProcessing`).
- Update the docs in both `docs/en` and `docs/uk` when behaviour or settings change.

## Workflow

- Commit directly to `main`; `main` must always build and pass `make test`.
- One logical change per commit.
- Release by pushing a `v*` tag (`git tag -a v0.2.0 -m "MixBar 0.2.0"`); `release.yml` builds and
  publishes the DMG and ZIP.

## Commit messages

[Conventional Commits](https://www.conventionalcommits.org/), as in
[nazarkhatsko.github.io](https://github.com/nazarkhatsko/nazarkhatsko.github.io):

```
<type>(<optional scope>): <subject>

<optional body: what changed and why>

<optional trailers>
```

| Type | Use for |
|---|---|
| `feat` | New feature or visible behaviour |
| `fix` | Bug fix |
| `perf` | Performance improvement |
| `refactor` | Code change with no visible effect |
| `style` | Code formatting only |
| `test` | Tests only |
| `docs` | README, docs/, CLAUDE.md, comments |
| `build` | Package.swift, scripts, Makefile, Info.plist, signing |
| `ci` | GitHub Actions workflows |
| `chore` | Anything else: `.gitignore`, repo housekeeping |
| `revert` | Reverting an earlier commit |

- Scope: optional, lowercase, one word — `mixer`, `audio`, `devices`, `ui`, `l10n`, `release`.
- Subject: English, imperative ("add", not "added"), lowercase start, no trailing period.
- Header: 72 characters at most.
- Body: wrap at 72; explain *why* when it is not obvious; `- ` bullets for a larger change.
- End with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>` when Claude wrote the change.

Examples:

```
feat(mixer): pick an output device per app
fix(audio): stop the headset microphone leaking into the output
docs: explain the System Sounds row
```

# Changelog: Flutter

## 2.2.0

- F6: a repository with several apps keeps them in `apps/` and shared code in `packages/`.
  The rules are installed once, in the folder that holds `apps/`, and the check looks into
  every app and package. Projects with one app: nothing changes.
- S10, new: no exceptions. Code that already breaks a rule is listed in
  `.ai/deviations.txt` with a fix date, and `regulations.sh check` fails once the date has
  passed. A project without such code needs no file.
- The workflow template now looks for updates once a month and no longer repeats the check
  on `main` after a merge. A project's own workflow file is not changed by an update. To
  follow, copy both changes from `templates/regulations.yml`.
- What a project has to do: run `regulations.sh check` after the update and add what it
  lists.

## 2.1.0

New rules S9 and F6 name the folders and files a project has. `regulations.sh check` now
fails when one is missing, and prints which.

- S9, for every project: `AGENTS.md`, `CLAUDE.md`, `README.md`, `.gitignore`,
  `docs/decisions/` and `docs/upcoming-features/`.
- F6, for every Flutter app and package: `pubspec.yaml`, `analysis_options.yaml`, `lib/`,
  `test/architecture/` and `.fvmrc`. An app (with `lib/main.dart`) also has
  `lib/features/` and `pubspec.lock`; a package has `lib/src/`.
- A path counts in the folder that holds the rules or at the root of the repository.
- What a project has to do: run `regulations.sh check` after the update and add what it
  lists. Most projects already have everything.

## 2.0.1

No rule changes, and a project has nothing to do.

- `regulations.sh update` no longer goes back to an older release by itself. It stops and
  says so. `regulations.sh update <version>` still installs any version you name.

## 2.0.0

The rules work the same in every major AI tool, and take up less of each session.

- **The rules moved into `AGENTS.md`**, as one marked block. ChatGPT Codex, Antigravity,
  Grok Build, OpenCode and Copilot read that file by themselves. `.ai/regulations/common.md`
  and `.ai/regulations/flutter.md` are gone.
- **`CLAUDE.md` only needs the line `@AGENTS.md`**, and Gemini CLI a small setting. The
  installer adds both when they are missing.
- **New numbers:** S1 to S8 for the shared rules, F1 and up for Flutter, so they do not clash
  with a project's own sections.
- **Removed from the shared rules:** everything about one package: the boilerplate as a base
  and its list of base classes. A project that uses it says so in its own `AGENTS.md`.
- **New in S8:** `AGENTS.md` is the one rule file and stays short; a wrong or missing rule is
  reported, not worked around. S7 is shorter; the steps in `package-updates.md` are the same.
- **`regulations.sh check`** also fails when `AGENTS.md` is over 24,000 bytes, where a tool
  would cut it off.

**From 1.0.0** the update can't run by itself: remove `.ai/regulations/`, then install again
(`docs/SETUP.md` in the regulations repository).

## 1.0.0

The first release. It holds the rules already in force in the Flutter projects, and adds
none.

- `common.md` and `flutter.md`: the shared and the Flutter rules. `CLAUDE.md` loads both.
- `package-updates.md` and `review-prompt.md`: read when needed.
- `check_dart.sh`: formats and analyzes Dart while Claude Code works.
- `function_length_test.dart`: one test in place of three slightly different ones. It
  reads `rules.max_function_lines` and `function_length.paths` in `.ai/constraints.yaml`.
- `check_claude_review.sh`: fails when a Claude review did not happen.
- `regulations.sh`: checks and updates these files.

# Changing the rules

## Making the rules better

Start from something that happened: a mistake that got through, a rule an agent ignored, a
rule that cost time. Write it down with the "Improve a rule" issue form, without project
details. Then choose the first of these that solves it:

1. **Remove** the rule, if a check already enforces it or nobody needs it.
2. **Add a check**, a test or a script. It works for every AI tool and costs no reading.
3. **Reword** the rule, shorter and with the exact file, command or number.
4. **Move** it to a document that is read only when needed.
5. **Add** a rule. Each rule file has a size limit (`tests/run.sh`), so something else may
   have to go.

Once a month, with the package updates, go through the open issues and release what was
decided. After a release, look in the next pull requests whether the mistake is gone.

## Change a rule

1. On a branch from `main`, change the rule or file:
   - for every platform: `rules/common.md` or `files/`;
   - for one platform: `platforms/<platform>/rules.md` or `platforms/<platform>/files/`.
2. Raise `VERSION` and add a section to `CHANGELOG.md`, newest first, in the folder of each
   platform that the change reaches. A shared change reaches **all** of them:

   ```
   ## 1.1.0

   - What changed, and what a project has to do.
   ```

3. Open one pull request into `main`. CI fails if a platform's rules or files changed
   without a new version.
4. After the merge, the releases appear by themselves, for example `flutter-v1.1.0`.

| Change | Version |
| --- | --- |
| Clearer wording, same rule | patch, 1.0.1 |
| A new or changed rule that existing code already meets | minor, 1.1.0 |
| A rule that makes projects change code | major, 2.0.0 |

## A new platform

On a work branch, add a folder, for example `platforms/web/`, with `rules.md`, the
platform's checks under `files/`, `VERSION` with `1.0.0`, and `CHANGELOG.md`. The folder's
name becomes the release's name.

## What must not go into rules or files

- **Workflow files.** A project's own token can't update them, so the update would fail.
  Projects keep small workflow files that call the copied scripts.
- **Anything about one project**, such as its name, folders of its own, packages or
  classes. That belongs in the project's `AGENTS.md`.
- **Client names, private project details or secrets.** This repository is public,
  pull requests included.
- **Anything a project has to edit.** Its check would fail. Settings stay in the project.

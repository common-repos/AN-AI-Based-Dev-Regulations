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

## A rule of one platform

1. Branch from the platform branch, such as `flutter`, and change `rules/<platform>.md` or a file under
   `files/`.
2. Raise `VERSION` and describe the change in `CHANGELOG.md`, newest first:

   ```
   ## 1.1.0

   - What changed, and what a project has to do.
   ```

3. Open a pull request into the platform branch. CI fails if `rules/` or `files/` changed without a
   new version.
4. After the merge, the release appears by itself, for example `flutter-v1.1.0`. Projects
   ask for it within a day.

| Change | Version |
| --- | --- |
| Clearer wording, same rule | patch, 1.0.1 |
| A new or changed rule that existing code already meets | minor, 1.1.0 |
| A rule that makes projects change code | major, 2.0.0 |

## A shared rule

1. Change it on `main`, through a pull request.
2. Then bring it to **every** platform branch: branch from the platform branch, merge
   `main` into it, raise `VERSION`, describe the change, and open a pull request.

Never change a shared file on a platform branch: the next merge from `main` would conflict.

## A new platform

1. Create the branch from `main`, for example `web`.
2. On a work branch, add `rules/web.md`, the platform's checks under
   `files/`, `VERSION` with `1.0.0`, and `CHANGELOG.md`.
3. Open a pull request into the new branch. The file name, the branch name and the
   release name must match.

## What must not go into `rules/` or `files/`

- **Workflow files.** A project's own token can't update them, so the update would fail.
  Projects keep small workflow files that call the copied scripts.
- **Anything about one project**, such as its name, folders of its own, packages or
  classes. That belongs in the project's `AGENTS.md`.
- **Client names, private project details or secrets.** This repository is public,
  pull requests included.
- **Anything a project has to edit.** Its check would fail. Settings stay in the project.

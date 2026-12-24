# Updating packages

Once a month, and at once when a security notice affects a package we use. Never mixed
with other work. Pull requests from Dependabot are input to these steps, not updates that
are ready to merge.

**1. Look, and change nothing yet.** List the outdated packages, read the changelog of
each direct one, and try the update on a local branch. Then sort each package:

| Group | When | What happens |
| --- | --- | --- |
| **Safe** | Everything passes without touching the code | Goes on the list for approval |
| **Adjustable** | Our code needs a change; every feature and public API stays as before | Goes on the list, with the change it needs |
| **Blocked** | Any line of the list below is true | Not worked on; reported |

A package is **blocked** when updating it would:

- change or remove a feature, or leave an error we can't fix;
- break a public API, or force the projects or clients that use it to change;
- need a test removed, skipped or made weaker;
- need a version override, or a version another package refuses;
- need a newer version of the language, the framework, the database or a supported device;
- change a database schema or data already stored;
- ask for a new permission, change the licence, or break the size budget;

or when the package is discontinued, or we can't check the result.

**2. Ask once.** The agent shows the safe and adjustable packages: old and new version,
the code that changes, and the risk. It starts after the human confirms.

**3. Update.** Small updates go together in one pull request. A major version gets its
own, with the packages that must move with it. Commit the lock files with it.

**4. Check.** Run all the project's checks, with the existing tests passing. A test may
follow a renamed API; what it expects may not change. The pull request lists what CI
can't see and a person must try. If an update turns out to be blocked half-way, take it
out and report it.

**5. Report what is blocked**, and leave the old version in place. For each one:

- what breaks and why, with a link to the source;
- its impact and reach: features, files, and who uses them;
- what happens if we don't update, and by when it matters;
- one or more solutions, with cost and risk, and the one recommended.

The human decides. Until then no work is done on it.

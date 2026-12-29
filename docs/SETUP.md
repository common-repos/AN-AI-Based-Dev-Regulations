# Using the rules in a project

## Add a project

**1. Allow the update pull requests.** In the project, open Settings > Actions > General
and turn on "Allow GitHub Actions to create and approve pull requests". If it is greyed
out, turn it on in the organization's settings first, in the same place.

**2. Install the rules** on a new branch of the project, from a clone of this repository:

```
scripts/install.sh flutter ../my-project
```

**3. Finish by hand:**

- The script put the shared rules into `AGENTS.md`, between two marker lines. Outside them,
  remove every rule that the block now holds, so each rule has one home.
- Move what only `CLAUDE.md`, `GEMINI.md` or another tool's file said into `AGENTS.md`.
  `CLAUDE.md` keeps the line `@AGENTS.md`.
- `AGENTS.md` may hold 24,000 bytes at most. Move longer guidance into a document and name
  it there, with the moment to read it.
- If the project was made from a template that also holds these files, tell the template
  tool to skip them. They must come from one place only.
- Run `.ai/regulations/regulations.sh check`, commit, and open a pull request.

If the rules live in a subfolder of the project, set `working-directory` in
`.github/workflows/regulations.yml`.

**Several Flutter apps in one repository:** put them in `apps/`, and install the rules once,
in the folder that holds `apps/`.

**Two platforms in one repository**, such as a Flutter app in `client/` and Firebase
functions in `functions/`: install each platform in its own folder. GitHub runs workflows
only from the repository's root, so move each folder's `regulations.yml` there under its
own name, such as `regulations-client.yml`, with its own `name:` and `working-directory`.
Each copy opens its own update pull request, from its own branch.

## When a new release appears

The project's `Regulations` workflow looks on the first of each month. To look at once,
for example after a security fix, open the project's
Actions tab, choose Regulations, and press **Run workflow**. If there is a newer release,
it opens a pull request:

1. Press **Approve workflows to run**. GitHub holds CI on pull requests from its own token.
2. Read what changed. For a new major version, the project's code may have to change
   first; do that on the same branch.
3. Merge when CI is green.

Closing the pull request declines that release. The next release asks again.

## When the check fails

| Message | What to do |
| --- | --- |
| `edited` or `missing` | Undo it with `git checkout -- <file>`. For the shared rules, undo it between the markers in `AGENTS.md`. To change the rule itself, change it here. |
| `unknown` | Move the file out of `.ai/regulations/`. Project rules belong in `AGENTS.md`. |
| `too long` | Move a part of the project's own text into a document. |
| `missing: <path> (…structure/…)` | Add the folder or file that the rules ask for. |
| `overdue` | Fix the code that `.ai/deviations.txt` names, and remove its line. Only the human may give a new date. |
| `unreadable` | Complete the line in `.ai/deviations.txt`, as the message shows. |
| `not loaded` | Do what the message says, so that the tool finds the rules. |
| Could not open the pull request | Allow it (step 1 above). |

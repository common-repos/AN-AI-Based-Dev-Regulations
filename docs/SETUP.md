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

- Add the two `@.ai/regulations/…` lines that the script prints to `CLAUDE.md`.
- Remove the rules from the project's `AGENTS.md` that the copied files now hold, so each
  rule has one home. The project's own rules stay there.
- If the project was made from a template that also holds these files, tell the template
  tool to skip them. They must come from one place only.
- Run `.ai/regulations/regulations.sh check`, commit, and open a pull request.

If the rules live in a subfolder of the project, set `working-directory` in
`.github/workflows/regulations.yml`.

## When a new release appears

The project's `Regulations` workflow looks once a day. To look at once, open the project's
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
| `edited` or `missing` | Undo it with `git checkout -- <file>`. To change the rule itself, change it here. |
| `unknown` | Move the file out of `.ai/regulations/`. Project rules belong in `AGENTS.md`. |
| `not loaded` | Add the line it names to `CLAUDE.md`. |
| Could not open the pull request | Allow it (step 1 above). |

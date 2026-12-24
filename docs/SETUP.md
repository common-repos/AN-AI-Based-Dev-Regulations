# Using the rules in a project

## Before the first project

An organization owner allows deploy keys where this repository lives: organization
Settings > Member privileges > Deploy keys > Enabled. GitHub turns them off by default in
new organizations.

## Add a project

**1. Connect it**, once, on your own computer. You need the
[GitHub CLI](https://cli.github.com) (`gh auth login`) and admin access to both
repositories.

```
scripts/connect-project.sh <owner/project>
```

This creates a key that can only read this repository, and stores it in the project as the
secret `REGULATIONS_DEPLOY_KEY`. You never see the key. It also lets GitHub Actions open
pull requests in the project. If the organization forbids that, the script says where to
allow it.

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
| No `REGULATIONS_DEPLOY_KEY` secret | Connect the project (step 1 above). |

## Replace a key, or disconnect a project

Running `scripts/connect-project.sh <owner/project>` again replaces the key. Keys do not
expire, so disconnect a project that no longer needs access:

```
scripts/connect-project.sh --remove <owner/project>
```

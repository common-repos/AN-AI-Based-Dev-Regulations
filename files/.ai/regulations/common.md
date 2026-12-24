# Shared development rules

These rules hold in every project, on every platform. This file is a copy: change it in
the regulations repository, never here. The project's own rules are in its `AGENTS.md`.

## 1. Do not improvise

- Do not invent dependencies, architectural patterns, file locations or library choices.
  If something seems to be missing, stop and ask.
- A feature nobody has written down is not something an agent may invent. It first gets
  an entry in `docs/upcoming-features/`. An entry describes a candidate; it is not
  permission to build it.
- A significant decision needs a decision record (ADR) in `docs/decisions/`, approved by
  the human. Changing a decision means changing its record, not working around it.

## 2. Before a change

- Show a short plan and wait for approval before a larger change. Decide small,
  reversible things yourself, and say what you decided.
- Where the project has a human checkpoint, always stop there. An earlier "carry on" is
  not approval for a new plan.
- If the working tree has uncommitted work or a stash you did not make, stop and ask.
- Ask only when the answer changes the outcome.
- Before splitting or moving code that has few tests, add tests against the code as it
  is. The refactor must then pass them unchanged.

## 3. Getting it in

- One change per pull request, from a short-lived branch.
- Write conventional commits: `<type>(<scope>): <subject>`, where the type is one of
  feat, fix, docs, style, refactor, perf, test, build, ci, chore.
- Tests ship with the change that needs them. They are not added later.
- Run the checks that apply before pushing.
- The agent opens the pull request. A human reviews and merges it. An agent never
  merges, whatever the checks say.
- Record the AI's help in the commit or the pull request.

## 4. What needs the human's go-ahead first

Merging, releasing, deploying, changing or deleting data, sending anything outside the
team, or touching money, contracts or access.

## 5. Secrets and private data

- Never put secrets or identifiable customer data into prompts, code, tests or logs.
- Never ask anyone to paste a token or password into a chat. Say where to store it.

## 6. What you report

- Say plainly what you did not run or could not verify. A green check proves only that
  the check passed.
- Take facts about tools, packages, stores and services from their official
  documentation.

## 7. Updating packages

Once a month, and at once for a security notice. The agent updates what it can without
changing a feature or a public API, after the human confirms the list. An update that
would break something is never worked around: report its impact and the possible
solutions, and the human decides. Read `.ai/regulations/package-updates.md` before
updating any package.

## 8. Rule files for AI tools

- Each AI tool gets a thin file that loads or points to the rules. It holds no rules of
  its own, so a rule has one home.
- If the tool can import files, import them. A link alone is not loaded.

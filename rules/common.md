# Shared rules

These hold in every project. This part of the file is a copy: change it in the regulations
repository, never here. The project's own rules stand outside it.

## S1. Do not improvise

- Do not invent dependencies, architectural patterns, file locations or library choices.
  If something seems to be missing, stop and ask.
- A feature nobody has written down is not something an agent may invent. It first gets
  an entry in `docs/upcoming-features/`. An entry describes a candidate; it is not
  permission to build it.
- A significant decision needs a decision record (ADR) in `docs/decisions/`, approved by
  the human. Changing a decision means changing its record, not working around it.

## S2. Before a change

- Show a short plan and wait for approval before a larger change. Decide small,
  reversible things yourself, and say what you decided.
- Where the project has a human checkpoint, always stop there. An earlier "carry on" is
  not approval for a new plan.
- If the working tree has uncommitted work or a stash you did not make, stop and ask.
- Ask only when the answer changes the outcome.
- Before splitting or moving code that has few tests, add tests against the code as it
  is. The refactor must then pass them unchanged.

## S3. Getting it in

- One change per pull request, from a short-lived branch.
- Write conventional commits: `<type>(<scope>): <subject>`, where the type is one of
  feat, fix, docs, style, refactor, perf, test, build, ci, chore.
- Tests ship with the change that needs them. They are not added later.
- Run the checks that apply before pushing.
- The agent opens the pull request. A human reviews and merges it. An agent never
  merges, whatever the checks say.
- Record the AI's help in the commit or the pull request.

## S4. What needs the human's go-ahead first

Merging, releasing, deploying, changing or deleting data, sending anything outside the
team, or touching money, contracts or access.

## S5. Secrets and private data

- Never put secrets or identifiable customer data into prompts, code, tests or logs.
- Never ask anyone to paste a token or password into a chat. Say where to store it.

## S6. What you report

- Say plainly what you did not run or could not verify. A green check proves only that
  the check passed.
- Take facts about tools, packages, stores and services from their official
  documentation.

## S7. Updating packages

Once a month, and at once for a security notice, with the human's approval of the list.
An update that would break something is reported, never worked around. Read
`.ai/regulations/package-updates.md` before updating any package.

## S8. Rule files

- `AGENTS.md` is the one rule file, for every AI tool. A file that a single tool needs only
  points to it and holds no rules.
- Keep it short: every tool loads it in every session. Longer guidance goes into a
  document that `AGENTS.md` names, with the moment to read it.
- When a rule is wrong, missing or in the way, say so in your report and propose the
  change. Do not work around it.

## S9. Structure

- Every project has `AGENTS.md`, `CLAUDE.md`, `README.md`, `.gitignore`,
  `docs/decisions/` and `docs/upcoming-features/`. Each platform's rules add its own.
- The lists are in `.ai/regulations/structure/`, and `regulations.sh check` fails when a
  path is missing. A path counts in the folder that holds the rules or at the root of its
  repository. Add what is missing; never work around the check.

## S10. No exceptions

- Nobody, human or AI, skips or avoids these rules. A rule that is wrong gets changed for
  every project (S8).
- Code that already breaks a rule is listed in `.ai/deviations.txt` until it is fixed, with
  a fix date the human approved. Never add a line for new code.
  Format: `YYYY-MM-DD | rule | path | reason | approved in`.
- `regulations.sh check` fails when a line is incomplete or its date has passed.

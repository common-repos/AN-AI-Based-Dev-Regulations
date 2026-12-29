# Guide: what to do when

For the person who owns the rules. Find your case below. Most cases take a few clicks on
GitHub.

| I want to… | Go to |
| --- | --- |
| Handle an "update the shared rules" pull request | [1](#1-an-update-pull-request-arrived) |
| Change, add or remove a rule | [2](#2-change-a-rule) |
| Know which file to change | [3](#3-which-file-holds-what) |
| Find out why a `regulations` check is red | [4](#4-a-check-is-red) |
| Take back a rule that turned out wrong | [5](#5-a-release-was-a-mistake) |
| Use the rules in a new project | [6](#6-add-a-project) |
| Add a platform, such as web | [7](#7-add-a-platform) |
| Keep the rules good over time | [8](#8-once-a-month) |

**How it works, in one line:** you change a rule here, merging it makes a release, and each
project opens a pull request with that release on the first of the month. To get it at once,
open the project's **Actions > Regulations** and press **Run workflow**.

## 1. An update pull request arrived

It is called "update the shared rules to …" and comes from `github-actions`.

1. Read the description: it says what changed and whether the project has to do something.
2. Press **Approve workflows to run**, at the bottom. GitHub does not start the checks
   before that.
3. When the checks are green, merge.

Don't want this release? Close the pull request. The next release asks again.

## 2. Change a rule

**The easy way: ask an AI tool.** Open this repository in it and say what you want, for example:

> Change rule S3: a pull request also needs a screenshot when the screen changes. Follow
> docs/CHANGING_RULES.md and open the pull request.

It opens one pull request; you read and merge it.

**By hand, on GitHub:**

1. Open the file from the table in [3](#3-which-file-holds-what), press the pencil, and
   change the rule.
2. Press **Commit changes**, choose **Create a new branch**, and open the pull request.
3. On that new branch, open the platform's folder in `platforms/`. Raise the number in
   `VERSION`, and add a section for it at the top of `CHANGELOG.md`. For a shared rule, do
   this in every platform's folder. The check stays red until it is done.
4. Merge when it is green. The release appears by itself under **Releases**.

How to choose the version number is in [`CHANGING_RULES.md`](CHANGING_RULES.md).

**Not sure yet what the rule should be?** Open **Issues > New issue > Improve a rule** and
write down what went wrong. Decide later.

## 3. Which file holds what

| To change… | File |
| --- | --- |
| A rule for every project (S) | `rules/common.md` |
| A Flutter rule (F) | `platforms/flutter/rules.md` |
| A Python rule (P) | `platforms/python/rules.md` |
| A Firebase rule (FB) | `platforms/firebase/rules.md` |
| The folders and files a project must have | `structure/` in `files/.ai/regulations/`, shared or in the platform's folder |
| The steps for updating packages | `files/.ai/regulations/package-updates.md` |
| What the Claude review looks for | `files/.ai/regulations/review-prompt.md` |
| A rule for one project only | That project's own `AGENTS.md`, below the marked block. Not in this repository |

## 4. A check is red

| Where | Usual reason | What to do |
| --- | --- | --- |
| A project's `regulations` check | A copied rule was edited, a folder is missing, or a known deviation is past its fix date | See "When the check fails" in [`SETUP.md`](SETUP.md) |
| A project's monthly `update` run | GitHub Actions may not open pull requests | Turn it on: [`SETUP.md`](SETUP.md), step 1 |
| A pull request here | `VERSION` or `CHANGELOG.md` was not raised, or a rule file is over 5,000 bytes | Raise it, or shorten a rule |

You can also give the red check's link to an AI tool and ask it to explain and fix it.

## 5. A release was a mistake

- **Projects have not merged it yet:** close their update pull requests.
- **To correct it for everyone:** change the rule back as in [2](#2-change-a-rule), with a
  **higher** version. Never delete or reuse a release.
- **To put one project back right now:** run
  `.ai/regulations/regulations.sh update 2.0.0` there, with the version you want, and open a
  pull request. The next monthly check proposes the newest release again.

## 6. Add a project

Ask an AI tool that has both repositories open:

> Install the flutter rules from AN-AI-Based-Dev-Regulations into this project. Follow
> docs/SETUP.md there and open a pull request.

One step only you can do: in the project's **Settings > Actions > General**, turn on "Allow
GitHub Actions to create and approve pull requests". If it is greyed out, turn it on in the
organization's settings first.

## 7. Add a platform

Ask an AI tool to follow "A new platform" in [`CHANGING_RULES.md`](CHANGING_RULES.md), and tell
it which existing project of that platform to take the rules from.

## 8. Once a month

1. Read the open **Issues**. For each: change a rule, or close it.
2. Ask: which mistake came back, and which rule does nobody need? Removing a rule is an
   improvement too.
3. Look whether a project still has an open update pull request.

## Never put here

This repository is public. No client names, project names, secrets or private details, also not
in issues and pull requests.

# AI-based development regulations

The rules that AI agents and people follow in every software project, kept in one place.
Each project holds an exact copy of one release and gets a pull request when a newer one
appears. Any major AI tool finds the rules without setup. This repository is public, so
nothing private belongs in it: no client names, no project details, no secrets.

**Want to change something, or got a pull request or a red check? Start with the
[guide](docs/GUIDE.md).**

## Platforms

Everything is on `main`. A platform is a folder, and each has its own version:

| Part | Holds |
| --- | --- |
| `rules/`, `files/` | What every platform shares |
| `platforms/flutter/`, `platforms/python/`, `platforms/firebase/` | What one platform adds, its version and its changelog |

A merge that raises a platform's version makes a release, such as `flutter-v2.1.0`: the
shared part and the platform's part put together. Projects take their files from a release,
never from `main`.

## AI tools

The rules live in `AGENTS.md`, because nearly every tool reads that file by itself:

| Tool | How it finds the rules |
| --- | --- |
| ChatGPT (Codex) | [`AGENTS.md`](https://learn.chatgpt.com/docs/agent-configuration/agents-md) |
| Claude Code | `CLAUDE.md`, whose one line [imports `AGENTS.md`](https://code.claude.com/docs/en/memory) |
| Gemini: Antigravity | [`AGENTS.md`](https://antigravity.google/docs/rules/) |
| Gemini CLI | [`.gemini/settings.json`](https://geminicli.com/docs/cli/gemini-md/) names `AGENTS.md` |
| Grok Build | [`AGENTS.md`](https://docs.grok.com/build/features/project-rules), once you trust the folder |
| DeepSeek | It has no documented coding tool of its own. Its [guide](https://api-docs.deepseek.com/guides/coding_agents) runs it in Claude Code or OpenCode, which read the same files. |
| OpenCode, GitHub Copilot | `AGENTS.md` ([OpenCode](https://opencode.ai/docs/rules), [Copilot](https://github.blog/changelog/2025-08-28-copilot-coding-agent-now-supports-agents-md-custom-instructions)) |

- **The checks are the same for every tool.** They run as tests and in CI. Only the check
  after each edit (`.claude/hooks/`) works in Claude Code alone.
- **A chat without access to the repository**, such as a website, reads none of this. Paste
  `AGENTS.md` into it.
- **A new tool** needs nothing if it reads `AGENTS.md`. If not, add a file that points to it.

## Folders

| Path | What it is |
| --- | --- |
| `rules/` | The shared rules. With the platform's rules they become one marked block in the project's `AGENTS.md`. |
| `files/` | Scripts, checks and longer guides that a project receives, at the same paths |
| `scripts/install.sh` | Puts the rules into a project for the first time |
| `templates/` | Small files a project gets once and may edit: the workflow and a Gemini CLI setting |
| `platforms/<name>/` | The same for one platform: `rules.md`, `files/`, `VERSION` and `CHANGELOG.md` |

- **Add a project, or update one:** [`docs/SETUP.md`](docs/SETUP.md)
- **Improve a rule, or add a platform:** [`docs/CHANGING_RULES.md`](docs/CHANGING_RULES.md)

---
name: file-issue
description: create a GitHub issue
---

# Skills to use if available

- gh-cli
- other project related skills

# Goal

File one concise GitHub issue that a maintainer, or an agent picking it up later, can act on without asking follow-up questions.

# Steps to follow

Search open and recently closed issues and PRs for the same problem first (`gh issue list --search`, `gh pr list --search`). If one matches, report it and ask whether to comment there instead of filing a new issue.

Check `.github/ISSUE_TEMPLATE/`. If the repo has templates, fill the one that fits and keep its headings.

Write the title as the problem or the wanted outcome, not the fix:

BAD

> ❌ Add retry wrapper to fetchManifest

GOOD

> ✅ Install fails offline because the manifest fetch has no retry

Open the body with what happened, in the user's words from the conversation. Then add only the sections that apply:

- Bug: steps to reproduce, expected vs. actual, the exact error or log excerpt, environment (OS, versions, commit).
- Feature or task: the problem, the outcome wanted, and what is out of scope.
- Pointers: `path:line` references, related issues or PRs from this repo, and what has already been tried.

Do not invent details the conversation does not support. Leave a section out, or ask, rather than guess.

Pick labels from the repo's existing labels (`gh label list`) only when the content clearly supports them. Do not create labels here; `triage-issues` handles labeling.

Before submission, check the title, body, logs, and attachments for secrets, tokens, local paths with usernames, and private details.

Create it with `gh issue create --title ... --body-file <file>` and report the issue URL.

---
name: draft-readme
description: draft readme for a project
---

# Skills to use if available

- gh-cli (use gh markdown-preview README.md to preview how readme looks)
- agent-browser (to check how readme looks)

# Goal

Create/update a clean and human-readable readme.

# Steps to follow

Before drafting, read all source code, scripts, workflows, and docs to make sure you understand the latest state of the project.

Draft the readme using the following template:
```markdown
# Project title

badges (ask/propose the user if needs any)

1-2 concise sentences about what the project does.

Optional: a table of demo pictures, for example
<table width="100%">
  <tr>
    <th>Demo 1</th>
  </tr>
  <tr>
    <td width="100%">
      <img src="./assets/demo1.png" width="300" />
    </td>
  </tr>
</table>

---

### Installation (optional)

Concisely describe how to install in different plateforms (e.g. windows, macos, and linux).

Add command block here if install commands/scripts applicable.

### Development (optional)

Always create development documents in `./docs` then point to those documents here, do not mention development details here. For example:
- [Building ... for macOS](./docs/development/macos.md)
- [Building ... for Linux](./docs/development/linux.md)
- [Building ... for Windows](./docs/development/windows.md)

```

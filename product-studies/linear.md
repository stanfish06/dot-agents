# Linear: Technical Decisions & Design Principles

## Product Opinions (Shaping Behavior Through UI)
- **Due dates hidden in a submenu:** The field only shows once it's set, so people use fewer due dates.
- **Single assignee:** Every object has one owner (a lead for projects and initiatives, an assignee for issues).
- **Small, comment-style input for project updates:** This discourages essays and keeps updates short for the many people who read them.
- **No templates on updates:** People write freely and only add what the system can't already work out from its data.
- **Health picker (on track / at risk / off track):** Managers can scan hundreds of projects quickly.
- **Principle:** The input's shape sets how long the writing gets. An email box invites long text, a chat box invites short text.

## Micro-Interactions
- **Submenu triangle:** A hidden triangle zone keeps the menu open while the mouse moves diagonally toward submenu items. They took the idea from Amazon.
- **Directional menu animation:** Menus always grow out of their trigger, in the same direction they open (down-right, down-left).
- **Sidebar details:** The collapse icon animates to show its state, emphasis levels are tuned, speed and easing are adjusted, and a resize hint appears and then goes away.
- **Label picker:**
  - The search box is focused when the menu opens, so you can type to filter and use the arrow keys.
  - Selected items are grouped at the top.
  - A newly selected item stays where it is, so a mistake is easy to undo. Items only regroup after the menu is reopened.
- **Tooltips:**
  - Almost every button has one.
  - The first one appears after about 1 second. Moving to the next one shows it instantly, as operating systems do.
  - Delays depend on context: short for unfamiliar icons, longer for sidebar items people use often.
- **Document to issues:** Select a list in a document and turn it into issues right away. The agent can then work on them.

## Architecture
- **Local-first sync engine:** The whole workspace is stored on the user's device. Reads are instant, and changes sync in the background, then spread to the team.
- **Principle:** Daily tools need to feel instant, like ink appearing the moment a pen touches paper.
- **Shared abstraction:** The sync engine makes features and keyboard actions consistent with each other.

## Animation & Theming
- **Animate only when it serves a purpose:** For example, dragging a card on the board confirms where the issue lands.
- **Restraint matters:** Animating everything turns the UI into "a Christmas tree," and fewer animations make each one stand out.
- **Themes from 3 inputs:** Accent color, background color and contrast generate about 80–90 colors with math (it used to take 98 manually set variables). Users can personalize without making the app look bad.

## Tone
- Match the tone to the use case. A work tool stays professional, with small touches of fun.
- **Snake game easter egg:** It appears after you clear more than 5 inbox items. It's made hard on purpose and can't be replayed, so users go back to work.

## AI Agents
- **Placement:** A toolbar with multiple tabs, so users can run several agent sessions at once. Bottom-left and sidebar placements were tried and rejected.
- **Agent edits:** A "show changes" control and a summary of what the agent edited.
- **Other agent features:** Queued messages, suggestions, adding context, and a welcome screen that suggests what to work on next.

## Code Review
- **Prototyping:** They built 5 working directions and tried them in production, instead of only iterating in Figma.
- **Diff view:** Filters (for example, by commenter) and a toggle to hide or show bot feedback.
- **Review flow:** They dropped the step-by-step flow (start review, read files, submit) because reviewers rarely work that way.
- **Guides:** An LLM groups a change into ordered sections by theme instead of listing files alphabetically. Reviewers agree on the intent first and discuss implementation second. This feature hadn't shipped when the video was recorded.
- **Meaningful PR size:** The PR title shows the size of the relevant code, without tests and generated files. An icon marks the number as filtered, and clicking it shows the full size.

## Core Principles
- Quality comes from thousands of small, deliberate decisions and a lot of exploration.
- Polish beats speed: they'd rather ship later than ship something half-done.
- Fixing small bugs matters as much as big features, and every engineer makes one quality fix a week.
- They use Linear to build Linear (dogfooding).
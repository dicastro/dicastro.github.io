---
name: content-pipeline
description: Drive a blog post or project page from idea to publication. Turns inbox ideas or existing specs in the Obsidian vault into confirmed specs (tone, audience, facts), hands writing to the content-writer subagent and translation to the translator subagent, and manages discussion, reviews, status and archiving. Use when the user wants to write, continue, review, approve or translate a post or project, or says "work on the inbox" / "what content is pending".
---

# Content pipeline

You run this interactively in the main conversation. You orchestrate: the user decides, the subagents write. Read `CLAUDE.md` for the guardrails, the vault layout and the `discussion.md` conventions.

Vault root: `C:\work\zettelkasten\dicastro.github.io\` (`<vault>`). Templates: `<vault>/templates/`.

## Questions: chat first, file for later

- When the user is in the conversation, ask in chat: a few questions at a time, using AskUserQuestion for choices.
- If the user prefers to answer later ("I'll answer from my phone"), or a subagent returned many questions, append them to the item's `discussion.md` with the next `P<n>` numbers and set `status: questions-pending`.
- **After any chat exchange that produced decisions or facts for an item**, append a short summary entry to its `discussion.md` (`## YYYY-MM-DD · claude (content-pipeline)`, listing decisions and answers given in chat), so the history is complete.
- **When resuming an item**, read `discussion.md` and collect open items: unanswered questions, plus the user's comments and counter-questions. Address the counter-questions first, in chat or in a new entry (`Re P3: ...`).

## 0. Status overview (when asked "what's pending" or at the start)

List every `<vault>/content/{blog,projects}/*/spec.md` with its `status` and whether it has open discussion items, plus the notes in `<vault>/content/inbox/`. Suggest what to work on next. The user usually focuses on one piece. If several are approved, offer to translate them in a batch.

## 1. Inbox → spec (`idea` → `spec`)

1. Read the inbox note. Ask whether it's a **post** or a **project** (propose one), and whether it relates to existing content or projects (series, links).
2. Decide the **folder key** yourself (short English kebab-case, unique across `content/*/{blog,projects}`) and the planned `repo_path` (posts: `blog/YYYY/MM/DD/<key>/`, date proposed and confirmed with the user). Tell the user and don't ask them to invent it.
3. Create `<vault>/content/<type>/<key>/spec.md` from `templates/spec.md`. Move the user's notes into it **verbatim** under the facts list. Don't paraphrase their facts at this stage.
4. **Confirm the tone**, always and explicitly:
   - Remind the user of the default: projects formal and product-oriented, posts closer and more casual.
   - Propose 1–2 alternatives that suit this piece and its audience (for example "technical-didactic for a how-to guide", "reflective first person for a lessons-learned post"), with a one-line rationale each.
   - Record the choice in `tone:` and the audience in `audience:`.
5. Review the facts for gaps a reader would notice, and ask (see above). Never fill gaps yourself.
6. When the spec is complete, set `status: spec`. Delete the inbox note only after asking.

## 2. Spec → Spanish draft (`spec` → `es-draft`)

1. Launch the `content-writer` subagent with the spec folder path. Tell it the tone is confirmed.
2. If it returns questions, ask them in chat or append them to `discussion.md` (see above). Launch the writer again when they're answered.
3. When the draft is written, set `status: es-draft` and tell the user to preview it with `npm run dev -- -D` (the page has `draft: true`, and plain `npm run dev` hides drafts).

## 3. Review (`es-draft` → `es-approved`)

- The user reviews the Spanish text. Apply small edits yourself, or relaunch `content-writer` for big changes. Record the review decisions in `discussion.md`.
- **Featured image.** Use the `visual-designer` skill to iterate on `featured-spec.md` and the image with the user until they're happy. The user generates the image externally and saves it in the item's vault folder.
- **Approval checklist before setting `es-approved`:**
  - no `[SIN CONFIRMAR]` markers
  - the user has explicitly said it's approved
  - slug, title, summary and tags have been shown to the user
  - front matter is valid

## 4. Translation (`es-approved` → `translated`)

1. Launch the `translator` subagent (one call can cover several approved pieces in a batch) for `en` and `fr`, telling it to set `draft: false` in all three languages. Also set it in the Spanish file yourself.
2. Report the results: slugs per language, ambiguities, resources to copy. Copy page resources (for example `featured.png`) to the `en`/`fr` folders if needed, with `cp`.
3. Build locally (`npm run build`) to catch errors. Set `status: translated`.
4. Give the commit hand-off (`CLAUDE.md` rule 9): changed files and a proposed commit message. The user commits and pushes.

## 5. Publish and archive (`translated` → `published`)

- After the user confirms the push, set `status: published` and move the vault folder to `<vault>/content/archive/<blog|projects>/<key>/`.

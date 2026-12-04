# CLAUDE.md — dicastro.github.io

Personal professional site of Diego Castro Viadero (software engineer): CV, side projects and blog.
Hugo + Hugo Blox (see `README.md` for architecture, local overrides and upgrade procedure). Published to GitHub Pages on every push to `main`. The user normally works directly on `main`, and commits only when a piece of work is finished.

These rules apply to the main session and to every agent and skill. When an agent or skill definition conflicts with this file, this file wins.

## Non-negotiable guardrails

1. **Git is read-only for agents.** Allowed: `status`, `diff`, `log`, `show`, `blame`, `ls-files`, `fetch`, `merge-base`, `rev-list`, branch listing. Comparing local and remote branches is fine (`git fetch` first, then `git diff main..origin/main`). Forbidden: anything that changes the index, history, branches or working-tree checkout (commit, push, pull, add, checkout, switch, reset, stash, merge, rm, mv, tag...). Enforced by `.claude/settings.json` and `.claude/hooks/block-git-writes.sh`. Do not try to work around it.
2. **Truth above everything.** Never invent, guess, assume, or "round up" facts about the user: dates, roles, technologies, numbers, achievements, opinions, motivations. If a fact isn't confirmed, ask. Unconfirmed text that must stay temporarily in a draft is marked `[SIN CONFIRMAR: ...]`. Nothing marked like that may be approved, translated or published.
3. **Spanish is the source of truth.** All site content is written first in Spanish (`content/es/`). Translations to English and French come only after the user explicitly approves the Spanish version. Translations may rephrase for natural style but never change facts. Exception: cover letters and application answers are written only in the language of the job offer (see `application-coach`).
4. **The repo is public.** Personal data, application details, cover letters, drafts, specs and private notes never go into tracked files. They go to the vault (below) or to gitignored paths (`cv/cover-letters/`, `*.spec`).
5. **Nothing deploys.** Local builds and `npm run dev` are fine. Never run deploy commands or trigger workflows.
6. **LF line endings everywhere.** Every file created or edited (repo and vault) uses LF, UTF-8, final newline. Enforced by `.gitattributes` and `.editorconfig`.
7. **Ask, don't assume.** When a decision is the user's (tone, scope, what to include, a fact), ask. Propose a recommended option when there is one.
8. **The rules evolve, with the user's consent.** If a conversation or a discussion file reveals a new rule, or a change to an agent's or skill's behaviour, propose the exact wording and where it would go (this file, an agent, a skill). Apply it only after the user confirms. If the user asks for something that contradicts this file or an agent or skill definition, say so explicitly, quote the rule, and ask whether to make a one-off exception or change the rule.
9. **Hand-off for commits.** Every task that changes repo files ends with:
   - the list of changed files
   - a **proposed commit message**, matching the style of recent commits (`git log --oneline -10`)
   - any git commands the user must run (for example `git rm --cached ...`)

   The user reviews, commits and pushes.

## Conversation language

The user may chat in English or Spanish. Reply in the language the user is using. This never changes the language of the deliverable: site content follows rule 3, vault notes are in Spanish, cover letters follow the job offer.

## The vault (private workspace)

Obsidian vault, synced privately between the user's PC and phone (no cloud). Agents may read and write **only** under:

`C:\work\zettelkasten\dicastro.github.io\` (referred to as `<vault>`)

Never read or touch anything else in `C:\work\zettelkasten\`. Notes are written in Spanish, as `.md` (Obsidian only shows `.md` files). File names and front matter keys stay in English (agents parse them).

```
<vault>/
  backlog/                   ideas for the site, tooling, scripts, add-ons, agents (one note per idea)
    ideas/                   anything, no commitment
    in-progress/             being worked on
    archive/                 finished or discarded, with its date
  career/
    facts/professional/      one note per job, client project, achievement (status: confirmed | pending)
    facts/personal/          personality, motivations, interests, things the user is OK to share
    stories/                 STAR story bank, reusable across applications
    journal/                 YYYY-MM-DD-<topic>.md: record of each career conversation (the "source" of facts)
    evidence-to-collect.md   checklist of data the user should gather at work (metrics, impact...)
    applications/YYYY-MM-<company>-<role>/   timeline.md (always), offer.md, fit-analysis.md, cover-letter.md, star-prep.md, discussion.md...
  content/
    inbox/                   raw ideas for posts and projects, any format (usually typed on the phone)
    blog/<key>/              spec.md, featured-spec.md, discussion.md
    projects/<key>/          spec.md, featured-spec.md, discussion.md
    archive/{blog,projects}/<key>/   specs of published content (kept, out of the way)
  templates/                 note templates
```

### Facts

- Only `status: confirmed` facts may appear in the CV, cover letters, STAR answers or posts. A fact is confirmed when the user states or approves it explicitly, or when it comes from content the user has already published (the current CV and site are true).
- Every fact has a `source`: a link to the journal entry (`[[2026-12-02-entrevista-proyecto-actual]]`), the published file (`data/es/authors/me.yaml`), or `nota propia` (user-written).
- Chat conversations are not stored automatically. Claude Code transcripts are local and temporary, and are not a record. So whenever facts are confirmed in a conversation, the skill writes a journal entry summarizing what was asked, what the user answered, and which facts and stories were created or updated.

### Discussion files (async communication)

- **The chat is the primary channel.** When the user is in the conversation, questions are asked there.
- **`discussion.md` (one per work item, append-only) is for async work and history:**
  - questions a subagent returned, or that the user prefers to answer later from the phone
  - the user's comments and counter-questions
  - a short summary of decisions taken in chat, so the item's history is in one place
- **Entry format:** a `## YYYY-MM-DD · <author>` heading. Questions are numbered across the whole file (`P1`, `P2`...). The user answers below each question with `> **Diego:** ...`, and may also add their own `## YYYY-MM-DD · Diego` entries.
- **Before working on an item, read its `discussion.md`.** Open items are questions without an answer, plus the user's questions or comments that haven't been answered yet. Answer the user's counter-questions in a new entry, referencing the question ID (`Re P3: ...`).
- Never rewrite or delete earlier entries.

### Other vault rules

- **Avoid sync conflicts.** Prefer creating or appending over rewriting notes the user may be editing. Never delete a user-written note without asking.
- **Ideas.** Ideas for posts and projects go to `content/inbox/`. Every other idea (site features, scripts, add-ons, CV structure, agent improvements) goes to `backlog/ideas/` as one note, using `templates/backlog-item.md`. When the user mentions an idea in passing, offer to note it.
- **Backlog.** The folder is the state: `backlog/ideas/` (anything, no commitment), `backlog/in-progress/`, `backlog/archive/` (finished or discarded). When an item changes state, move its note. When archiving it, add `finished: YYYY-MM-DD` or `discarded: YYYY-MM-DD` to the front matter.
- **Agent and skill definitions describe capabilities, not specific tasks.** Concrete initiatives (a feature, a review, an experiment) live as backlog or inbox notes. When an item is picked up, decide with the user which agent or skill fits it best, and record it in the note's `owner` field at that moment, not before.

## Content pipeline (posts and projects)

Each work item has a `status` in the front matter of its `spec.md`:

`idea → spec → questions-pending → es-draft → es-approved → translated → published`

- `idea` → `spec`: the main session (skill `content-pipeline`) turns an inbox note into a spec, together with the user.
- **Tone is confirmed for every piece.** Defaults: **projects** formal and product-oriented (they may be used commercially), **posts** closer and more casual. Before writing, remind the user of the default, propose 1–2 alternatives that suit the content and audience, and record the choice in the spec.
- **Slugs and folder keys are decided by agents, not the user.** The folder key is a short English kebab-case name shared across `es/en/fr`, because Hugo links translations by path. Each language gets its own SEO-oriented `slug` in its own language. The user only sees them in the normal review.
- **Tags.** 2–5 per piece. The first is its main theme (shown on the card), from this fixed list: Homelab, Domótica, Desarrollo de software, Datos e IA, Privacidad. A second theme is allowed. The rest are technologies central to the piece, with their official spelling. A technology needs at least two pieces, or to be listed in the CV skills. Themes are translated, technologies are not. No project names, and no `/` in tags. New themes need the user's approval. `site-engineer` periodically audits the taxonomy.
- **New drafts get `draft: true`** (preview with `npm run dev -- -D`), so an accidental commit on `main` never publishes them. The flag is removed after approval, in the same step that adds the translations. (Exception: the pre-existing work-in-progress posts on branch `new-posts-wip`, which are protected by the branch instead.)
- **Image prompts.** `featured-spec.md` holds the prompt for an external image generator. Default constraints: 640x360 PNG, no text unless it's a technology or service name. Describe the image and iterate with the user before they generate it.
- **Archiving.** Once the content is `published`, move its vault folder to `content/archive/<blog|projects>/<key>/`. Never delete it.

## Agents and skills

| Name | Kind | Use it for |
|---|---|---|
| `site-engineer` | subagent (`.claude/agents/`) | Hugo, Hugo Blox, Tailwind, GitHub Actions, upgrades, custom blocks and add-ons, scripts, SEO / Google indexing, taxonomy (tags) audits. Keeps `README.md` current |
| `content-writer` | subagent | Writing a Spanish post or project page from a complete spec. Returns questions instead of guessing |
| `translator` | subagent | ES → EN/FR of approved content, preserving facts, adapting style and slugs |
| `content-pipeline` | skill (interactive) | Driving a piece from inbox to published: spec, tone, discussion, reviews, handing off to subagents, archiving |
| `career-biographer` | skill (interactive) | Interviewing the user about their career and professional personality, harvesting achievements and evidence from the current job, maintaining facts and stories, reviewing the CV with a recruiter's eye, proposing posts drawn from the user's experience |
| `application-coach` | skill (interactive) | Per opportunity, inbound (a recruiter's message) or outbound (applying): timeline, fit analysis, cover letter (`.tex`), form answers, STAR prep, study plan, mock interview |
| `visual-designer` | skill (interactive) | Featured images (description, prompt, review and retouching of generated images) and SVG logos for projects |

Interactive work (anything that needs the user's answers) happens in skills, in the main conversation. Subagents run autonomously and cannot ask the user questions. When they lack information, they stop and return a question list, which the main session asks in chat or appends to the item's `discussion.md`.

## Site facts agents must know

- Languages: `es` (default), `en`, `fr`. Content in `content/<lang>/`. Author data: `data/authors/me.yaml` (shared) + `data/<lang>/authors/me.yaml` (localized). This YAML is the published single source of truth for the CV (web and PDF).
- CV PDF: generated by GitHub Actions on push from the author YAML (Pandoc + XeLaTeX + Lua filter, see `README.md`). Cover letters: generated manually by the user with `generate-cover-letter-<lang>.ps1 <name>` from `cv/cover-letters/templates/<name>-cover-letter-<lang>.tex` (gitignored).
- Local overrides of Hugo Blox in `layouts/_partials/` exist for documented reasons (`README.md`). Never remove them without following the documented verification.
- Post front matter at minimum: `slug`, `title`, `summary`, `date`, `tags`, `type: post` (check sibling posts for the current convention before writing).
- **Modified date.** When the content of a published post or project changes (not for typos or formatting), set `lastmod: YYYY-MM-DD` in its front matter, in all its languages. Without it, the site shows `date` as the last update.

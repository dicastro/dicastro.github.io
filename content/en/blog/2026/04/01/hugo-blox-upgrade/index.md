---
slug: upgrading-hugo-blox-0-11-multilingual-site
title: "Upgrading Hugo Blox to v0.11.0 on a Multilingual Site"
summary: "The story of upgrading my website from Hugo Blox v0.10.0 to v0.11.0: breaking changes, overrides for multilingual support and how to undo them later."
date: 2026-04-01
tags:
  - Software Development
  - Hugo Blox
  - GitHub Actions
---

This site is already a few years old: the first post, a "Hello World!", is from December 14, 2019. Today it runs on Hugo and Hugo Blox, and at the end of March 2026 (on the 23rd and 24th) it was time to upgrade it: from `blox-tailwind v0.10.0` to `blox v0.11.0`.

On paper it was a single version jump. In practice it was a breaking one, and it also caught me at an odd moment: v0.11.0 was the latest published version (it came out on January 2, 2026 on GitHub, and v0.12.0 wouldn't arrive until April 2), but some of the bugs I ran into were already fixed on Hugo Blox's `main` branch, though unreleased. So I had to port them as local overrides.

Here I tell how it went, in case it saves some time for anyone maintaining a Hugo Blox site (especially a multilingual one).

> [!NOTE]
> Everything that follows describes the situation **in March 2026** with Hugo Blox v0.11.0. It is very likely that later versions already solve natively part of what I override here.

## What changed with the jump

The first thing that stands out is that the project changed repository and module structure. The paths I had in the site stopped existing:

```text
# Before (v0.10.0)
github.com/HugoBlox/hugo-blox-builder/modules/blox-tailwind
github.com/HugoBlox/hugo-blox-builder/modules/blox-plugin-netlify
github.com/HugoBlox/hugo-blox-builder/modules/blox-plugin-reveal

# After (v0.11.0)
github.com/HugoBlox/kit/modules/blox
github.com/HugoBlox/kit/modules/integrations/netlify
github.com/HugoBlox/kit/modules/slides
```

From there, the list of changes was long:

- **Hugo** went from `0.152.1` to `0.156.0`. The version is pinned in `hugoblox.yaml`, so you have to remember to change it there too.
- In `module.yaml`, the mounts went from using `includeFiles` to using `files`.
- **The author data** stopped living in `content/<lang>/authors/admin/_index.md` and moved to data files: `data/authors/me.yaml`, shared across languages, and `data/<lang>/authors/me.yaml`, with the localized parts. The avatar moved to `assets/media/authors/me.jpg`.
- **The `categories` taxonomy disappeared** in favor of `tags`.
- A `layouts/robots.txt` was added.
- I went from `pnpm` to `npm`, and `pagefind` (the search engine) became integrated into the `build`.
- **GitHub Actions workflows**: `build` and `deploy` are the ones Hugo Blox proposes. I added one of my own, `generate-cv`, to separate responsibilities: CV generation has an identity of its own.

Besides what the new version imposed, I took the chance to make two decisions of my own with multilingual support in mind (the site is in Spanish, which is the default language, English and French):

- **I enabled `defaultContentLanguageInSubdir: true`** (it was `false` before), so Spanish is now served under `/es/`, just like the other languages under theirs. I found it simpler to have each language in its own folder.
- **I renamed the content folders so they have the same name in every language.** For example, `hola-mundo` and `bonjour-le-monde` became `hello-world`, and `sitio-personal` became `personal-site`.

> [!TIP]
> Hugo links an article with its translations when the folders have the same name in each language. That way, the SEO files link each article to its versions in the other languages. I chose English so that all the keys were in the same language, but it doesn't have to be English: what matters is that they match. Each language then keeps its own translated `slug`.

All of this, although it is a lot of changes, was not what cost me the most: what Hugo Blox already had solved didn't cause too many problems. The hard part came afterwards.

## The big problem: multilingual support

Getting multilingual support to work was a headache. Specifically, having the bio and the rest of the author data in several languages. The published version wasn't up to what I needed, and I ended up overriding Hugo Blox partials in two rounds.

### Override 1: author data per language

Files:

- `layouts/_partials/functions/get_author_profile.html`
- `layouts/_partials/functions/get_authors_data.html`

> [!WARNING]
> **Problem identified:** the published version (v0.11.0) did not support multilingual author data in subfolders (`data/<lang>/authors/`).

The solution already existed on Hugo Blox's `main` branch, so I ported that logic (as it was in March 2026) to merge the base data from `data/authors/me.yaml` with each language's translations.

### Override 2: the bio block

The next day the second front opened, in `layouts/_partials/hbx/blocks/resume-biography-3/block.html`. Here there were two different problems.

The first: the block displayed the `bio` as plain text. Bold, links and paragraphs were lost. Again, it was already fixed in `main`, so I ported from there the support for Markdown and `emojify`.

The second was more subtle. The block's buttons used `relLangURL`, which prefixes the path with the language. For a page that makes sense, but for a static file it doesn't: the CV download link, `/uploads/cv.pdf`, ended up turned into `/es/uploads/...`, and the result was a 404. The change was a single word:

```go-html-template
{{/* Before: also prefixes static files with the language */}}
{{ $button_link = $button_link | relLangURL }}

{{/* After: absolute path from the site root */}}
{{ $button_link = $button_link | relURL }}
```

## How to undo the overrides in the future

These overrides are local copies of Hugo Blox partials, and they only make sense while the published version doesn't solve these problems. That is why I documented in the repository's `README.md` the procedure to check it on every upgrade:

1. Update the Hugo Blox module.
2. Temporarily rename `layouts/_partials/functions/` to `layouts/_hidden_partials/functions/`, and `layouts/_partials/hbx/` to `layouts/_hidden_partials/hbx/`, so Hugo ignores them.
3. Start the site locally.
4. Verify:
   - that the "Resume" blocks display correctly in **all languages**,
   - that the bio's **Markdown** (bold, links) still works,
   - that the **CV download button** points to the root path, with no language prefix.
5. If everything works natively, delete the overrides.

> [!TIP]
> **Lesson learned:** if you override a theme's partials, write down why and how to check whether they are still needed.

## A single source of truth: web and CV

There is one more piece that the upgrade dragged along, and it defines how the [site]({{< ref "personal-site" >}}) is set up: the same author YAML files feed both the web and the PDF CV.

On the web, Hugo Blox consumes them. For the PDF I use my own Docker image with Pandoc and XeLaTeX, which merges `data/authors/me.yaml` with `data/<lang>/authors/me.yaml`, and a Lua filter that adapts Hugo's Markdown and icons to LaTeX (`moderncv`). The PDF is generated in GitHub Actions on every push.

Since the author data model changed, I also had to adapt this part: the Docker image's entrypoint, the LaTeX templates and the Lua filter. For example, the `work` list was renamed `experience`.

---

I have taken this change as an opportunity to make the blog and the projects better reflect my current interests: less "trying for the sake of trying" and more **applied engineering**. This redesign is the starting point for a stage of more technical and personal publishing. Welcome!

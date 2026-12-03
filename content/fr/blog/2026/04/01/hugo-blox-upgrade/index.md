---
slug: mise-a-jour-hugo-blox-0-11-site-multilingue
title: "Mettre à jour Hugo Blox vers la v0.11.0 sur un site multilingue"
summary: "Récit de la mise à jour de mon site de Hugo Blox v0.10.0 à v0.11.0 : changements cassants, overrides pour le multilingue et comment les défaire ensuite."
date: 2026-04-01
tags:
  - Développement logiciel
  - Hugo Blox
  - GitHub Actions
---

Ce site a déjà quelques années : le premier article, un « Hello World ! », date du 14 décembre 2019. Aujourd'hui il tourne sur Hugo et Hugo Blox, et fin mars 2026 (les 23 et 24), il a fallu le mettre à jour : de `blox-tailwind v0.10.0` à `blox v0.11.0`.

Sur le papier, c'était un simple saut de version. En pratique, ce fut un saut cassant, et il m'a de plus pris à un moment curieux : la v0.11.0 était la dernière version publiée (sortie le 2 janvier 2026 sur GitHub, la v0.12.0 n'arrivant que le 2 avril), mais certains des bugs que j'ai rencontrés étaient déjà corrigés dans la branche `main` de Hugo Blox, sans avoir été publiés. J'ai donc dû les porter sous forme d'overrides locaux.

Je raconte ici comment ça s'est passé, au cas où cela ferait gagner du temps à quelqu'un qui maintient un site Hugo Blox (surtout multilingue).

> [!NOTE]
> Tout ce qui suit décrit la situation **en mars 2026** avec Hugo Blox v0.11.0. Il est très probable que des versions ultérieures résolvent déjà nativement une partie de ce que je surcharge ici.

## Ce qui a changé avec le saut

La première chose qui frappe, c'est que le projet a changé de dépôt et de structure de modules. Les chemins que j'avais dans le site ont cessé d'exister :

```text
# Avant (v0.10.0)
github.com/HugoBlox/hugo-blox-builder/modules/blox-tailwind
github.com/HugoBlox/hugo-blox-builder/modules/blox-plugin-netlify
github.com/HugoBlox/hugo-blox-builder/modules/blox-plugin-reveal

# Après (v0.11.0)
github.com/HugoBlox/kit/modules/blox
github.com/HugoBlox/kit/modules/integrations/netlify
github.com/HugoBlox/kit/modules/slides
```

À partir de là, la liste des changements a été longue :

- **Hugo** est passé de `0.152.1` à `0.156.0`. La version est fixée dans `hugoblox.yaml`, il faut donc penser à la changer là aussi.
- Dans `module.yaml`, les mounts sont passés de `includeFiles` à `files`.
- **Les données de l'auteur** ne vivent plus dans `content/<lang>/authors/admin/_index.md` et sont passées dans des fichiers de données : `data/authors/me.yaml`, partagé entre les langues, et `data/<lang>/authors/me.yaml`, avec la partie localisée. L'avatar a été déplacé vers `assets/media/authors/me.jpg`.
- **La taxonomie `categories` a disparu** au profit de `tags`.
- Un `layouts/robots.txt` a été ajouté.
- Je suis passé de `pnpm` à `npm`, et `pagefind` (le moteur de recherche) est désormais intégré au `build`.
- **Workflows GitHub Actions** : `build` et `deploy` sont ceux que propose Hugo Blox. J'en ai ajouté un à moi, `generate-cv`, pour séparer les responsabilités : la génération du CV a son identité propre.

Outre ce qu'imposait la nouvelle version, j'ai profité de l'occasion pour prendre deux décisions personnelles en pensant au multilingue (le site est en espagnol, langue par défaut, en anglais et en français) :

- **J'ai activé `defaultContentLanguageInSubdir: true`** (c'était `false` auparavant), de sorte que l'espagnol est désormais servi sous `/es/`, comme les autres langues sous la leur. Il m'a paru plus simple d'avoir chaque langue dans son propre dossier.
- **J'ai renommé les dossiers de contenu pour qu'ils portent le même nom dans toutes les langues.** Par exemple, `hola-mundo` et `bonjour-le-monde` sont devenus `hello-world`, et `sitio-personal` est devenu `personal-site`.

> [!TIP]
> Hugo relie un article à ses traductions lorsque les dossiers portent le même nom dans chaque langue. Ainsi, les fichiers de SEO relient chaque article à ses versions dans les autres langues. J'ai choisi l'anglais pour que toutes les clés soient dans la même langue, mais il n'est pas obligatoire que ce soit l'anglais : l'important est qu'elles coïncident. Chaque langue conserve ensuite son propre `slug` traduit.

Tout cela, bien que ce soit beaucoup de changements, n'a pas été le plus coûteux : ce que Hugo Blox avait déjà résolu n'a pas posé trop de problèmes. Le plus dur est venu ensuite.

## Le gros problème : le multilingue

Faire fonctionner le multilingue a été un casse-tête. Plus précisément, avoir la bio et le reste des données de l'auteur en plusieurs langues. La version publiée n'était pas à la hauteur de mes besoins, et j'ai fini par surcharger des partials de Hugo Blox en deux temps.

### Override 1 : données d'auteur par langue

Fichiers :

- `layouts/_partials/functions/get_author_profile.html`
- `layouts/_partials/functions/get_authors_data.html`

> [!WARNING]
> **Problème identifié :** la version publiée (v0.11.0) ne prenait pas en charge les données d'auteur multilingues dans des sous-dossiers (`data/<lang>/authors/`).

La solution existait déjà dans la branche `main` de Hugo Blox, j'ai donc porté cette logique (telle qu'elle était en mars 2026) pour fusionner les données de base de `data/authors/me.yaml` avec les traductions de chaque langue.

### Override 2 : le bloc de la bio

Le lendemain, le second front est apparu, dans `layouts/_partials/hbx/blocks/resume-biography-3/block.html`. Il y avait là deux problèmes distincts.

Le premier : le bloc affichait la `bio` en texte brut. Le gras, les liens et les paragraphes se perdaient. Là encore, c'était déjà résolu dans `main`, j'ai donc porté de là-bas la prise en charge de Markdown et d'`emojify`.

Le second était plus subtil. Les boutons du bloc utilisaient `relLangURL`, qui préfixe le chemin avec la langue. Pour une page, c'est logique, mais pas pour un fichier statique : le lien de téléchargement du CV, `/uploads/cv.pdf`, se transformait en `/es/uploads/...`, et le résultat était un 404. Le changement tenait en un seul mot :

```go-html-template
{{/* Avant : préfixe aussi les fichiers statiques avec la langue */}}
{{ $button_link = $button_link | relLangURL }}

{{/* Après : chemin absolu depuis la racine */}}
{{ $button_link = $button_link | relURL }}
```

## Comment défaire les overrides à l'avenir

Ces overrides sont des copies locales de partials de Hugo Blox, et n'ont de sens que tant que la version publiée ne résout pas ces problèmes. C'est pourquoi j'ai documenté dans le `README.md` du dépôt la procédure pour le vérifier à chaque mise à jour :

1. Mettre à jour le module Hugo Blox.
2. Renommer temporairement `layouts/_partials/functions/` en `layouts/_hidden_partials/functions/`, et `layouts/_partials/hbx/` en `layouts/_hidden_partials/hbx/`, pour que Hugo les ignore.
3. Lancer le site en local.
4. Vérifier :
   - que les blocs « Resume » s'affichent correctement dans **toutes les langues**,
   - que le **Markdown** de la bio (gras, liens) fonctionne toujours,
   - que le **bouton de téléchargement du CV** pointe vers le chemin racine, sans préfixe de langue.
5. Si tout fonctionne nativement, supprimer les overrides.

> [!TIP]
> **Leçon apprise :** si vous surchargez des partials d'un thème, notez par écrit pourquoi et comment vérifier s'ils sont encore nécessaires.

## Une source de vérité unique : web et CV

Il y a une dernière pièce que la mise à jour a entraînée, et qui définit la façon dont le [site]({{< ref "personal-site" >}}) est construit : les mêmes YAML d'auteur alimentent à la fois le web et le CV en PDF.

Sur le web, c'est Hugo Blox qui les consomme. Pour le PDF, j'utilise une image Docker maison avec Pandoc et XeLaTeX, qui fusionne `data/authors/me.yaml` avec `data/<lang>/authors/me.yaml`, et un filtre Lua qui adapte le Markdown et les icônes de Hugo à LaTeX (`moderncv`). Le PDF est généré dans GitHub Actions à chaque push.

Comme le modèle de données de l'auteur a changé, j'ai dû adapter aussi cette partie : l'entrypoint de l'image Docker, les modèles LaTeX et le filtre Lua. Par exemple, la liste `work` a été renommée `experience`.

---

J'ai profité de ce changement pour que le blog et les projets reflètent mieux mes intérêts actuels : moins de « tester pour tester » et plus d'**ingénierie appliquée**. Cette refonte est le point de départ d'une étape de publication technique et personnelle plus riche. Bienvenue !

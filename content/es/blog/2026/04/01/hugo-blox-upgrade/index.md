---
slug: actualizacion-hugo-blox-0-11-sitio-multilingue
title: "Actualizar Hugo Blox a v0.11.0 en un sitio multilingüe"
summary: "Crónica de la actualización de mi web de Hugo Blox v0.10.0 a v0.11.0: cambios rompedores, overrides para el multilingüe y cómo deshacerlos después."
date: 2026-04-01
tags:
  - Desarrollo de software
  - Hugo Blox
  - GitHub Actions
---

Este sitio tiene ya unos cuantos años: el primer post, un "Hola Mundo!", es del 14 de diciembre de 2019. Hoy funciona sobre Hugo y Hugo Blox, y a finales de marzo de 2026 (el 23 y el 24) tocó actualizarlo: de `blox-tailwind v0.10.0` a `blox v0.11.0`.

Sobre el papel era un único salto de versión. En la práctica fue un salto rompedor, y además me pilló en un momento curioso: v0.11.0 era la última versión publicada (salió el 2 de enero de 2026 en GitHub, y la v0.12.0 no llegaría hasta el 2 de abril), pero algunos de los bugs que me encontré ya estaban corregidos en la rama `main` de Hugo Blox, aunque sin publicar. Así que me tocó portarlos como overrides locales.

Cuento aquí cómo fue, por si a alguien que mantenga un sitio con Hugo Blox (sobre todo si es multilingüe) le ahorra algo de tiempo.

> [!NOTE]
> Todo lo que sigue describe la situación **en marzo de 2026** con Hugo Blox v0.11.0. Es muy probable que versiones posteriores ya resuelvan de forma nativa parte de lo que aquí sobrescribo.

## Lo que cambió con el salto

Lo primero que llama la atención es que el proyecto cambió de repositorio y de estructura de módulos. Las rutas que tenía en el sitio dejaron de existir:

```text
# Antes (v0.10.0)
github.com/HugoBlox/hugo-blox-builder/modules/blox-tailwind
github.com/HugoBlox/hugo-blox-builder/modules/blox-plugin-netlify
github.com/HugoBlox/hugo-blox-builder/modules/blox-plugin-reveal

# Después (v0.11.0)
github.com/HugoBlox/kit/modules/blox
github.com/HugoBlox/kit/modules/integrations/netlify
github.com/HugoBlox/kit/modules/slides
```

A partir de ahí, la lista de cambios fue larga:

- **Hugo** pasó de `0.152.1` a `0.156.0`. La versión está fijada en `hugoblox.yaml`, así que hay que acordarse de cambiarla también ahí.
- En `module.yaml`, los mounts pasaron de usar `includeFiles` a usar `files`.
- **Los datos del autor** dejaron de vivir en `content/<lang>/authors/admin/_index.md` y pasaron a ficheros de datos: `data/authors/me.yaml`, compartido entre idiomas, y `data/<lang>/authors/me.yaml`, con lo localizado. El avatar se movió a `assets/media/authors/me.jpg`.
- **La taxonomía `categories` desapareció** en favor de `tags`.
- Se añadió un `layouts/robots.txt`.
- Pasé de `pnpm` a `npm`, y `pagefind` (el buscador) quedó integrado en el `build`.
- **Workflows de GitHub Actions**: `build` y `deploy` son los que propone Hugo Blox. Yo añadí uno propio, `generate-cv`, para separar responsabilidades: la generación del CV tiene entidad propia.

Además de lo que imponía la nueva versión, aproveché para tomar dos decisiones propias pensando en el multilingüe (el sitio está en español, que es el idioma por defecto, inglés y francés):

- **Activé `defaultContentLanguageInSubdir: true`** (antes estaba a `false`), de modo que el español pasa a servirse bajo `/es/`, igual que los demás idiomas bajo el suyo. Me resultó más sencillo tener cada idioma en su propia carpeta.
- **Renombré las carpetas de contenido para que se llamen igual en todos los idiomas.** Por ejemplo, `hola-mundo` y `bonjour-le-monde` pasaron a ser `hello-world`, y `sitio-personal` pasó a ser `personal-site`.

> [!TIP]
> Hugo relaciona un artículo con sus traducciones cuando las carpetas se llaman igual en cada idioma. Así, los ficheros de SEO enlazan cada artículo con sus versiones en los otros idiomas. Yo elegí el inglés para que todas las claves estuvieran en el mismo idioma, pero no es obligatorio que sea inglés: lo importante es que coincidan. Cada idioma mantiene después su propio `slug` traducido.

Todo esto, aunque son muchos cambios, no fue lo que más me costó: lo que ya venía resuelto en Hugo Blox no dio demasiados problemas. Lo duro vino después.

## El problema gordo: el multilingüe

Hacer funcionar el multilingüe fue un dolor de cabeza. En concreto, tener la bio y el resto de datos del autor en varios idiomas. La versión publicada no daba la talla para lo que necesitaba, y acabé sobrescribiendo partials de Hugo Blox en dos tandas.

### Override 1: datos de autor por idioma

Ficheros:

- `layouts/_partials/functions/get_author_profile.html`
- `layouts/_partials/functions/get_authors_data.html`

> [!WARNING]
> **Problema identificado:** la versión publicada (v0.11.0) no soportaba datos de autor multilingües en subcarpetas (`data/<lang>/authors/`).

La solución ya existía en la rama `main` de Hugo Blox, así que porté esa lógica (tal y como estaba en marzo de 2026) para fusionar los datos base de `data/authors/me.yaml` con las traducciones de cada idioma.

### Override 2: el bloque de la bio

Al día siguiente apareció el segundo frente, en `layouts/_partials/hbx/blocks/resume-biography-3/block.html`. Aquí había dos problemas distintos.

El primero: el bloque mostraba la `bio` como texto plano. Negritas, enlaces y párrafos se perdían. De nuevo, en `main` ya estaba resuelto, así que porté de allí el soporte de Markdown y de `emojify`.

El segundo era más sutil. Los botones del bloque usaban `relLangURL`, que prefija la ruta con el idioma. Para una página tiene sentido, pero para un fichero estático no: el enlace de descarga del CV, `/uploads/cv.pdf`, acababa convertido en `/es/uploads/...`, y el resultado era un 404. El cambio fue de una sola palabra:

```go-html-template
{{/* Antes: prefija el idioma también a los ficheros estáticos */}}
{{ $button_link = $button_link | relLangURL }}

{{/* Después: ruta absoluta desde la raíz */}}
{{ $button_link = $button_link | relURL }}
```

## Cómo deshacer los overrides en el futuro

Estos overrides son copias locales de partials de Hugo Blox, y tienen sentido solo mientras la versión publicada no resuelva estos problemas. Por eso dejé documentado en el `README.md` del repositorio el procedimiento para comprobarlo en cada actualización:

1. Actualizar el módulo de Hugo Blox.
2. Renombrar temporalmente `layouts/_partials/functions/` a `layouts/_hidden_partials/functions/`, y `layouts/_partials/hbx/` a `layouts/_hidden_partials/hbx/`, para que Hugo los ignore.
3. Levantar el sitio en local.
4. Verificar:
   - que los bloques "Resume" se muestran bien en **todos los idiomas**,
   - que el **Markdown** de la bio (negritas, enlaces) sigue funcionando,
   - que el **botón de descarga del CV** apunta a la ruta raíz, sin prefijo de idioma.
5. Si todo funciona de forma nativa, borrar los overrides.

> [!TIP]
> **Lección aprendida:** si sobrescribes partials de un tema, deja escrito por qué y cómo comprobar si siguen haciendo falta.

## Una única fuente de verdad: web y CV

Hay una pieza más que la actualización arrastró, y que define cómo está montado el [sitio]({{< ref "personal-site" >}}): los mismos YAML de autor alimentan tanto la web como el CV en PDF.

En la web los consume Hugo Blox. Para el PDF uso una imagen Docker propia con Pandoc y XeLaTeX, que fusiona `data/authors/me.yaml` con `data/<lang>/authors/me.yaml`, y un filtro Lua que adapta el Markdown y los iconos de Hugo a LaTeX (`moderncv`). El PDF se genera en GitHub Actions en cada push.

Como el modelo de datos del autor cambió, también tuve que adaptar esta parte: el entrypoint de la imagen Docker, las plantillas LaTeX y el filtro Lua. Por ejemplo, la lista `work` pasó a llamarse `experience`.

---

He aprovechado este cambio para que el blog y los proyectos reflejen mejor mis intereses actuales: menos "probar por probar" y más **ingeniería aplicada**. Este rediseño es el punto de partida para una etapa de mayor publicación técnica y personal. ¡Bienvenidos!

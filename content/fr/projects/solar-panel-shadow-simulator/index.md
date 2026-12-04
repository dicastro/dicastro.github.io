---
slug: simulateur-ombres-panneaux-solaires
title: Simulateur d’ombres de panneaux solaires
summary: Outil web 3D pour analyser l’impact des ombres sur les installations photovoltaïques en toiture-terrasse et estimer leur production annuelle
date: 2026-06-16
lastmod: 2026-12-05
draft: false
tags:
  - Développement logiciel
  - React
  - Three.js
---

Le simulateur d’ombres de panneaux solaires est un outil web 3D qui analyse l’effet des ombres sur une installation photovoltaïque en toiture-terrasse et estime sa production annuelle. Il s’adresse aussi bien aux propriétaires de logements qu’aux installateurs solaires, et son interface est disponible en espagnol et en anglais. Les raisons de son développement sont expliquées dans [cet article de blog]({{< ref "blog/2026/06/16/why-i-built-a-solar-shadow-simulator" >}}).

## Cas d’usage

- Comparer des orientations ou des dispositions de panneaux avant de les installer
- Estimer l’effet de cheminées, de réservoirs d’eau, de structures voisines ou d’autres panneaux
- Décider s’il vaut la peine d’installer des optimiseurs, des dispositifs qui permettent à chaque panneau de travailler à son meilleur point même si d’autres sont à l’ombre
- Documenter une estimation de la production annuelle

## Ce que permet l’outil

L’installation est décrite dans un fichier de configuration JSON : la forme de la terrasse, les murs, les garde-corps, les groupes de panneaux et leur connexion électrique. Celle-ci comprend les *strings* (panneaux connectés en série) et les zones de chaque panneau protégées par des diodes de bypass, qui permettent au courant de contourner une zone à l’ombre. Les murs ne peuvent former entre eux que des angles de 90° ou de 180°.

À partir de cette configuration, le simulateur permet de :

- **Visualiser l’installation en 3D**, avec la position du soleil pour n’importe quelle date et heure
- **Détecter les ombres** sur chaque zone des panneaux, y compris celles projetées par d’autres panneaux
- **Estimer la puissance instantanée**, en tenant compte des diodes de bypass, des *strings*, de l’onduleur et des optimiseurs
- **Simuler une année complète** pour plusieurs configurations, éventuellement avec des données météorologiques historiques réelles provenant d’[Open-Meteo](https://open-meteo.com)
- **Comparer des configurations** à l’aide de graphiques des totaux annuels, de la répartition mensuelle, des courbes journalières et des cartes d’ombre par panneau
- **Générer des rapports PDF**
- **Exporter et importer des sauvegardes** de la configuration et des résultats

> [!NOTE]
> Les résultats sont des estimations.

## Fonctionnement et confidentialité

L’application est publiée comme site statique sur GitHub Pages et fonctionne entièrement dans le navigateur, sans backend. La configuration et les résultats sont enregistrés dans le navigateur lui-même et n’en sortent pas, à l’exception des coordonnées de l’installation, qui sont envoyées à l’API d’Open-Meteo si ses données météorologiques sont utilisées.

Elle est développée avec React, TypeScript, Three.js et Vite. Les ombres sont détectées par lancer de rayons (*raycasting*), accéléré par une structure BVH, et la simulation annuelle est répartie en parallèle entre les cœurs du processeur grâce aux Web Workers.

Les guides de [configuration](/solar-panel-shadow-simulator/docs/configuration-guide.en.html) (« Configuration guide »), de [vue 3D](/solar-panel-shadow-simulator/docs/render-guide.en.html) (« 3D View guide ») et de [simulation](/solar-panel-shadow-simulator/docs/simulation-guide.en.html) (« Simulation guide ») expliquent comment utiliser l’outil, et le [guide des concepts](/solar-panel-shadow-simulator/docs/concepts-guide.en.html) (« Concepts guide »), comment une installation solaire produit de l’électricité et comment l’ombre l’affecte. Ils sont disponibles en anglais et en espagnol.

{{< button url="/solar-panel-shadow-simulator" new_tab="true" size="lg" align="center" icon="hero/sparkles" >}}Ouvrir le simulateur{{< /button >}}

{{< embed platform="github" resource="dicastro/solar-panel-shadow-simulator" type="repo" >}}

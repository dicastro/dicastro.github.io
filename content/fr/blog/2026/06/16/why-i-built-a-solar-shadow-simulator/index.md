---
slug: vent-panneaux-solaires-simulateur-ombres-histoire
title: "Pourquoi j’ai développé un simulateur d’ombres pour panneaux solaires"
summary: "Le vent déplaçait mes panneaux solaires et personne ne pouvait me donner de données pour les repositionner. C’est ainsi qu’est né un simulateur d’ombres qui fonctionne dans le navigateur."
date: 2026-06-16
lastmod: 2026-12-05
draft: false
tags:
  - Développement logiciel
  - React
  - Three.js
---

Il y a des nuits de vent où j’ai du mal à dormir, et c’est la faute des panneaux solaires que j’ai sur ma terrasse. Je voulais les installer autrement, mais personne ne savait me dire, chiffres à l’appui, combien de production je perdrais à cause des ombres. Alors j’ai développé un [simulateur d’ombres de panneaux solaires]({{< ref "projects/solar-panel-shadow-simulator" >}}) pour le savoir.

## Neuf panneaux et beaucoup de vent

J’habite dans une maison mitoyenne avec un toit-terrasse plat et accessible. Il y a environ trois ans, nous avons remplacé la chaudière à gaz par une pompe à chaleur aérothermique et fait construire une piscine. Avec toute la consommation de la maison sur la facture d’électricité, installer des panneaux solaires était rentable et pouvait s’amortir en un temps raisonnable.

L’installation comptait neuf panneaux de 2x1 mètres et 415 Wc (environ 3,7 kWc au total) et un onduleur Huawei SUN2000. Ils avaient été montés en trois rangées de trois, collés les uns aux autres, comme un unique panneau géant. Il était orienté plein sud, avec 20° d’inclinaison, sur une structure qui le surélevait de 70 ou 80 cm, la hauteur du muret qui entoure la terrasse.

Rien n’était vissé au sol : la structure tenait grâce à du lest. C’était à ma demande. Nous avions eu des problèmes d’humidité, les réparer nous avait coûté assez cher et je ne voulais pas le moindre nouveau trou dans la terrasse.

Tout semblait parfait, jusqu’à l’arrivée des jours de vent. Là où j’habite, il y a de fortes rafales de nombreux jours par an, et je ne m’en étais pas rendu compte avant d’avoir les panneaux là-haut. Le vent a déplacé la structure, qui a cessé de bien reposer et de répartir le poids comme il le fallait. J’ai renforcé la fixation et je l’ai repositionnée comme j’ai pu, mais la remettre exactement à sa place était impossible et le résultat ne me convainquait pas. L’entreprise qui avait fait l’installation ne répondait plus.

Cela me causait beaucoup d’anxiété. Après plusieurs années comme ça, j’ai demandé des devis pour disposer les panneaux autrement. J’étais prêt à perdre de la production en échange de tranquillité et de sécurité.

## Beaucoup d’avis et aucune donnée

Plusieurs installateurs sont venus, et l’un d’eux m’a fait plusieurs propositions, dont certaines intéressantes. Le problème était de savoir comment le changement affecterait la production. Les réponses étaient du genre « moi, je pense que… » ou « vous allez perdre beaucoup ».

Ils m’ont fait douter. Si les ombres allaient réduire la production à zéro, cela n’avait aucun sens de dépenser de l’argent pour repositionner les panneaux. Autant les enlever.

J’avais besoin de comparer l’installation existante avec les nouvelles propositions, avec un minimum de précision. Le plus compliqué était de prendre en compte toutes les ombres possibles, et c’est là que le projet a commencé.

## Ce que j’attendais de l’outil

- **M’aider à décider avec des chiffres.** Cela paraît évident, mais c’était l’objectif principal. Le reste était secondaire
- **Coûter zéro euro.** Il devait être fiable et toujours disponible, mais sans louer de serveur ni payer chaque mois. C’est pourquoi je ne voulais pas de backend : il est difficile d’en avoir un qui tourne 24 h/24 gratuitement. Tout devait s’exécuter dans le navigateur
- **Respecter la vie privée.** Un calcul précis exige les coordonnées de la maison, qui sont une donnée sensible. Je ne voulais ni les stocker dans une base de données ni les envoyer à n’importe quel serveur. Seul Open-Meteo, le service de données météorologiques, les reçoit, et c’est facultatif : avec l’estimation géométrique, rien n’est envoyé
- **Servir à davantage de monde.** À des particuliers dans une situation proche de la mienne, ou à des professionnels qui voudraient justifier leurs propositions avec des données plutôt qu’avec des opinions. J’ai même fantasmé sur l’idée d’en tirer un revenu et de conclure un accord avec un installateur, même si je suis conscient que mon cas est très particulier

J’avais déjà publié [EnergyDatum]({{< ref "projects/energydatum" >}}) de cette façon, un autre outil web déployé sur GitHub Pages. Il fonctionnait très bien, mais le développement avait été tordu, un vrai travail de « je fais tout moi-même, de A à Z » : je n’avais utilisé aucun framework frontend, j’ai donc dû définir toute la structure moi-même, avec JavaScript, jQuery et Plotly pour les graphiques interactifs. Cette fois, j’ai préféré un framework : React. Mon domaine, c’est le backend avec Java et Spring, mais avec l’aide de l’IA, je me sentais capable de m’en sortir.

## Le résultat

L’application remplit tous les objectifs que je m’étais fixés. C’est un site statique sur GitHub Pages, sans backend, et elle permet de :

- Définir la forme de la terrasse, les murets, les garde-corps et la position des panneaux
- Voir l’installation et ses ombres en 3D, avec la production estimée à un moment donné
- Afficher les points vérifiés sur chaque panneau et ceux qui sont à l’ombre. Cela permet de comprendre pourquoi l’estimation annuelle donne un résultat étrange un jour ou un mois donné
- Comparer plusieurs dispositions de panneaux
- Estimer la production avec la météo des années précédentes
- Prendre en compte les optimiseurs, qui permettent à chaque panneau de travailler à son rythme même si d’autres sont à l’ombre
- Exporter des rapports PDF et sauvegarder des copies de la configuration

Il répartit aussi les calculs entre les threads disponibles du processeur pour aller plus vite. Le fonctionnement comme la configuration sont documentés, et sur la [page du projet]({{< ref "projects/solar-panel-shadow-simulator" >}}) tu trouveras les liens pour l’essayer.

## Le changement en vaut-il la peine ?

La nouvelle disposition utilise les mêmes panneaux, mais en trois rangées séparées, plus près du sol, avec 9° d’inclinaison et avec des optimiseurs. D’après le simulateur, elle produirait à peu près autant que l’installation actuelle, voire un peu plus.

Voici les chiffres, avec la météo de 2025 :

| Disposition | Production annuelle |
|---|---|
| Actuelle, production réelle | 5,55 MWh |
| Actuelle, selon le simulateur | 5,52 MWh |
| Nouvelle, selon le simulateur | 5,60 MWh |

L’estimation est très proche de la production réelle, mais il ne faut pas trop s’y fier, car elle dépend des dimensions. Si, dans la configuration, je place les panneaux actuels 10 cm plus haut, elle augmente de 4 %. Dans un prochain article, j’expliquerai le calcul plus en détail, chiffres à l’appui.

J’étais prêt à perdre de la production, et il se trouve que je peux rester à peu près au même niveau. Avec ce résultat, nous avons décidé de faire le changement. Mais nous attendrons la fin de l’été.

## Ce que j’ai appris

### Sur l’estimation de la production

C’est très complexe, car de nombreuses variables entrent en jeu : la position exacte des panneaux, les murs, les hauteurs, les inclinaisons… Et aussi les réglages du calcul lui-même, comme le nombre de points vérifiés dans chaque zone du panneau et le nombre de ceux qui doivent être à l’ombre pour considérer la zone comme perdue.

### Technique

- **Comment une installation produit de l’électricité.** Je comprends maintenant mieux les diodes qui divisent chaque panneau en zones, les *strings* (panneaux connectés en série à l’onduleur) et les optimiseurs
- **Comment les ombres sont calculées.** On lance des rayons depuis les panneaux vers le soleil pour voir si quelque chose les bloque (*ray casting*), et une structure de données appelée BVH accélère la recherche
- **Documenter, documenter, documenter.** Dès le début, il était clair pour moi qu’il fallait documenter les concepts et le développement, aussi bien sur le plan technique que fonctionnel
- **Ne pas avoir de backend est aussi une limite.** Un navigateur ne permet à un site web de lire des données d’un autre domaine que si ce domaine l’autorise (CORS). Je voulais utiliser PVGIS, qui estime la production d’une année type à partir des années passées et permet de se faire une idée des suivantes, mais il n’accepte pas les appels depuis le navigateur. Au final, j’ai utilisé l’API historique d’Open-Meteo, qui les accepte, même si elle ne contient que des données de dates passées

## Développer avec l’IA sans être spécialiste du frontend

Je n’ai pas utilisé le mode agent : je copiais-collais le code. Ainsi, j’étais un peu plus conscient de ce que je faisais et je repérais parfois des parties qui pouvaient être simplifiées. Mais quand le projet a pris de l’ampleur, j’ai senti que je perdais le contrôle. Je ne connais pas React, j’ai donc dû faire confiance aux technologies, à l’architecture et aux patterns que proposait l’IA. Je n’étais pas non plus familiarisé avec Three.js ni avec les formules d’angles et de projections, et c’est pourquoi j’ai essayé de documenter l’essentiel.

Le plus désespérant, c’étaient les erreurs que l’IA n’arrivait pas à corriger. Son explication était convaincante, mais le problème restait là. Avec le mode agent, cela aurait été plus facile. De plus, je n’avais pas d’abonnement payant : j’ai épuisé mes tokens à de nombreuses reprises et il fallait attendre pour continuer.

## Mise à jour : novembre 2026

Le changement est fait. Il y a maintenant trois rangées séparées de trois panneaux, tous avec optimiseur et 9° d’inclinaison, posés sur des socles en béton Sunballast qui font office de lest, là encore sans fixation au sol. Le bas des panneaux se trouve à un peu plus d’un demi-mètre du sol, et le haut ne dépasse que de 5 à 10 cm environ au-dessus du muret.

![Trois rangées de panneaux solaires presque à plat sur des socles en béton, sur un toit-terrasse](new-installation.jpg)

Quand j’ai repris les discussions après l’été, j’ai décidé d’ajouter aussi une batterie et le mode îlot, qui permet à l’installation de continuer à fonctionner en cas de coupure de courant. Lors de la grande panne d’électricité en Espagne, le courant a été coupé et c’était comme si je n’avais pas de panneaux.

Changer l’onduleur a été une décision collatérale. Les batteries Huawei étaient trop chères, et il était plus avantageux financièrement d’installer un onduleur et une batterie DEYE. En plus, ce n’est pas une solution fermée comme celle de Huawei : elle accepte des batteries d’autres marques. Par ailleurs, l’intégration de Huawei avec Home Assistant ne permettait pas une confidentialité totale, alors que celle de DEYE le permet.

Et le plus important : le problème du vent est résolu. Il ne reste plus qu’à attendre un an pour voir à quel point les estimations de production étaient précises.

## Correction : décembre 2026

La première version de cet article indiquait que le simulateur estimait 4,5 MWh pour l’ancienne installation, et j’attribuais l’écart avec la production réelle aux dimensions. En réalité, le simulateur avait une erreur : il supposait que, sans optimiseurs, le panneau le plus ombragé limitait tous ceux de son *string*. Les diodes permettent de contourner la partie à l’ombre, si bien que le reste continue de produire presque normalement.

C’est corrigé, et les chiffres de cet article sont les nouveaux. La conclusion ne change pas : la nouvelle disposition produirait à peu près autant que l’ancienne.

---
slug: le-cout-du-temps-pourquoi-retour-a-qnap
title: "Le coût du temps : pourquoi j'ai décidé de fermer mon Homelab et de revenir à QNAP"
summary: "Réflexion technique et personnelle sur le passage d'une infrastructure virtualisée complexe à un système équilibré, fondé sur l'efficacité et la simplicité."
date: 2026-03-01
tags:
  - QNAP
  - productivité
  - Home Assistant
  - self-hosting
  - homelab
---

## L'« échec » qui fut une réussite technique

Il y a environ un an, j'ai lancé le projet [Homelab Personnel]({{< ref "personal-homelab" >}}). Aujourd'hui, en annonçant son abandon, je veux commencer par mettre le mot « échec » entre guillemets. D'un point de vue technique, le projet a été un succès retentissant. J'ai réussi à atteindre un **MVP (Produit Minimum Viable)** pleinement fonctionnel, avec tous les services en marche, qui résolvait les faiblesses que j'avais identifiées dans mon [étape précédente]({{< ref "from-soldered-resistor-to-homelab-the-necessary-pivot" >}}) : accès extérieur sécurisé sans ports exposés, virtualisation totale et infrastructure reproductible.

Cependant, atteindre ce jalon m'a obligé à surmonter des obstacles techniques constants et à maîtriser un éventail de technologies qui ont représenté un apprentissage incalculable :

* **Automatisation professionnelle** : maîtrise d'Ansible, y compris l'usage des rôles pour réutiliser la logique et le développement de scripts complexes
* **Infrastructure as Code** : déploiement de machines virtuelles sur Proxmox via son API et utilisation d'Ubuntu avec cloud-init (clés SSH, réseau et logiciels préinstallés) pour qu'elles soient opérationnelles dès la première seconde
* **Réseau et sécurité** : configuration de Traefik avec Let's Encrypt, de Tailscale pour un accès distant invisible et d'AdGuard Home (découvert comme alternative à PiHole) comme DNS local pour supprimer la dépendance aux IP et aux fichiers hosts, y compris quand je me connecte depuis l'extérieur
* **Un domaine qui ne pointe nulle part** : un domaine à moi qui me permet de générer des certificats Let's Encrypt sans qu'il pointe vers aucune IP
* **Standardisation** : utilisation de Portainer, piloté via API depuis Ansible, pour centraliser l'installation des services sur les différentes machines virtuelles
* **Énergie** : configuration de NUT pour l'arrêt contrôlé avec l'onduleur

> [!TIP]
> **Leçon apprise** : le système était élégant, auditable et robuste. Il ne dépendait pas de tiers (sauf Tailscale) et j'avais un contrôle absolu sur chaque bit de mon réseau. Techniquement, c'était la solution « idéale ».

## La dure réalité : la maintenance comme second travail

Malgré le succès du MVP, le temps qui passait m'a fait remettre la solution en question. L'effort pour en arriver là avait été immense, et ce qui restait à faire n'était pas négligeable.

J'ai identifié trois problèmes critiques qui obscurcissaient l'avenir du Homelab :

* **Chantiers très complexes en suspens** : la solution était conçue avec deux MiniPC, mais je n'ai monté que le premier. Pour avoir un système de sauvegardes sérieux, je devais encore acheter le second, configurer Proxmox Backup Server et programmer les sauvegardes périodiques des VM
* **Le piège des mises à jour** : j'ai découvert qu'automatiser la détection des nouvelles versions de chaque service et garantir un processus « en un clic » avec rollback assuré était une tâche titanesque. Pendant le temps que j'ai mis à monter le MVP, plusieurs services étaient déjà devenus obsolètes
* **Perte de fonctionnalités** : en installant Home Assistant via Docker pour suivre la philosophie du Homelab, j'ai perdu la gestion native des sauvegardes et des mises à jour automatiques de l'écosystème OS

## Le facteur humain : le temps, une ressource rare

Étant père d'un enfant de 4 ans, mon temps est une ressource extrêmement limitée. Je suis arrivé à une conclusion de maturité technologique : **ce système n'est pas une fin, c'est un moyen**.

Mon objectif n'est pas de consacrer mes heures libres à être l'administrateur système de ma propre maison. Mon objectif est d'avoir une série de services opérationnels qui garantissent ma **vie privée**. Bricoler et apprendre est gratifiant, mais à ce stade de ma vie, je veux une solution qui fonctionne simplement et me permette de consacrer mon temps rare à ce qui me satisfait vraiment.

> [!WARNING]
> **Problème identifié** : le coût de maintenance d'une solution 100 % manuelle et indépendante était trop élevé. Je passais plus de temps à « réparer le serveur » qu'à « utiliser les services ».

## Le changement de perspective : le potentiel de Home Assistant

J'utilisais Home Assistant depuis des années presque par inertie, jusqu'à ce que j'approfondisse les **Custom Repos**. Cela a complètement changé ma vision :

* **Support officiel** : HA inclut déjà nativement des outils que j'avais sélectionnés pour le Homelab, comme **Tailscale** et **AdGuard Home**
* **Gestion simplifiée** : les dépôts personnalisés permettent d'installer des applications basées sur Docker qui s'intègrent aux sauvegardes natives, se mettent à jour en un clic et permettent un rollback simple en cas de problème
* **Automatisation avec GitHub Actions** : il est possible d'automatiser la détection des versions dans le dépôt pour que HA lui-même nous suggère la mise à jour

## La solution définitive : QNAP + Home Assistant (version 2026)

J'ai décidé de revenir à une version améliorée et professionnelle de ce qui avait déjà fonctionné pour moi par le passé, mais avec du matériel renouvelé et une configuration réfléchie :

**Le matériel**

* **QNAP TS-264** : un saut qualitatif par rapport au TS-251. Il dispose de 8 Go de RAM de série. J'ai installé **2 SSD NVMe de 500 Go (RAID1)** pour le système d'exploitation QTS et les applications (fluidité maximale) et **2 disques durs de 4 To (RAID1)** pour les données volumineuses
* **Raspberry Pi 5 (8 Go)** : avec un **SSD NVMe de 500 Go** monté dans un boîtier **Argon One V5**, qui offre une excellente dissipation passive (avec un ventilateur au cas où) et accepte un ou deux disques NVMe M.2, éliminant à jamais le risque des cartes SD
* **Écosystème officiel de Home Assistant** : j'en ai profité pour intégrer le matériel officiel (ZBE2 pour Zigbee, ZWA2 pour Z-Wave et Home Assistant Voice). Cela m'a permis de :
    * Me passer de hubs tiers (comme celui d'IKEA Tradfri)
    * Mettre à la retraite l'ancienne clé Z-Wave qui avait une résistance soudée
    * Supprimer Google Home pour gagner en vie privée réelle
    * Gagner en ordre visuel : tous ces appareils sont alimentés en USB par le RPI 5 lui-même, ce qui réduit drastiquement le nombre de transformateurs. C'est aussi ma façon de soutenir directement le projet (en plus de mon abonnement à Nabu Casa)

**Le [Home Assistant Applications Repository]({{< ref "home-assistant-apps-repository" >}})**

J'ai déployé mon propre dépôt pour inclure les services dont j'ai besoin :

* **ActualBudget** et **Tandoor Recipes**
* **Mailpit** : pour capturer les e-mails système sans configurer de serveurs externes.
* **Heimdall** : comme tableau de bord d'accueil (en remplacement de Homer, pour sa facilité d'édition via l'interface).
* **CouchDB pour Obsidian** : après avoir essayé Memos (qui ne me convainquait pas depuis le navigateur du téléphone) et Logseq (sans solution officielle et robuste pour synchroniser entre appareils), j'ai opté pour **Obsidian**. Il dispose d'une application mobile native et d'un plugin gratuit de synchronisation via CouchDB (hébergé sur mon HA) utilisé par plus de 500 000 utilisateurs, ce qui me donne confiance dans sa maintenance. Et la confidentialité est totale.

## Conclusion : la maturité plutôt que l'idéalisme

Cette solution « fonctionne tout simplement ». QNAP et Home Assistant sont des systèmes maintenus qui se mettent à jour sans effort. Je peux maintenant automatiser les sauvegardes vers le NAS et avoir quelque chose d'opérationnel sans sacrifier mes week-ends.

Il est vrai que, idéalement, Home Assistant devrait se limiter à la domotique. Mais la réalité est que son écosystème est la façon la plus efficace de gérer des services Docker pour quelqu'un qui valorise son temps. Cette fois, j'ai appliqué tout ce que j'avais appris, en m'assurant de comprendre chaque option avant de la configurer : **zéro port exposé, pas de MyQNAPCloud et usage strict de Tailscale**. J'ai documenté les détails de la configuration du NAS dans le [guide du QNAP TS-264]({{< ref "qnap-nas-deployment-guide" >}}).

> **Accepter une solution moins « puriste » n'est pas abandonner, c'est optimiser la ressource la plus précieuse que nous ayons : le temps.**

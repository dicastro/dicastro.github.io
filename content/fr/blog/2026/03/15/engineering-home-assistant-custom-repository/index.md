---
slug: ingenierie-depot-personnalise-home-assistant
title: "L'ingénierie derrière mon Custom Repository pour Home Assistant : découplage et automatisation"
summary: "Réflexions techniques et décisions de conception pour créer un dépôt d'applications évolutif, agnostique et efficace sous Home Assistant OS."
date: 2026-03-15
tags:
  - Home Assistant
  - Docker
  - CI/CD
  - DevOps
  - self-hosting
---

Après près d'un an passé à construire et à gérer une infrastructure complexe (plusieurs machines virtuelles sur Proxmox, chacune avec son propre démon Docker, Portainer connecté à toutes pour centraliser l'installation des conteneurs et décider sur quelle VM chacun tournait, et de vastes automatisations avec Ansible), on atteint un point de maturité technique où l'on commence à valoriser l'efficacité plutôt que la complexité. Mon retour vers un [Raspberry Pi 5 avec Home Assistant OS et un NAS QNAP]({{< ref "the-cost-of-time-why-i-moved-back-to-qnap" >}}) n'était pas une reddition, mais une optimisation. Cependant, je me suis vite heurté à une limite : les applications disponibles dans les dépôts officiels et communautaires ne couvrent pas toujours mes besoins spécifiques.

La solution a été de développer mon propre [Custom Repository]({{< ref "home-assistant-apps-repository" >}}). Y centraliser mes services me permet de profiter de la simplicité du RPi5, de la robustesse des sauvegardes intégrées de Home Assistant et de la facilité de mise à jour des versions en un seul clic, y compris la précieuse sauvegarde automatique avant la mise à niveau.

## Le stack d'applications

Mon objectif était d'exécuter un ensemble de services critiques pour mon quotidien, tout en préservant l'intégrité du système :

* **Actual Budget** : gestion des finances personnelles
* **Tandoor Recipes** : mon gestionnaire de recettes et de planification des repas
* **Mailpit** : pour lire les e-mails qu'envoient certaines applications (comme Vaultwarden ou Tandoor Recipes) sans avoir à monter un serveur de messagerie
* **Heimdall** : un tableau de bord élégant pour centraliser l'accès à mes services
* **CouchDB** : mis en place non pas pour le service lui-même, mais comme élément nécessaire à la synchronisation des notes Obsidian entre mes appareils

> [!NOTE]
> **Changement de concept** : il est important de noter que Home Assistant a fait évoluer sa nomenclature ; ce que nous connaissions auparavant comme « Add-ons » s'appelle désormais officiellement **« Applications »**.

## Le défi de la configuration dynamique

La plupart de ces applications se configurent par des variables d'environnement. Mon approche initiale a été d'utiliser le bloc `environment` natif de Home Assistant.

> [!CAUTION]
> **Problème identifié** : j'ai perdu un temps très précieux à essayer de rendre dynamiques les valeurs du bloc `environment`. Après de multiples essais, j'ai découvert que la documentation n'est pas claire à ce sujet : Home Assistant **ne permet pas** que ces variables référencent des valeurs saisies par l'utilisateur dans l'interface (UI).

Pour surmonter cette limite sans sacrifier l'expérience utilisateur, j'ai choisi de créer une **image Docker « wrapper »**. Cette image agit comme une enveloppe qui exécute un script `entrypoint` personnalisé. Ce script a accès au fichier JSON de configuration de l'utilisateur à l'exécution, ce qui permet d'exporter dynamiquement les variables d'environnement avant de lancer le service d'origine.

> [!TIP]
> **Recommandation** : lorsque plusieurs applications candidates peuvent répondre à un besoin, évaluez dans quelle mesure elles sont configurables par variables d'environnement. Plus elle est configurable par cette voie, plus elle sera facile à intégrer.

## Philosophie de conception : un découplage total

Créer un *wrapper* introduit une couche de complexité : le risque de se coupler trop étroitement à l'image de base. Pour éviter que la maintenance ne devienne ingérable, j'ai établi des principes de conception stricts :

### 1. Indépendance vis-à-vis du système d'exploitation
Pour que le dépôt soit agnostique et résistant au temps, mon script `entrypoint` doit en savoir le moins possible sur l'image de base : ni son système d'exploitation, ni les utilitaires qu'elle embarque, ni la façon dont l'application démarre. Il doit pourtant être capable de lire le JSON contenant la configuration de l'utilisateur que Home Assistant dépose dans le conteneur, de créer les variables d'environnement et de lancer le service exactement comme le ferait l'image d'origine.
* **Langage universel** : je préfère `sh` à `bash` ou `zsh`, car il est présent dans pratiquement toutes les images (notamment celles basées sur Alpine).
* **Outils standard** : je n'utilise que des outils universels comme `sed`, `grep` et `awk`.

> [!IMPORTANT]
> **Leçon apprise** : il est tentant d'utiliser `jq` pour parser le JSON de configuration de Home Assistant. Pourtant, `jq` n'est presque jamais préinstallé. L'installer implique de connaître le gestionnaire de paquets de l'image de base (`apk`, `apt`, `yum`), ce qui vous couple directement à l'OS. J'ai préféré compliquer le script avec `sed` et `awk` plutôt que de perdre cette indépendance.

### 2. Exceptions justifiées
Je ne me suis écarté de cette règle que lorsque le coût de ne pas le faire était plus élevé. Par exemple, j'ai installé `curl` dans des cas où il fallait exécuter un script d'initialisation tiers contenant une logique métier complexe. Mieux vaut dépendre de la présence de `curl` que d'essayer de reproduire une logique d'initialisation que le développeur d'origine pourrait modifier, cassant mon intégration.

### 3. Persistance et permissions
J'ai porté une attention particulière à l'emplacement des données. Il m'est parfois arrivé de manipuler les variables d'environnement de façon créative pour forcer les bases de données à s'enregistrer dans des chemins mappés par Home Assistant, afin d'assurer leur inclusion dans les sauvegardes automatiques. De même, je définis explicitement `PUID` et `PGID` pour éviter des conflits de permissions si l'utilisateur par défaut de l'image de base venait à changer à l'avenir.

### 4. Valeurs explicites
Même si une application a des valeurs par défaut, je préfère les définir explicitement dans le script. Si le développeur décide de changer un port ou un chemin par défaut dans une version future, ma configuration statique évitera que l'application cesse de fonctionner après la mise à jour.

## Workflow de mise à jour : un CI/CD sans friction

Pour garantir que le dépôt reste à jour sans intervention manuelle constante, j'ai conçu un workflow basé sur **GitHub Actions** :

1.  **Fichier `upgrade.yaml`** : un composant maison où je définis la version actuelle et la source (GitHub Releases ou Docker Hub Tags).
2.  **Automatisation hebdomadaire** : chaque lundi, un workflow GitHub Actions parcourt les fichiers `upgrade.yaml` et vérifie s'il existe de nouvelles versions.
3.  **Inspection avec Skopeo** : lorsqu'il détecte une nouvelle version, le workflow utilise `skopeo` pour inspecter les métadonnées de l'image d'origine. Il récupère les valeurs d'`ENTRYPOINT` et de `CMD` et les enregistre dans le `build.yaml` de Home Assistant.

> [!TIP]
> **Solution de découplage** : grâce à cette inspection, mon script wrapper peut lancer le service d'origine sans que j'aie besoin de regarder le code pour savoir comment il démarre. Cela rend le dépôt véritablement indépendant des applications qu'il contient.

### Robustesse du filtrage des versions
Le workflow ne se contente pas de prendre le dernier tag :
* Il utilise des **Regex** (définies dans `upgrade.yaml`) pour filtrer et s'assurer que nous ne téléchargeons que des versions finales, en ignorant les versions de développement ou instables.
* **Pagination intelligente** : si un service publie beaucoup de tags sur Docker Hub, le workflow pagine les résultats en les récupérant par ordre inverse de création (du plus récent au plus ancien) jusqu'à trouver un tag qui respecte la regex. Il y a un nombre maximal de pages pour que la recherche ne soit pas interminable, mais comme elle s'exécute chaque semaine, il est très difficile de les épuiser sans trouver une version finale.

Enfin, le workflow met automatiquement à jour la documentation pour qu'elle reste cohérente avec la nouvelle version. Le résultat est un système où Home Assistant détecte la nouvelle version, me la notifie et, en un seul clic, met à jour l'application, en faisant au préalable une sauvegarde automatique au cas où il faudrait revenir en arrière.

---

Cette approche applique des principes d'ingénierie logicielle pour obtenir une solution qui, bien que complexe à construire, est extrêmement simple et efficace dans son fonctionnement quotidien.

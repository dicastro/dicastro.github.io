---
slug: guide-technique-qnap-ts264-configuration-blindee
title: "Guide de référence : configuration technique et flux de données sur mon QNAP TS-264"
summary: "Documentation exhaustive sur la couche de stockage, la sécurité périmétrique invisible et la stratégie de sauvegarde 3-2-1 pour une infrastructure persistante."
date: 2026-04-07
tags:
  - QNAP
  - réseau
  - administration système
  - sauvegarde
  - sécurité
---

Ce document est un guide détaillé de la configuration de mon nouveau **QNAP TS-264**. Après une décennie avec un TS-251, cette transition n'est pas seulement un changement de matériel, mais une évolution vers un système conçu pour la vitesse, la sécurité et la résilience. J'écris ceci pour « mon moi du futur », afin que chaque décision technique soit consignée et comprise. J'ai raconté pourquoi je suis revenu à QNAP dans [Le coût du temps]({{< ref "the-cost-of-time-why-i-moved-back-to-qnap" >}}).

Le guide suit, à peu près, l'ordre dans lequel j'ai fait les choses. À chaque étape, j'explique les concepts propres à QNAP, ou communs à n'importe quel NAS, que j'ai dû comprendre pour décider, car des mois plus tard, c'est précisément ce qu'on oublie en premier.

## 1. Situation de départ et stratégie de synchronisation

Je viens d'un TS-251 avec 2 disques durs de 2 To en RAID1 où, après presque 10 ans d'utilisation, je n'ai occupé qu'entre 100 et 200 Go des 2 To disponibles. Mon flux de travail actuel repose sur un PC avec un **disque dur de 1 To dédié à Qsync**, qui a toutes les données du NAS synchronisées. J'ai aussi Qsync sur un portable.

Ce PC est vital pour :

* **Copie physique secondaire** : c'est une deuxième copie sur un autre appareil physique, bien qu'au même endroit. Elle remplit la première étape du 3-2-1
* **Agilité** : depuis le PC, je consulte photos, vidéos et documents en local, et les changements sont répliqués vers le NAS. C'est aussi de là que je crée normalement les nouveaux documents
* **Import de contenu tiers** : depuis le PC, j'importe les photos volumineuses, comme celles des séances professionnelles (quand nous engageons un photographe et qu'il nous remet les photos réalisées et retouchées, qui prennent souvent beaucoup de place)
* **Synchronisation mobile** : la majeure partie du contenu multimédia vient du téléphone. Elle arrive sur le NAS via **QFile Pro** (de façon unidirectionnelle, du téléphone vers le NAS) et de là est répliquée vers le PC

> [!NOTE]
> **La règle 3-2-1** : avoir **3** copies des données, sur **2** supports différents, dont **1** hors de chez soi. Dans mon cas : le NAS, le PC (autre appareil, même endroit) et OneDrive (hors de chez moi, voir section 6).

## 2. Couche de stockage : l'« effet SSD »

Le TS-264, contrairement au TS-251, accepte les SSD NVMe. Comme son prédécesseur, il a 2 baies pour disques durs.

J'ai trouvé deux façons de tirer parti des SSD :

1. **Y installer le système d'exploitation et les applications**
2. **Les utiliser comme cache**, ce qui oblige à installer le système sur les disques durs

Ma décision a été la première : **installer le système d'exploitation (QTS) et les applications QNAP sur les SSD**. Ainsi, les applications s'exécutent très vite, et les bases de données internes qu'elles créent sont elles aussi hébergées sur le SSD. L'exemple parlant est QuMagie, qui génère une base de données avec des miniatures, des visages identifiés et tout ce dont il a besoin pour fonctionner : étant sur le SSD, il est très rapide.

### Concepts fondamentaux

* **Storage Pool (pool de stockage)** : la base physique où l'on regroupe les disques (RAID). C'est la couche sur laquelle on crée ensuite les volumes, et où l'on configure la réserve de snapshots, le seuil d'alerte de capacité et le surprovisionnement
* **RAID1 (miroir)** : les deux disques stockent exactement la même chose. Si l'un meurt, l'autre continue de fonctionner avec toutes les données. Le prix à payer est que la capacité utile est celle d'un seul disque : 2 x 500 Go donnent environ 500 Go utiles, pas 1 To
* **Volume** : l'espace que voient réellement les dossiers partagés. QTS propose trois types :
    * **Thick (épais)** : réserve l'espace à l'avance dans le pool. Évite la fragmentation et offre de meilleures performances que *Thin*, idéal pour les applications et les bases de données
    * **Thin (fin)** : croît à la demande. N'occupe dans le pool que ce qu'il contient réellement
    * **Static (statique)** : créé directement sur les disques, sans pool intermédiaire. C'est pourquoi il n'accepte pas les snapshots
* **Volume système** : le volume où QTS est installé. En installant le système sur le SSD, ce volume devient le volume système, et c'est là que finissent les applications et leurs données internes
* **Surprovisionnement (over-provisioning)** : espace du SSD laissé inutilisé pour que le contrôleur du disque gère mieux l'usure et maintienne les performances quand le disque se remplit. Un SSD très plein est moins performant. QTS réserve le pourcentage indiqué sur chaque SSD du groupe RAID, et il peut être réduit plus tard. Ne s'applique qu'aux SSD

### Les trois réglages optionnels du Storage Pool

Lors de la création d'un pool de stockage, l'assistant de QTS 5 propose trois réglages optionnels. J'ai utilisé les trois :

| Réglage                                 | Ce qu'il fait                                                                      | Ma valeur                  |
|:----------------------------------------|:-----------------------------------------------------------------------------------|:---------------------------|
| **Surprovisionnement SSD**              | Réserve un % de chaque SSD pour améliorer les performances d'écriture et prolonger sa durée de vie | 10 % (uniquement sur le pool SSD) |
| **Seuil d'alerte**                      | QTS avertit quand l'espace utilisé du pool atteint ce %                            | 80 %                       |
| **Espace garanti pour les snapshots**   | Réserve de l'espace du pool pour qu'il y ait toujours de la place pour de nouveaux instantanés | 20 %             |

> [!IMPORTANT]
> **La réserve de snapshots compte comme de l'espace utilisé.** Du point de vue du pool, l'espace garanti pour les snapshots est déjà occupé, même s'il n'existe encore aucun instantané. C'est pourquoi il entre dans le calcul du seuil d'alerte : volume + réserve de snapshots est ce qu'il faut comparer aux 80 %.

### Go contre Gio : pourquoi les disques « rétrécissent »

Les fabricants vendent en **base 10** (1 Go = 1 000 000 000 octets ; 1 To = 10¹² octets). QTS, comme la plupart des systèmes d'exploitation, mesure en **base 2** (1 GiB = 2³⁰ = 1 073 741 824 octets ; 1 TiB = 2⁴⁰ octets). Les octets sont les mêmes, mais le nombre affiché est plus petit :

| Disque acheté  | Octets réels     | Ce qu'affiche QTS  |
|:---------------|:-----------------|:-------------------|
| 500 Go (SSD)   | 500 × 10⁹        | **465 GiB**        |
| 4 To (HDD)     | 4 × 10¹²         | **3,64 TiB**       |

Tous les calculs ci-dessous utilisent les chiffres en GiB/TiB, qui sont ceux qu'affiche QNAP.

### La séquence d'installation

> [!TIP]
> **Leçon apprise** : pour forcer le système à s'installer sur les SSD, j'ai réalisé le Wizard initial **avec seulement les SSD installés**, sans les disques durs.

L'ordre exact a été :

1. Installer dans le NAS **uniquement les deux SSD**, sans les disques durs
2. Démarrer le NAS et suivre le **wizard de configuration initiale**
3. Créer le storage pool `SSDSystem` avec les 2 SSD en **RAID1**, en configurant les trois réglages optionnels (surprovisionnement, alerte et réserve de snapshots)
4. Créer un **volume thick** dans le pool (en choisissant entre thick, thin et static), avec une taille calculée pour que l'alerte à 80 % ne se déclenche pas d'emblée (détail ci-dessous)
5. Le système étant déjà en marche (et QTS sur le SSD comme volume système), **installer toutes les applications** : aussi bien celles que je savais que j'allais utiliser que celles que je pensais pouvoir utiliser à l'avenir, pour garantir qu'elles s'installaient sur le SSD. Par exemple :
    * **Container Station** : pour que les conteneurs aillent plus vite. Je ne prévois d'en exécuter aucun pour l'instant, mais ainsi je suis prêt
    * **Plex** : je ne l'utiliserai pas à court terme, mais bien à moyen ou long terme, pour ma musique et pour un film ou une série à l'occasion
6. Toutes les applications étant installées, **installer les disques durs** et répéter les mêmes étapes (pool, réglages, volume thick)

### Configuration détaillée

#### SSDSystem (RAID1 - Applications et système d'exploitation)

* **Disques** : 2 x 500 Go (que le système voit comme 465 GiB)
* **Surprovisionnement (10 %)** : je réserve 45 GiB. Entre cette réserve et ce que consomme le RAID1 lui-même, l'espace disponible tombe à **410 GiB**
* **Snapshots (20 %)** : je réserve **82 GiB** (calculé sur les 410 GiB)
* **Alerte de capacité (80 %)** : se déclenche à **328 GiB** (calculé sur les 410 GiB)
* **Volume thick** : j'ai alloué **220 GiB**
    * *Calcul de sécurité* : 220 (volume) + 82 (snapshots) = 302 GiB. Étant inférieur à 328 GiB, l'alerte ne se déclenche pas au départ

#### HDDData (RAID1 - Stockage massif)

* **Disques** : 2 x 4 To (que le système voit comme 3,64 TiB). Le surprovisionnement ne s'applique pas ici : c'est une technique pour les SSD
* **Capacité disponible** : 3,63 TiB (le RAID1 consomme aussi un peu d'espace)
* **Snapshots (20 %)** : je réserve **0,73 TiB** (calculé sur les 3,63 TiB)
* **Alerte de capacité (80 %)** : se déclenche à **2,9 TiB** (calculé sur les 3,63 TiB)
* **Volume thick** : j'ai alloué **2,1 TiB**
    * *Calcul de sécurité* : 2,1 + 0,73 = 2,83 TiB (juste en dessous du seuil d'alerte de 2,9 TiB)

Récapitulatif des deux pools :

| Élément                        | SSDSystem | HDDData            |
|:-------------------------------|:----------|:-------------------|
| Capacité achetée               | 500 Go    | 4 To               |
| Capacité en base 2             | 465 GiB   | 3,64 TiB           |
| Surprovisionnement             | 10 %      | Non applicable     |
| Disponible dans le pool        | 410 GiB   | 3,63 TiB           |
| Réserve snapshots (20 %)       | 82 GiB    | 0,73 TiB           |
| Seuil d'alerte (80 %)          | 328 GiB   | 2,9 TiB            |
| Volume thick                   | 220 GiB   | 2,1 TiB            |
| Volume + snapshots             | 302 GiB   | 2,83 TiB           |

## 3. Structure des dossiers partagés

J'ai conçu un schéma qui sépare la performance de la persistance :

| Dossier                  | Pool      | Objectif                                                 | Sauvegarde cloud ? |
|:-------------------------|:----------|:---------------------------------------------------------|:-------------------|
| **Documents**            | HDDData   | Documents en général (factures, contrats, tableurs, etc) | Oui                |
| **Downloads**            | SSDSystem | Téléchargements temporaires QGet (ménage le disque dur)  | Non                |
| **HomeAssistantBackups** | HDDData   | Sauvegardes complètes de Home Assistant                  | Oui                |
| **ManualBackups**        | HDDData   | Sauvegardes manuelles et du système QTS                  | Oui                |
| **MediaArchive**         | HDDData   | Multimédia RAW ou tiers (non indexé)                     | Oui                |
| **MediaGallery**         | HDDData   | Multimédia traité pour la consultation (indexé)          | Oui                |
| **MediaLibrary**         | HDDData   | Stockage à long terme des téléchargements (QGet).        | Non                |
| **MediaMobile**          | HDDData   | Photos/vidéos des téléphones via **QFile Pro** (indexé)  | Oui                |
| **Music**                | HDDData   | Ma collection historique de musique.                     | Oui                |

Quelques détails que le tableau ne reprend pas :

* **Downloads** est sur le SSD parce que les téléchargements arrivent petit à petit, et j'évite ainsi de nombreuses petites écritures sur les disques durs. Pour moi, ce que je télécharge avec QGet est temporaire : on le consomme dans un délai raisonnable et on l'efface. C'est pourquoi il n'entre pas dans la sauvegarde
* **MediaLibrary** est l'endroit prévu pour conserver plus longtemps ce qui est téléchargé avec QGet. Pour l'instant je ne l'utilise pas, et il n'entre pas non plus dans la sauvegarde
* **ManualBackups** conserve les copies que je fais à la main et ponctuellement, ainsi que la sauvegarde du système (section 6)
* **MediaArchive** et **MediaGallery** contiennent le même type de contenu : du multimédia de tiers, ou à moi mais pas fait avec le téléphone (par exemple, avec un appareil photo reflex). La différence est le format : dans `MediaArchive`, il est en RAW ou peu compressé, pour le conserver, pas pour le regarder ; dans `MediaGallery`, il est traité et compressé pour être consulté
* **Music** est ma musique d'il y a un sacré nombre d'années, d'avant l'existence des plateformes de streaming

### MediaMobile : un dossier par téléphone

Dans `MediaMobile`, je crée un dossier par téléphone, et dans chacun, deux sous-dossiers :

* **Cámara** : on synchronise l'appareil photo du téléphone
* **Selección manual** : on synchronise un autre dossier du téléphone. Les photos et vidéos que me envoient des tiers via des applications de messagerie et que je veux conserver, je les déplace dans ce dossier, et c'est ainsi qu'elles finissent sur le NAS. La sélection est manuelle et consciente

Je configure la synchronisation des deux dossiers sur le téléphone avec **QFile Pro**, qui permet de synchroniser des dossiers du téléphone avec le NAS.

### Multimedia Console et indexation

J'ai configuré comme sources de contenu dans **Multimedia Console** uniquement les dossiers `MediaMobile` et `MediaGallery`. Cela signifie que les miniatures et la reconnaissance par IA de QuMagie ne travailleront que sur ces dossiers, en ignorant les « archives mortes » de `MediaArchive`.

## 4. Utilisateurs et accès sécurisé

* **Administration** : l'utilisateur `admin` est désactivé. Le wizard initial de QTS propose désormais de créer son propre utilisateur administrateur et, ce faisant, désactive `admin` automatiquement. Quand j'ai configuré le TS-251, ce n'était pas le cas : `admin` restait actif et j'ai dû me créer un utilisateur à la main pour ne pas l'utiliser. Je ne sais pas dans quelle version cela a changé
* **Connexion sans mot de passe** : mon utilisateur administrateur personnel se connecte **sans mot de passe** via **QNAP Authenticator**
* **Utilisateurs de service** :
    * `homeassistantbackups` : utilisé par Home Assistant pour envoyer ses sauvegardes sur le NAS. Accès exclusif à son dossier `HomeAssistantBackups`
    * `homeassistantmonitor` : utilisé par l'intégration QNAP de Home Assistant pour superviser le NAS. Il a besoin de permissions déléguées de « Surveillance du système »

## 5. Réseau et sécurité : le périmètre invisible

* **IP statique** : réservée sur le routeur (DHCP associé à l'adresse MAC du NAS)
* **Accès externe** : uniquement via **Tailscale** (VPN), installé en dehors du NAS. C'est l'unique point d'entrée
* **Proxy et DNS** : j'utilise **AdGuard Home** comme DNS local et **Nginx Proxy Manager (NPM)**, qui tourne sur Home Assistant, pour les certificats SSL (Let's Encrypt). Dans AdGuard, j'ai une entrée *wildcard* pour mon domaine : tous les sous-domaines pointent vers le proxy, et le proxy redirige chacun vers son service, le NAS compris
* **Le dilemme HTTP** : la connexion interne Proxy -> NAS passe en HTTP. Comme rien n'est exposé à internet et que j'utilise un VPN, le risque est infime comparé à la complexité de gérer des certificats Let's Encrypt internes sur le NAS sans MyQNAPCloud

Sur ce dernier point : le plus correct serait de chiffrer aussi le tronçon proxy -> NAS, mais cela exige un certificat sur le NAS. Je crois que QTS peut générer des certificats Let's Encrypt, mais je ne sais pas quel domaine il utiliserait ni s'il nécessiterait MyQNAPCloud. Il me faudrait plus de temps de recherche et je n'y vois pas de grand bénéfice : si quelqu'un pénétrait dans mon réseau local, le problème serait bien plus grave que le fait que le proxy et le NAS communiquent en HTTP.

J'utilise le nom DNS du NAS dans les applications mobiles et quand j'accède au NAS depuis le navigateur du PC.

> [!WARNING]
> **Problème identifié avec Qsync** : en utilisant le nom DNS du proxy, je subissais des déconnexions. **Solution** : j'ai configuré Qsync sur le PC par **IP directe** du NAS (qui est statique via la MAC). Sur le téléphone, le DNS fonctionne parfaitement.

> [!NOTE]
> **Solution pas tout à fait comprise** : je ne sais pas avec certitude pourquoi cela échouait. Je soupçonne la taille des fichiers et une configuration manquante dans le proxy host de NPM. Pour ne pas me compliquer la vie, et comme l'IP est réservée sur le routeur, je suis passé par l'IP.

Dans l'application mobile qui envoie aussi des fichiers (QFile Pro), j'utilise le nom DNS, en passant par le proxy, et je n'ai pas eu de problèmes. Si un jour l'envoi d'un fichier échouait, j'appliquerais la même solution : ne pas passer par le proxy.

Une alternative plus élégante pour continuer à utiliser un nom DNS sans passer par le proxy serait de créer dans AdGuard Home une **entrée spécifique pour le NAS qui pointe directement vers son IP**, au-dessus du wildcard. Le revers : avec ma configuration actuelle, cette connexion ne serait plus chiffrée. Pour la chiffrer, il me faudrait un certificat sur le NAS lui-même, avec la recherche et la configuration que cela implique.

### Le cas MyQNAPCloud

Les notifications de QNAP nécessitent MyQNAPCloud. J'ai décidé de **ne pas l'utiliser** pour les notifications ni pour l'accès : aucune application mobile QNAP ne l'a configuré. La seule exception est l'application **Authenticator**, car c'est une exigence technique de QNAP pour la connexion sans mot de passe.

Renoncer à MyQNAPCloud signifie renoncer aux notifications de QNAP. Pour avoir un minimum de supervision, j'utilise l'intégration de Home Assistant avec l'utilisateur `homeassistantmonitor` et une automatisation qui m'envoie une notification sur le téléphone si le système ne va pas bien. C'est plus limité que toutes les options de notification de QNAP, mais je préfère ne pas utiliser MyQNAPCloud, et sur le TS-251 je n'utilisais pas non plus les notifications.

## 6. Instantanés (snapshots) et sauvegardes

### Snapshots : l'assurance-vie

Un instantané fige l'état d'un volume à un moment précis. Sur QNAP, ils fonctionnent au niveau bloc et avec du *copy-on-write* :

* **À la création** : elle est quasi instantanée et, au début, ne prend pratiquement rien. Elle ne copie pas les données : elle « marque » seulement quels blocs composent le volume à ce moment-là
* **Ensuite** : quand un bloc change ou est supprimé, le bloc d'origine est conservé pour l'instantané. L'instantané ne croît qu'avec les blocs qui ont changé depuis sa prise. C'est pourquoi ils sont incrémentaux
* **Si rien ne change** : un nouvel instantané ne consomme presque rien
* **À l'atteinte du maximum configuré** : le plus ancien est supprimé
* **Où ils vivent** : dans le même pool. C'est pour cela qu'existe la réserve de 20 % : elle garantit qu'il y a toujours de la place pour de nouveaux instantanés

Ma programmation :

| Pool      | Fréquence       | Rétention     |
|:----------|:----------------|:--------------|
| SSDSystem | Quotidienne, 04:00 | 7 versions |
| HDDData   | Quotidienne, 04:15 | 30 versions |

Ils sont utiles contre les suppressions accidentelles ou les attaques de malware (y compris ransomware) : il suffit de revenir à un instantané antérieur.

> [!WARNING]
> **Un instantané n'est pas une sauvegarde.** Il vit sur les mêmes disques que les données. Si le pool ou le NAS est perdu, ils sont perdus avec lui. C'est pour cela qu'existent les copies de la section suivante.

### Sauvegarde du système et HBS3

1. **Sauvegarde QTS** : quotidienne (00:30), chiffrée, dans `ManualBackups`
2. **Sauvegarde cloud** : quotidienne (05:00), chiffrée, sur OneDrive via HBS3

#### Sauvegarde du système (configuration du NAS)

C'est une copie de toute la configuration du NAS. Quand j'ai configuré le TS-251, on ne pouvait pas l'automatiser : il fallait la faire à la main et elle générait un fichier. Maintenant, on peut la programmer. Je l'ai en quotidien à **00:30**, stockée dans `ManualBackups/qnap/ts264` et **chiffrée avec une clé**.

#### Sauvegarde des données dans le cloud avec HBS3

La copie hors de chez soi du 3-2-1 va sur **OneDrive**. **Hybrid Backup Sync 3 (HBS3)** facilite beaucoup la création de sauvegardes et leur envoi vers un fournisseur cloud. Cette copie est aussi **chiffrée avec une clé**, différente de celle de la sauvegarde du système.

| Paramètre                   | Valeur                                                                                                |
|:----------------------------|:------------------------------------------------------------------------------------------------------|
| Programmation               | Quotidienne, 05:00                                                                                    |
| Dossiers                    | `Documents`, `HomeAssistantBackups`, `ManualBackups`, `MediaArchive`, `MediaGallery`, `MediaMobile`, `Music`, `homes` |
| Rétention                   | 30 versions                                                                                           |
| Vérification rapide         | Dimanches, 07:00                                                                                      |
| Vérification du contenu     | Le 1er de chaque mois, 08:00                                                                          |
| Déduplication               | QuDedup activé                                                                                        |
| Chiffrement                 | Oui, avec clé propre                                                                                  |

`homes` est le dossier partagé où QTS stocke les dossiers personnels de chaque utilisateur. `Downloads` et `MediaLibrary` sont exclus volontairement (section 3).

La vérification rapide est un contrôle léger de la copie ; celle du contenu examine les données en profondeur, et c'est pourquoi je la fais moins souvent.

#### QuDedup : ce que c'est et comment il optimise

**QuDedup** est la technologie de déduplication propre à QNAP au sein de HBS 3 :

* **À la source et par blocs** : le NAS découpe les données en blocs et détecte les blocs répétés avant de les envoyer. Un bloc déjà présent à destination n'est pas transféré à nouveau. Cela réduit la bande passante, le temps et la taille de la copie
* **Chiffrement à la source** : les données sortent du NAS déjà chiffrées
* **Format propriétaire** : à destination, elles sont stockées au format `.qdff`, propriétaire de QNAP
* **Restaurable sans NAS** : avec l'outil gratuit **QuDedup Extract Tool** (Windows, macOS et Ubuntu), on peut restaurer même sans aucun NAS. Très pertinent pour le plan de désastre (section 7)
* **Renommer est gratuit** : si je renomme un fichier, seules les métadonnées sont envoyées
* **Exigence matérielle** : ne fonctionne que sur les NAS avec CPU x86 (Intel ou AMD). Le TS-264 embarque un processeur Intel, donc il convient
* **Une nuance** : pour les fichiers vidéo, QNAP recommande des snapshots plutôt que la déduplication

#### À quoi ressemble chaque copie dans le cloud

* **La première copie est complète** : tous les blocs uniques sont envoyés
* **Les suivantes sont incrémentales** : seuls les nouveaux blocs uniques sont envoyés, et ils s'ajoutent au même magasin dédupliqué. Ce qui est généré chaque jour est proportionnel à ce qui a changé, pas au total
* **Les suppressions** sont marquées, rien n'est renvoyé
* **Versions** : elles sont conservées selon la politique de rétention. Il y en a une simple (N versions ou N jours) et une intelligente (horaire, quotidienne, hebdomadaire, mensuelle). J'utilise la simple avec 30 versions ; avec une copie quotidienne, cela fait environ un mois d'historique
* **À la restauration** : pas besoin d'appliquer à la main une chaîne d'incrémentaux. L'outil reconstruit n'importe quelle version directement depuis le magasin dédupliqué

## 7. Chargement initial et plan de désastre

Comme le PC avait déjà toutes les données, au lieu de copier d'un NAS à l'autre, j'ai chargé les données avec **Qsync depuis le PC** :

1. J'ai mis en pause sur le PC la synchronisation avec l'ancien NAS (TS-251)
2. J'ai configuré la synchronisation avec le nouveau NAS (TS-264) et je l'ai aussi mise en pause
3. J'ai déplacé localement le contenu des dossiers synchronisés de l'ancien NAS vers les nouveaux dossiers synchronisés du TS-264
4. J'ai repris la synchronisation avec le nouveau NAS dossier par dossier

Comme je l'ai expliqué dans la section 5, Qsync sur le PC ne passe pas par le proxy : il se connecte directement au NAS par IP et sans chiffrement.

### Le kit d'urgence (indispensable)

Je me suis rendu compte d'une faille critique. Tout ce qui est important est chiffré, et presque toutes les clés vivent au même endroit : le gestionnaire de mots de passe (VaultWarden, qui tourne sur Home Assistant).

| Élément chiffré                                      | Où il est stocké                                           | Où se trouve la clé   |
|:-----------------------------------------------------|:-----------------------------------------------------------|:----------------------|
| Sauvegardes de Home Assistant (incluent VaultWarden et ses données) | NAS                                         | Gestionnaire de mots de passe |
| Sauvegarde du système du TS-264                      | NAS                                                        | Gestionnaire de mots de passe |
| Sauvegarde des données du NAS (HBS3, inclut les deux précédentes) | OneDrive                                      | Gestionnaire de mots de passe |
| Export JSON du gestionnaire de mots de passe (fait à la main une fois) | Un dossier du NAS (inclus dans HBS3) et, via Qsync, mon PC et mon portable | Je la mémorise |

Le problème, c'est le scénario de **catastrophe totale, où il ne me reste que OneDrive** : la sauvegarde est chiffrée, et la clé est dans un gestionnaire de mots de passe qui n'existe plus. L'export JSON comme les sauvegardes de Home Assistant (avec VaultWarden dedans) se trouvent précisément à l'intérieur de cette sauvegarde chiffrée.

Pour éviter le blocage total, j'ai créé un **ZIP chiffré en AES-256 avec un mot de passe (que, lui, je mémorise)** qui contient un TXT avec les clés de chiffrement :

* Clé de chiffrement de HBS3 (sauvegarde des données sur OneDrive)
* Clé de chiffrement de la sauvegarde du système QTS
* Clé de chiffrement des sauvegardes de Home Assistant

Le ZIP est sur mon PC et à la **racine de OneDrive, en dehors des sauvegardes du NAS**, pour qu'il ne dépende de rien qu'il faille déchiffrer au préalable. Les deux seules clés qui ne sont écrites nulle part, celle du ZIP lui-même et celle de l'export de VaultWarden, je les mémorise.

Avec le ZIP, même s'il ne me reste que OneDrive, je peux le télécharger, l'ouvrir et, avec la clé de HBS3, restaurer les données (avec QuDedup Extract Tool si je n'ai pas de NAS). Cela me rend, entre autres, les sauvegardes de Home Assistant (et avec elles VaultWarden), la sauvegarde du système et l'export JSON du gestionnaire de mots de passe, et j'ai les clés pour tous les déchiffrer.

Ce ZIP est ma « clé maîtresse » en cas de catastrophe totale : il me permet de déchiffrer le nécessaire et de commencer à récupérer des choses.

## 8. Applications mobiles

| Application       | Pour quoi je l'utilise                                                                                                             | MyQNAPCloud ? |
|:------------------|:-----------------------------------------------------------------------------------------------------------------------------------|:--------------|
| **QManager**      | Consulter l'état général et quelques tâches d'administration, comme mettre à jour le firmware                                      | Non           |
| **QFile Pro**     | Consulter des documents, en envoyer ponctuellement depuis le téléphone et synchroniser l'appareil photo et le dossier de sélection manuelle (section 3) | Non  |
| **QuMagie**       | Voir les photos et vidéos du NAS                                                                                                   | Non           |
| **Authenticator** | Connexion sans mot de passe                                                                                                        | Oui           |

* **Authenticator** est la seule application avec MyQNAPCloud configuré : sans lui, elle ne peut pas fonctionner
* Les autres ont besoin d'une connexion directe au NAS : soit je suis sur le réseau local, soit je suis connecté au VPN
* **Toutes** les applications sont protégées par un code PIN

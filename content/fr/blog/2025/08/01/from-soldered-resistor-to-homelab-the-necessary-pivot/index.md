---
slug: de-la-resistance-soudee-au-homelab-le-changement-necessaire
title: "De la résistance soudée au Homelab : la fin d'une époque et un changement de cap"
summary: "Chronique d'une décennie d'apprentissage autour de la vie privée et du self-hosting : du matériel rafistolé d'un QNAP à l'ambition d'un Homelab virtualisé avec Proxmox."
date: 2025-08-01
tags:
  - homelab
  - QNAP
  - Confidentialité
  - self-hosting
  - Proxmox
---

## Le point de départ : la quête de souveraineté numérique

Il y a environ dix ans, mon rapport à la technologie a connu un virage fondamental. J'ai commencé à prendre conscience de la fragilité de la vie privée à l'ère des grands clouds et j'ai décidé que je voulais être le **seul propriétaire de mes données**. L'idée était simple mais ambitieuse : ne plus dépendre de tiers pour mes besoins numériques quotidiens.

Après avoir étudié les options du marché, j'ai opté pour l'écosystème **QNAP**. À l'époque, c'était le choix qui me semblait le plus mûr : il proposait des applications multiplateformes, aussi bien pour ordinateur que pour mobile, et évoluait en permanence. Mon objectif était ambitieux :

* **Remplacer Dropbox et Google Drive** : avec les outils de synchronisation de QNAP
* **Remplacer Google Photos** : avec une application capable de reconnaître les visages, de créer des chronologies, de géolocaliser les images et de reconnaître des objets
* **Remplacer Google Keep** : en centralisant mes notes sur un serveur sous mon contrôle

QNAP offrait en outre deux choses qui ont fini de me convaincre : un système très simple pour faire des **sauvegardes chiffrées dans le cloud** et **MyQNAPCloud**, un service pour se connecter au NAS depuis l'extérieur via les serveurs de QNAP.

Pour concrétiser cette vision, j'ai acheté un QNAP **TS-251** avec 2 disques durs de 2 To en RAID1 et 2 Go de RAM (celle livrée d'origine). C'était mon premier gros pari sur le self-hosting. Au fil des ans, le NAS est devenu de plus en plus lent et j'ai porté la RAM au maximum supporté (4 Go) pour essayer d'améliorer les performances.

> [!TIP]
> **Leçon apprise sur la redondance** : au fil des années, j'ai eu des pannes de disque dur à deux reprises. Ma règle depuis est stricte : si un disque tombe en panne et que les deux ont été achetés en même temps, le second a de fortes chances de lâcher bientôt. Par précaution, je remplace toujours les deux disques simultanément.

## L'arrivée de Home Assistant : au-delà du stockage

Peu après, ma curiosité m'a mené à **Home Assistant**. Sa philosophie m'a fasciné : une solution domotique qui ne vous enchaînait pas à un fabricant précis et qui respectait scrupuleusement la vie privée.

J'ai commencé avec un Raspberry Pi (qui a évolué avec le temps d'une version 3 à un **4B de 8 Go** avec une carte SD de 32 Go). Mon réseau domotique est devenu un creuset de technologies : des ampoules IKEA Tradfri pour le salon et un relais double Z-Wave pour la cuisine. J'ai même sacrifié un peu de ma vie privée en connectant un Google Home pour donner des commandes vocales, en acceptant ce *trade-off* au nom du confort.

Dans le cadre de cette évolution vers le Raspberry Pi 4B, je me suis heurté à un obstacle technique : la clé USB Z-Wave que j'utilisais a cessé de fonctionner. Apparemment, il y avait un problème de compatibilité entre le firmware de la clé et les ports USB du nouveau RPI, qui ne la détectait pas. Après avoir fouillé les forums, j'ai trouvé un utilisateur qui avait documenté une solution : souder une petite résistance sur la clé elle-même. J'ai fait la modification et, effectivement, l'appareil est revenu à la vie. Même s'il ne m'a plus jamais posé de problème, cet incident a planté en moi une première graine d'incertitude quant à la fiabilité de mon matériel « rafistolé ».

Cependant, j'ai vite découvert que Home Assistant était bien plus que des lumières et des relais. Il est devenu mon couteau suisse de services :

* **VaultWarden** : comme gestionnaire de mots de passe (remplaçant tous mes mots de passe répétés par des mots de passe uniques et complexes)
* **WireGuard** : pour avoir un VPN sécurisé vers mon réseau local
* **NGINX Proxy Manager** : pour gérer un domaine avec SSL
* **NUT** : pour gérer l'arrêt contrôlé grâce à un onduleur
* **DNS dynamique** : comme je n'avais pas d'IP fixe, Home Assistant mettait à jour le DNS de mon domaine pour qu'il pointe toujours vers l'IP de ma maison

> [!WARNING]
> **Problème identifié** : pendant des années, Home Assistant et QNAP ont permis des mises à jour en un seul clic. Cependant, dans les premières phases de Home Assistant, les breaking changes étaient fréquents. J'ai passé d'innombrables heures à chercher comment réparer des configurations que le système cessait tout simplement de prendre en charge après une mise à jour.

## L'accumulation des faiblesses : un système à bout de souffle

Au fil du temps, ma liste mentale des « choses qui ne vont pas » ne cessait de s'allonger. Le système qui m'avait paru robuste un jour commençait à montrer des fissures inquiétantes :

1. **Matériel insuffisant** : le TS-251 était exaspérant de lenteur, surtout avec les applications de notes et de photos. Même avec la RAM portée à 4 Go, les performances étaient médiocres et il n'y avait plus de marge d'amélioration physique
1. **Risque sur le stockage** : même si je n'ai jamais perdu de données, je vivais avec la peur constante de la défaillance de la carte SD du Raspberry Pi, un problème documenté par des milliers d'utilisateurs
1. **Dépendances mal comprises** : je n'étais pas à l'aise avec le fait que Home Assistant héberge des services aussi critiques que mon gestionnaire de mots de passe ou mon reverse proxy. Pour moi, HA devait faire de la domotique, et les autres services avaient besoin de leur propre indépendance
1. **Failles de sécurité par méconnaissance** : à l'époque, le volume d'informations et d'options me submergeait. J'ai commis des erreurs de débutant :
   * J'ai exposé des ports du QNAP et de Home Assistant directement sur le routeur
   * J'ai activé UPnP pour faciliter l'ouverture des ports
   * Je ne comprenais pas des outils comme MyQNAPCloud et je configurais des choses « à l'aveugle » sans savoir si elles étaient nécessaires
   * **Conséquence** : chaque jour, je recevais des tentatives de connexion échouées sur le QNAP, ce qui m'obligeait à configurer des blocages après échecs répétés
   * **Ironie** : j'avais monté un VPN WireGuard que je n'utilisais jamais. Les ports étant ouverts, j'y accédais directement depuis l'extérieur
1. **Sauvegardes artisanales** : je faisais les sauvegardes de Home Assistant à la main, périodiquement, et je les envoyais manuellement sur le NAS. À l'époque, Home Assistant ne proposait rien de mieux
1. **Des services sans foyer** : j'avais commencé à utiliser d'autres services, comme ActualBudget, que je gardais sur un PC et démarrais chaque fois que je voulais l'utiliser. Comme il s'agissait de conteneurs Docker, ils pouvaient tourner aussi bien sur le QNAP (avec Container Station) que sur Home Assistant, mais la maintenance, la persistance des données et les sauvegardes étaient une autre histoire. Pour cette même difficulté, je mettais de côté d'autres services que je voulais essayer, comme Tandoor Recipes (recettes de cuisine) ou PiHole (blocage des publicités)

> [!NOTE]
> **Une solution que je n'avais pas comprise à l'époque** : j'avais un domaine pointant en permanence vers l'IP de ma maison (mise à jour via DNS dynamique), ce qui me gênait de plus en plus mais que je ne savais pas éviter si je voulais un accès depuis l'extérieur.

## Ce que j'ai appris en chemin

Tandis que la liste des défauts s'allongeait, celle des solutions possibles faisait de même :

* Les nouveaux modèles de QNAP permettaient d'ajouter des **SSD comme cache**, ce qui améliorait considérablement les performances
* Il était désormais possible de connecter facilement un **SSD au Raspberry Pi** et d'oublier la carte SD
* J'ai découvert **Tailscale**, un VPN qui n'a besoin d'ouvrir aucun port sur le routeur
* Et j'ai pris trois décisions fermes : je ne voulais **aucun port exposé** sur le routeur, je ne voulais pas que **mon domaine pointe vers l'IP de ma maison**, et la solution devait malgré tout me permettre d'**accéder depuis l'extérieur**

## Le déclencheur : la chirurgie de la résistance

Le point de non-retour est arrivé le jour où le QNAP TS-251 a cessé de démarrer. Après avoir vérifié que les disques étaient sains, j'ai trouvé le diagnostic sur un forum : une **défaillance de l'horloge du processeur Intel Celeron**.

Un utilisateur avait documenté de façon magistrale comment souder une résistance de 100 ohms sur la carte mère pour « tromper » le système et le ressusciter. Sans rien à perdre, j'ai fait l'opération. **Ça a marché**. Mais l'incertitude était totale. Ce n'était qu'un rafistolage, un compte à rebours. Il me fallait une nouvelle solution avant que le patch ne lâche définitivement. Il faut dire que ce patch m'offrait quelque chose de précieux : du temps pour changer de solution sereinement et appliquer toutes les améliorations que j'avais identifiées. Tout ne serait pas résolu, mais les choses iraient beaucoup mieux.

## Le changement de cap : le projet Homelab

Cet incident a été le catalyseur qui m'a fait tout remettre à plat. Je ne voulais pas simplement acheter un autre NAS et répéter les mêmes erreurs. J'ai décidé de faire le saut vers un **MiniPC avec Proxmox**.

Ce changement de paradigme m'offrait :

* **De la vraie puissance** : un processeur moderne, beaucoup plus de RAM et de la scalabilité
* **Virtualisation et Docker** : standardiser l'installation des logiciels et séparer Home Assistant des services critiques comme **VaultWarden**
* **Une sécurité invisible** : remplacer l'ouverture de ports par **Tailscale**. Même s'il dépend d'un tiers (dont la partie open source me permet de l'auditer), il me permet d'éliminer toute exposition sur le routeur
* **Un proxy prêt pour Docker** : remplacer NGINX Proxy Manager par **Traefik**, qui s'intègre facilement avec Let's Encrypt
* **L'indépendance vis-à-vis de QNAP** : remplacer ses applications natives par **OwnCloud** (fichiers) et **Immich** (photos/vidéos). À l'exception de Tailscale, je ne dépendrais plus d'aucun tiers, pas même de QNAP
* **L'infrastructure as code** : utiliser **Ansible** pour automatiser toute l'installation, afin qu'en cas de catastrophe le système soit reproductible sans manipulations manuelles
* **De nouveaux horizons** : pouvoir enfin faire tourner des services qui me posaient problème auparavant, comme ActualBudget, Tandoor Recipes ou PiHole

C'est ainsi qu'est né le projet [Homelab Personnel]({{< ref "personal-homelab" >}}). Il ne s'agit pas seulement de nouveau matériel : c'est un manifeste de la façon dont je conçois aujourd'hui la vie privée, la maintenance et le contrôle total sur mes services. Le voyage du « rafistolage » à l'infrastructure professionnelle ne fait que commencer.

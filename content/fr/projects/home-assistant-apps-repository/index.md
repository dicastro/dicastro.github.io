---
slug: depot-applications-home-assistant-personnalise
title: Home Assistant Applications Repository
summary: Dépôt personnalisé d'applications pour Home Assistant OS, optimisé pour la persistance des données, l'automatisation des mises à jour et le découplage technique
date: 2026-03-01
tags:
  - Domotique
  - Home Assistant
  - GitHub Actions
---

Ce projet est un **Custom Repository** conçu spécifiquement pour l'écosystème **Home Assistant**. Son objectif est de centraliser et de faciliter le déploiement de services essentiels qui ne sont disponibles ni dans les dépôts officiels ni dans les dépôts communautaires.

Le dépôt a été développé selon des principes d'ingénierie logicielle qui privilégient le **découplage**. Chaque application qui en a besoin utilise une image « wrapper » avec un script de démarrage agnostique, ce qui permet de détecter automatiquement les nouvelles versions, de mettre à jour en un clic et de conserver une compatibilité totale avec le système de sauvegardes natif de Home Assistant.

## Applications incluses

Actuellement, le dépôt propose les applications suivantes :

* **Actual Budget** : outil de gestion des finances personnelles axé sur la confidentialité
* **Tandoor Recipes** : gestionnaire complet de recettes, de planification des repas et de listes de courses
* **Mailpit** : serveur SMTP avec interface web pour lire les e-mails envoyés par d'autres applications, sans avoir besoin d'un véritable serveur de messagerie
* **Heimdall** : tableau de bord de navigation pour centraliser l'accès à tous les services du réseau local
* **Obsidian LiveSync DB** : instance de CouchDB configurée spécifiquement pour le plugin Self-hosted LiveSync, qui synchronise les notes d'Obsidian entre appareils

## Fonctionnalités principales

* **Persistance garantie** : toutes les applications sont configurées pour que leurs bases de données et leurs fichiers critiques soient stockés dans la partition de données de Home Assistant, afin de garantir leur inclusion dans les sauvegardes globales
* **Mises à jour en un clic** : un workflow hebdomadaire GitHub Actions avec Skopeo détecte les nouvelles versions stables et met à jour le dépôt. Home Assistant notifie la mise à jour, l'applique en un clic et peut faire une sauvegarde automatique préalable pour revenir facilement en arrière en cas de problème
* **Architecture agnostique** : les conteneurs sont conçus pour être indépendants du système d'exploitation de base de l'image d'origine, ce qui réduit les pannes dues aux changements de dépendances externes

{{< embed platform="github" resource="dicastro/homeassistant-apps" type="repo" >}}

## Articles associés

* [L'ingénierie derrière mon Custom Repository pour Home Assistant : découplage et automatisation]({{< ref "engineering-home-assistant-custom-repository" >}})

---
slug: custom-home-assistant-apps-repository
title: Home Assistant Apps Repository
summary: Custom app repository for Home Assistant OS, optimized for data persistence, automated updates and technical decoupling
date: 2026-03-01
tags:
  - Home Automation
  - Home Assistant
  - GitHub Actions
---

This project is a **Custom Repository** designed specifically for the **Home Assistant** ecosystem. Its goal is to centralize and simplify the deployment of essential services that are not available in the official or community repositories.

The repository was developed following software engineering principles that prioritize **decoupling**. Each application that needs it uses a "wrapper" image with an agnostic startup script, which makes it possible to detect new versions automatically, update with one click and keep full compatibility with Home Assistant's native backup system.

## Included Apps

Currently, the repository offers the following apps:

* **Actual Budget**: Privacy-focused personal finance management tool
* **Tandoor Recipes**: All-in-one manager for recipes, meal planning and shopping lists
* **Mailpit**: SMTP server with a web interface to read the emails sent by other applications, without needing a real mail server
* **Heimdall**: Navigation dashboard to centralize access to all the services on the local network
* **Obsidian LiveSync DB**: CouchDB instance configured specifically for the Self-hosted LiveSync plugin, which syncs Obsidian notes between devices

## Key Features

* **Guaranteed Persistence**: All applications are configured so that their databases and critical files are stored in Home Assistant's data partition, ensuring they are included in the global backups
* **One-Click Updates**: A weekly GitHub Actions workflow with Skopeo detects new stable versions and updates the repository. Home Assistant notifies of the update, applies it with one click and can make an automatic backup beforehand to easily roll back if something fails
* **Agnostic Architecture**: The containers are designed to be independent of the original image's base operating system, minimizing failures caused by changes in external dependencies

{{< embed platform="github" resource="dicastro/homeassistant-apps" type="repo" >}}

## Related articles

* [The Engineering Behind My Custom Repository for Home Assistant: Decoupling and Automation]({{< ref "engineering-home-assistant-custom-repository" >}})

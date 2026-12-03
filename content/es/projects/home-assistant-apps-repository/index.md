---
slug: repositorio-propio-home-assistant
title: Home Assistant Applications Repository
summary: Repositorio personalizado de aplicaciones para Home Assistant OS, optimizado para la persistencia de datos, la automatización de actualizaciones y el desacoplamiento técnico
date: 2026-03-01
tags:
  - Domótica
  - Home Assistant
  - GitHub Actions
---

Este proyecto consiste en un **Custom Repository** diseñado específicamente para el ecosistema de **Home Assistant**. Su objetivo es centralizar y facilitar el despliegue de servicios esenciales que no se encuentran disponibles en los repositorios oficiales ni comunitarios.

El repositorio ha sido desarrollado bajo principios de ingeniería de software que priorizan el **desacoplamiento**. Cada aplicación que lo necesita utiliza una imagen "wrapper" con un script de inicio agnóstico, lo que permite detectar nuevas versiones de forma automática, actualizar con un clic y mantener total compatibilidad con el sistema de backups nativo de Home Assistant.

## Aplicaciones Incluidas

Actualmente, el repositorio ofrece las siguientes aplicaciones:

* **Actual Budget**: Herramienta de gestión financiera personal basada en la privacidad
* **Tandoor Recipes**: Gestor integral de recetas, planificación de comidas y listas de la compra
* **Mailpit**: Servidor SMTP con interfaz web para leer los correos que envían otras aplicaciones, sin necesidad de un servidor de correo real
* **Heimdall**: Dashboard de navegación para centralizar el acceso a todos los servicios de la red local
* **Obsidian LiveSync DB**: Instancia de CouchDB configurada específicamente para el plugin Self-hosted LiveSync, que sincroniza las notas de Obsidian entre dispositivos

## Características Principales

* **Persistencia Garantizada**: Todas las aplicaciones están configuradas para que sus bases de datos y archivos críticos se almacenen en la partición de datos de Home Assistant, asegurando que se incluyan en las copias de seguridad globales
* **Actualizaciones en un Clic**: Un workflow semanal de GitHub Actions con Skopeo detecta las nuevas versiones estables y actualiza el repositorio. Home Assistant notifica la actualización, la aplica con un clic y puede hacer un backup automático previo para volver atrás fácilmente si algo falla
* **Arquitectura Agnóstica**: Los contenedores están diseñados para ser independientes del sistema operativo base de la imagen original, minimizando fallos por cambios en dependencias externas

{{< embed platform="github" resource="dicastro/homeassistant-apps" type="repo" >}}

## Artículos relacionados

* [La ingeniería detrás de mi Custom Repository para Home Assistant: Desacoplamiento y Automatización]({{< ref "engineering-home-assistant-custom-repository" >}})
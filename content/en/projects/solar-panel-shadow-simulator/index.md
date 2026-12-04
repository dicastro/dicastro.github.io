---
slug: solar-panel-shadow-simulator
title: Solar panel shadow simulator
summary: 3D web tool to analyze the impact of shadows on rooftop photovoltaic installations and estimate their annual production
date: 2026-06-16
lastmod: 2026-12-05
draft: false
tags:
  - Software Development
  - React
  - Three.js
---

The solar panel shadow simulator is a 3D web tool that analyzes how shadows affect a rooftop photovoltaic installation and estimates its annual production. It is aimed at both homeowners and solar installers, and its interface is available in Spanish and English. The reason for its development is explained in [this blog post]({{< ref "blog/2026/06/16/why-i-built-a-solar-shadow-simulator" >}}).

## Use cases

- Compare panel orientations or layouts before installing them
- Estimate the effect of chimneys, water tanks, neighboring structures or other panels
- Decide whether it is worth installing optimizers, devices that let each panel work at its best point even if others are in the shade
- Document an estimate of annual production

## What it can do

The installation is described in a JSON configuration file: the shape of the terrace, the walls, the railings, the groups of panels and their electrical connection. This includes the *strings* (panels connected in series) and the zones of each panel protected by bypass diodes, which let current bypass a shaded zone. Walls can only form 90° or 180° angles with each other.

From that configuration, the simulator lets you:

- **View the installation in 3D**, with the position of the sun for any date and time
- **Detect shadows** on each zone of the panels, including those cast by other panels
- **Estimate instantaneous power**, taking into account bypass diodes, strings, the inverter and optimizers
- **Simulate a full year** for several configurations, optionally with real historical weather data from [Open-Meteo](https://open-meteo.com)
- **Compare configurations** with charts of annual totals, monthly distribution, daily curves and per-panel shadow maps
- **Generate PDF reports**
- **Export and import backups** of the configuration and results

> [!NOTE]
> The results are estimates.

## How it works and privacy

The application is published as a static site on GitHub Pages and runs entirely in the browser, with no backend. The configuration and results are stored in the browser itself and never leave it, except for the installation's coordinates, which are sent to the Open-Meteo API if its weather data is used.

It is built with React, TypeScript, Three.js and Vite. Shadows are detected through raycasting, accelerated with a BVH structure, and the annual simulation is split in parallel across the processor cores using Web Workers.

The [Configuration guide](/solar-panel-shadow-simulator/docs/configuration-guide.en.html), [3D View guide](/solar-panel-shadow-simulator/docs/render-guide.en.html) and [Simulation guide](/solar-panel-shadow-simulator/docs/simulation-guide.en.html) explain how to use the tool, and the [Concepts guide](/solar-panel-shadow-simulator/docs/concepts-guide.en.html) explains how a solar installation produces power and how shade affects it.

{{< button url="/solar-panel-shadow-simulator" new_tab="true" size="lg" align="center" icon="hero/sparkles" >}}Open the simulator{{< /button >}}

{{< embed platform="github" resource="dicastro/solar-panel-shadow-simulator" type="repo" >}}

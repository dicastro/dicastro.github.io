---
slug: simulador-sombras-paneles-solares
title: Simulador de sombras de paneles solares
summary: Herramienta web 3D para analizar el impacto de las sombras en instalaciones fotovoltaicas de azotea y estimar su producción anual
date: 2026-06-16
lastmod: 2026-12-05
draft: false
tags:
  - Desarrollo de software
  - React
  - Three.js
---

El simulador de sombras de paneles solares es una herramienta web 3D que analiza cómo afectan las sombras a una instalación fotovoltaica de azotea y estima su producción anual. Está dirigida tanto a propietarios de viviendas como a instaladores solares, y su interfaz está disponible en español e inglés. El motivo de su desarrollo se explica en [este artículo del blog]({{< ref "blog/2026/06/16/why-i-built-a-solar-shadow-simulator" >}}).

## Casos de uso

- Comparar orientaciones o distribuciones de paneles antes de instalarlos
- Estimar el efecto de chimeneas, depósitos de agua, estructuras vecinas u otros paneles
- Decidir si compensa instalar optimizadores, dispositivos que permiten a cada panel trabajar en su mejor punto aunque otros estén en sombra
- Documentar una estimación de producción anual

## Qué permite hacer

La instalación se describe en un fichero de configuración JSON: la forma de la terraza, los muros, las barandillas, los grupos de paneles y su conexión eléctrica. Esta incluye los *strings* (paneles conectados en serie) y las zonas de cada panel protegidas por diodos de bypass, que permiten que la corriente evite una zona sombreada. Los muros solo pueden formar ángulos de 90° o 180° entre sí.

A partir de esa configuración, el simulador permite:

- **Ver la instalación en 3D**, con la posición del sol para cualquier fecha y hora
- **Detectar las sombras** en cada zona de los paneles, incluidas las que proyectan otros paneles
- **Estimar la potencia instantánea**, teniendo en cuenta diodos de bypass, *strings*, inversor y optimizadores
- **Simular un año completo** para varias configuraciones, opcionalmente con datos meteorológicos históricos reales de [Open-Meteo](https://open-meteo.com)
- **Comparar configuraciones** con gráficos de totales anuales, distribución mensual, curvas diarias y mapas de sombra por panel
- **Generar informes PDF**
- **Exportar e importar copias de seguridad** de la configuración y los resultados

> [!NOTE]
> Los resultados son estimaciones.

## Funcionamiento y privacidad

La aplicación se publica como sitio estático en GitHub Pages y funciona íntegramente en el navegador, sin backend. La configuración y los resultados se guardan en el propio navegador y no salen de él, salvo las coordenadas de la instalación, que se envían a la API de Open-Meteo si se utilizan sus datos meteorológicos.

Está desarrollada con React, TypeScript, Three.js y Vite. Las sombras se detectan mediante trazado de rayos (*raycasting*), acelerado con una estructura BVH, y la simulación anual se reparte en paralelo entre los núcleos del procesador con Web Workers.

Las guías de [configuración](/solar-panel-shadow-simulator/docs/configuration-guide.es.html), [vista 3D](/solar-panel-shadow-simulator/docs/render-guide.es.html) y [simulación](/solar-panel-shadow-simulator/docs/simulation-guide.es.html) explican el uso de la herramienta, y la [guía de conceptos](/solar-panel-shadow-simulator/docs/concepts-guide.es.html), cómo produce una instalación solar y cómo le afecta la sombra.

{{< button url="/solar-panel-shadow-simulator" new_tab="true" size="lg" align="center" icon="hero/sparkles" >}}Abrir el simulador{{< /button >}}

{{< embed platform="github" resource="dicastro/solar-panel-shadow-simulator" type="repo" >}}

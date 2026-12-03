---
slug: el-coste-del-tiempo-por-que-he-vuelto-a-qnap
title: "El coste del tiempo: Por qué he decidido cerrar mi Homelab y volver a QNAP"
summary: "Reflexión técnica y personal sobre el paso de una infraestructura virtualizada compleja a un sistema equilibrado basado en la eficiencia y la simplicidad."
date: 2026-03-01
tags:
  - QNAP
  - productividad
  - Home Assistant
  - self-hosting
  - homelab
---

## El "fracaso" que fue un éxito técnico

Hace aproximadamente un año inicié el proyecto de [Homelab Personal]({{< ref "personal-homelab" >}}). Hoy, al anunciar su discontinuación, quiero empezar entrecomillando la palabra "fracaso". Desde un punto de vista técnico, el proyecto ha sido un éxito rotundo. Logré alcanzar un **MVP (Producto Mínimo Viable)** plenamente funcional, con todos los servicios en marcha, que resolvía las debilidades que había identificado en mi [etapa anterior]({{< ref "from-soldered-resistor-to-homelab-the-necessary-pivot" >}}): acceso exterior seguro sin puertos expuestos, virtualización total y una infraestructura replicable.

Sin embargo, alcanzar este hito me obligó a superar baches técnicos constantes y a dominar un abanico de tecnologías que han supuesto un aprendizaje incalculable:

* **Automatización profesional**: Dominio de Ansible, incluyendo el uso de roles para reutilizar lógica y el desarrollo de scripts complejos
* **Infraestructura como Código**: Despliegue de máquinas virtuales en Proxmox mediante su API y el uso de Ubuntu con cloud-init (claves SSH, red y software preinstalado) para que estuvieran operativas desde el primer segundo
* **Redes y Seguridad**: Configuración de Traefik con Let's Encrypt, Tailscale para el acceso remoto invisible y AdGuard Home (descubierto como alternativa a PiHole) como DNS local para eliminar la dependencia de IPs y ficheros hosts, también cuando me conecto desde el exterior
* **Un dominio que no apunta a ninguna parte**: Un dominio propio que me permite generar certificados de Let's Encrypt sin tenerlo apuntando a ninguna IP
* **Estandarización**: Uso de Portainer gestionado vía API desde Ansible para centralizar la instalación de los servicios en las distintas máquinas virtuales
* **Energía**: Configuración de NUT para el apagado controlado con el SAI

> [!TIP]
> **Lección aprendida**: El sistema era elegante, auditable y robusto. No dependía de terceros (salvo Tailscale) y tenía un control absoluto sobre cada bit de mi red. Técnicamente, era la solución "idónea".

## La dura realidad: El mantenimiento como segundo trabajo

A pesar del éxito del MVP, el paso del tiempo me hizo replantearme la solución. El esfuerzo para llegar hasta aquí había sido inmenso, y lo que quedaba por delante no era menor.

Identifiqué tres problemas críticos que empañaban el futuro del Homelab:

* **Pendientes de alta complejidad**: La solución estaba diseñada con dos MiniPC, pero solo llegué a montar el primero. Para tener un sistema de backups serio, todavía tenía que adquirir el segundo, configurar Proxmox Backup Server y programar las copias periódicas de las VMs
* **La trampa de las actualizaciones**: Descubrí que automatizar la detección de nuevas versiones de cada servicio y asegurar un proceso de "un click" con rollback garantizado era una tarea titánica. En el tiempo que tardé en montar el MVP, varios servicios ya se habían quedado obsoletos
* **Pérdida de funcionalidades**: Al instalar Home Assistant vía Docker para seguir la filosofía del Homelab, perdí la gestión nativa de backups y actualizaciones automáticas del ecosistema OS

## El factor humano: El tiempo como recurso escaso

Siendo padre de una criatura de 4 años, mi tiempo es un recurso extremadamente limitado. He llegado a una conclusión de madurez tecnológica: **este sistema no es el fin, es un medio**.

Mi objetivo no es dedicar mis horas libres a ser un Administrador de Sistemas de mi propia casa. Mi objetivo es tener una ristra de servicios operativos que garanticen mi **privacidad**. El trastear y aprender es gratificante, pero en esta fase de mi vida, quiero una solución que simplemente funcione y me permita dedicar mi escaso tiempo a lo que realmente me satisface.

> [!WARNING]
> **Problema identificado**: El coste de mantenimiento de una solución 100% manual e independiente era demasiado alto. Estaba dedicando más tiempo a "arreglar el servidor" que a "usar los servicios".

## El cambio de perspectiva: El potencial de Home Assistant

Llevaba años usando Home Assistant casi por inercia, hasta que profundicé en los **Custom Repos**. Esto cambió mi visión por completo:

* **Soporte oficial**: HA ya incluye de forma nativa herramientas que yo había seleccionado para el Homelab, como **Tailscale** y **AdGuard Home**
* **Gestión simplificada**: Los repositorios personalizados permiten instalar aplicaciones basadas en Docker que se integran en los backups nativos, se actualizan con un clic y permiten un rollback sencillo si algo falla
* **Automatización con GitHub Actions**: Es posible automatizar la detección de versiones en el repositorio para que el propio HA nos sugiera la actualización

## La solución definitiva: QNAP + Home Assistant (Versión 2026)

He decidido volver a una versión mejorada y profesional de lo que ya me funcionó en el pasado, pero con hardware renovado y una configuración consciente:

**El Hardware**

* **QNAP TS-264**: Un salto cualitativo desde el TS-251. Cuenta con 8GB de RAM de serie. He instalado **2x SSD NVMe de 500GB (RAID1)** para el sistema operativo QTS y aplicaciones (fluidez máxima) y **2x HDD de 4TB (RAID1)** para datos masivos
* **Raspberry Pi 5 (8GB)**: Con un **SSD NVMe de 500GB** montado en una caja **Argon One V5**, que ofrece una disipación pasiva excelente (con ventilador por si hiciera falta) y admite uno o dos discos NVMe M.2, eliminando para siempre el riesgo de las tarjetas SD
* **Ecosistema Oficial de Home Assistant**: He aprovechado para integrar el hardware oficial (ZBE2 para Zigbee, ZWA2 para Z-Wave y Home Assistant Voice). Esto me ha permitido:
    * Prescindir de hubs de terceros (como el de IKEA Tradfri)
    * Jubilar el viejo dongle Z-Wave que tenía una resistencia soldada
    * Eliminar Google Home para ganar en privacidad real
    * Ganar orden visual: todos estos dispositivos se alimentan por USB desde la propia RPI 5, reduciendo drásticamente el número de transformadores. Además, es mi forma de apoyar directamente el proyecto (sumado a mi suscripción de Nabu Casa)

**El [Home Assistant Applications Repository]({{< ref "home-assistant-apps-repository" >}})**

He desplegado mi propio repositorio para incluir los servicios que necesito:

* **ActualBudget** y **Tandoor Recipes**
* **Mailpit**: Para capturar correos de sistema sin configurar servidores externos.
* **Heimdall**: Como panel de inicio (sustituyendo a Homer por su facilidad de edición vía UI).
* **CouchDB para Obsidian**: Tras probar Memos (que no me convencía desde el navegador del móvil) y Logseq (sin una solución oficial y robusta para sincronizar entre dispositivos), me he decantado por **Obsidian**. Tiene aplicación nativa para móvil y un plugin gratuito de sincronización vía CouchDB (alojado en mi HA) con más de 500.000 usuarios, lo que me da confianza en su mantenimiento. Y la privacidad es total.

## Conclusión: Madurez sobre idealismo

Esta solución "simplemente funciona". QNAP y Home Assistant son sistemas mantenidos que se actualizan sin esfuerzo. Ahora puedo automatizar backups hacia el NAS y tener algo operativo sin sacrificar mis fines de semana.

Es cierto que, idealmente, Home Assistant debería limitarse a la domótica. Pero la realidad es que su ecosistema es la forma más eficiente de gestionar servicios Docker para alguien que valora su tiempo. Esta vez, he aplicado todo lo aprendido, asegurándome de entender cada opción antes de configurarla: **cero puertos expuestos, nada de MyQNAPCloud y uso estricto de Tailscale**. Los detalles de la configuración del NAS los he documentado en la [guía del QNAP TS-264]({{< ref "qnap-nas-deployment-guide" >}}).

> **Aceptar una solución menos "purista" no es rendirse, es optimizar el recurso más valioso que tenemos: el tiempo.**

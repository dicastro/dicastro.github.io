---
slug: guia-tecnica-qnap-ts264-configuracion-blindada
title: "Guía Maestra: Configuración técnica y flujo de datos en mi QNAP TS-264"
summary: "Documentación exhaustiva sobre la capa de almacenamiento, seguridad perimetral invisible y estrategia de backup 3-2-1 para una infraestructura persistente."
date: 2026-04-07
tags:
  - QNAP
  - networking
  - sysadmin
  - backup
  - security
---

Este documento es una guía detallada de la configuración de mi nuevo **QNAP TS-264**. Tras una década con un TS-251, esta transición no es solo un cambio de hardware, sino una evolución hacia un sistema diseñado para la velocidad, la seguridad y la resiliencia. Escribo esto para "mi yo del futuro", asegurando que cada decisión técnica quede registrada y comprendida. Por qué volví a QNAP lo conté en [El coste del tiempo]({{< ref "the-cost-of-time-why-i-moved-back-to-qnap" >}}).

La guía sigue, más o menos, el orden en el que hice las cosas. En cada paso explico los conceptos propios de QNAP o generales de cualquier NAS que necesité entender para decidir, porque meses después es justo eso lo primero que se olvida.

## 1. Escenario de Partida y Estrategia de Sincronización

Vengo de un TS-251 con 2x HDD de 2TB en RAID1 donde, tras casi 10 años de uso, apenas ocupé entre 100 y 200 GB de los 2 TB disponibles. Mi flujo de trabajo actual se apoya en un PC con un **HDD de 1TB dedicado a Qsync**, que tiene sincronizados todos los datos del NAS. También tengo Qsync en un portátil.

Este PC es vital por:

* **Copia física secundaria**: Es una segunda copia en otro dispositivo físico, aunque en la misma ubicación. Cumple el primer paso del 3-2-1
* **Agilidad**: Desde el PC consulto fotos, vídeos y documentos localmente, y los cambios se replican al NAS. Es también desde donde normalmente creo los documentos nuevos
* **Importación de contenido de terceros**: Desde el PC importo fotos pesadas, como las de las sesiones profesionales (cuando contratamos a un fotógrafo y nos entrega las fotos realizadas y retocadas, que suelen ocupar mucho)
* **Sincronización móvil**: La mayoría del contenido multimedia sale del móvil. Llega al NAS vía **QFile Pro** (de forma unidireccional, del móvil al NAS) y de ahí se replica al PC

> [!NOTE]
> **La regla 3-2-1**: tener **3** copias de los datos, en **2** soportes distintos, y **1** de ellas fuera de casa. En mi caso: el NAS, el PC (otro dispositivo, misma ubicación) y OneDrive (fuera de casa, ver sección 6).

## 2. Capa de Almacenamiento: El "Efecto SSD"

El TS-264, al contrario que el TS-251, permite discos NVMe SSD. Como su antecesor, tiene 2 bahías para HDD.

Encontré dos formas de aprovechar los SSD:

1. **Instalar en ellos el SO y las aplicaciones**
2. **Usarlos como caché**, lo que obliga a instalar el SO en los HDD

Mi decisión fue la primera: **instalar el SO (QTS) y las aplicaciones de QNAP en los SSD**. Así las aplicaciones se ejecutan muy rápido, y las bases de datos internas que crean también se alojan en el SSD. El ejemplo claro es QuMagie, que genera una base de datos con miniaturas, rostros identificados y todo lo que necesita para funcionar: al estar en el SSD, va muy rápido.

### Conceptos fundamentales

* **Storage Pool (Conjunto de almacenamiento)**: La base física donde agrupamos discos (RAID). Es la capa sobre la que luego se crean los volúmenes, y donde se configuran la reserva de snapshots, el aviso de capacidad y el sobreaprovisionamiento
* **RAID1 (espejo)**: Los dos discos guardan exactamente lo mismo. Si uno muere, el otro sigue funcionando con todos los datos. El precio es que la capacidad útil es la de un solo disco: 2x 500 GB dan unos 500 GB útiles, no 1 TB
* **Volumen**: El espacio que realmente ven las carpetas compartidas. QTS ofrece tres tipos:
    * **Thick (Grueso)**: Reserva el espacio de antemano dentro del pool. Evita la fragmentación y rinde mejor que el *Thin*, ideal para aplicaciones y bases de datos
    * **Thin (Fino)**: Crece bajo demanda. Solo ocupa en el pool lo que realmente contiene
    * **Static (Estático)**: Se crea directamente sobre los discos, sin pool intermedio. Por eso no admite snapshots
* **Volumen de sistema**: El volumen donde se instala QTS. Al instalar el SO sobre el SSD, ese volumen pasa a ser el volumen de sistema, y ahí acaban las aplicaciones y sus datos internos
* **Sobreaprovisionamiento (Over-provisioning)**: Espacio del SSD que se deja sin usar para que el controlador del disco gestione mejor el desgaste y mantenga el rendimiento cuando el disco se llena. Un SSD muy lleno rinde peor. QTS reserva el porcentaje indicado en cada SSD del grupo RAID, y se puede reducir más adelante. Solo aplica a SSD

### Los tres ajustes opcionales del Storage Pool

Al crear un conjunto de almacenamiento, el asistente de QTS 5 ofrece tres ajustes opcionales. Usé los tres:

| Ajuste                                  | Qué hace                                                                          | Mi valor                 |
|:----------------------------------------|:----------------------------------------------------------------------------------|:-------------------------|
| **Sobreaprovisionamiento SSD**          | Reserva un % de cada SSD para mejorar el rendimiento de escritura y alargar su vida | 10% (solo en el pool SSD) |
| **Umbral de alerta**                    | QTS avisa cuando el espacio usado del pool alcanza ese %                          | 80%                      |
| **Espacio garantizado para snapshots**  | Reserva espacio del pool para que siempre haya hueco para nuevas instantáneas    | 20%                      |

> [!IMPORTANT]
> **La reserva de snapshots cuenta como espacio usado.** Desde el punto de vista del pool, el espacio garantizado para snapshots ya está ocupado, aunque todavía no haya ninguna instantánea. Por eso entra en el cálculo del umbral de alerta: volumen + reserva de snapshots es lo que hay que comparar con el 80%.

### GB frente a GiB: por qué los discos "encogen"

Los fabricantes venden en **base 10** (1 GB = 1.000.000.000 bytes; 1 TB = 10¹² bytes). QTS, como la mayoría de sistemas operativos, mide en **base 2** (1 GiB = 2³⁰ = 1.073.741.824 bytes; 1 TiB = 2⁴⁰ bytes). Los bytes son los mismos, pero el número que aparece es menor:

| Disco comprado | Bytes reales     | Lo que muestra QTS |
|:---------------|:-----------------|:-------------------|
| 500 GB (SSD)   | 500 × 10⁹        | **465 GiB**        |
| 4 TB (HDD)     | 4 × 10¹²         | **3.64 TiB**       |

Todos los cálculos de abajo usan las cifras en GiB/TiB, que son las que muestra QNAP.

### La secuencia de instalación

> [!TIP]
> **Lección aprendida**: Para forzar al sistema a instalarse en los SSD, realicé el Wizard inicial **solo con los SSD instalados**, sin los HDD.

El orden exacto fue:

1. Instalar en el NAS **solo los dos SSD**, sin los HDD
2. Arrancar el NAS y seguir el **wizard de configuración inicial**
3. Crear el storage pool `SSDSystem` con los 2 SSD en **RAID1**, configurando los tres ajustes opcionales (sobreaprovisionamiento, alerta y reserva de snapshots)
4. Crear un **volumen thick** dentro del pool (eligiendo entre thick, thin y static), con un tamaño calculado para que no saltara la alerta del 80% de entrada (detalle abajo)
5. Con el sistema ya en marcha (y QTS en el SSD como volumen de sistema), **instalar todas las aplicaciones**: tanto las que sabía que iba a usar como las que creía que podría usar en el futuro, para garantizar que se instalaban en el SSD. Por ejemplo:
    * **Container Station**: para que los contenedores vayan más rápido. No tengo pensado ejecutar ninguno por ahora, pero así estoy preparado
    * **Plex**: no lo usaré a corto plazo, pero sí a medio o largo plazo, para mi música y para alguna película o serie puntual
6. Con todas las aplicaciones instaladas, **instalar los HDD** y repetir los mismos pasos (pool, ajustes, volumen thick)

### Configuración Detallada

#### SSDSystem (RAID1 - Aplicaciones y SO)

* **Discos**: 2x 500GB (que el sistema ve como 465 GiB)
* **Sobreaprovisionamiento (10%)**: Reservo 45 GiB. Entre esta reserva y lo que consume el propio RAID1, el espacio disponible baja a **410 GiB**
* **Snapshots (20%)**: Reservo **82 GiB** (calculado sobre los 410 GiB)
* **Alerta de capacidad (80%)**: Se dispara a los **328 GiB** (calculado sobre los 410 GiB)
* **Volumen Thick**: Asigné **220 GiB**
    * *Cálculo de seguridad*: 220 (Volumen) + 82 (Snapshots) = 302 GiB. Al estar por debajo de los 328 GiB, la alerta no salta de inicio

#### HDDData (RAID1 - Almacenamiento Masivo)

* **Discos**: 2x 4TB (que el sistema ve como 3.64 TiB). No aplica el sobreaprovisionamiento aquí: es una técnica para SSD
* **Capacidad Disponible**: 3.63 TiB (el RAID1 también consume algo de espacio)
* **Snapshots (20%)**: Reservo **0.73 TiB** (calculado sobre los 3.63 TiB)
* **Alerta de capacidad (80%)**: Se dispara a los **2.9 TiB** (calculado sobre los 3.63 TiB)
* **Volumen Thick**: Asigné **2.1 TiB**
    * *Cálculo de seguridad*: 2.1 + 0.73 = 2.83 TiB (justo por debajo del umbral de alerta de 2.9 TiB)

Resumen de ambos pools:

| Concepto                       | SSDSystem | HDDData  |
|:-------------------------------|:----------|:---------|
| Capacidad comprada             | 500 GB    | 4 TB     |
| Capacidad en base 2            | 465 GiB   | 3.64 TiB |
| Sobreaprovisionamiento         | 10%       | No aplica |
| Disponible en el pool          | 410 GiB   | 3.63 TiB |
| Reserva snapshots (20%)        | 82 GiB    | 0.73 TiB |
| Umbral de alerta (80%)         | 328 GiB   | 2.9 TiB  |
| Volumen thick                  | 220 GiB   | 2.1 TiB  |
| Volumen + snapshots            | 302 GiB   | 2.83 TiB |

## 3. Estructura de Carpetas Compartidas

He diseñado un esquema que separa el rendimiento de la persistencia:

| Carpeta                  | Pool      | Propósito                                                | ¿Backup Cloud? |
|:-------------------------|:----------|:---------------------------------------------------------|:---------------|
| **Documents**            | HDDData   | Documentos en general (facturas, contratos, excels, etc) | Sí             |
| **Downloads**            | SSDSystem | Descargas temporales QGet (ahorra estrés al HDD)         | No             |
| **HomeAssistantBackups** | HDDData   | Full backups de Home Assistant                            | Sí             |
| **ManualBackups**        | HDDData   | Backups manuales y del sistema QTS                       | Sí             |
| **MediaArchive**         | HDDData   | Multimedia RAW o de terceros (No indexado)               | Sí             |
| **MediaGallery**         | HDDData   | Multimedia procesado para consumo (Indexado)             | Sí             |
| **MediaLibrary**         | HDDData   | Almacén a largo plazo de descargas (QGet).               | No             |
| **MediaMobile**          | HDDData   | Fotos/Vídeos de móviles vía **QFile Pro** (Indexado)     | Sí             |
| **Music**                | HDDData   | Mi colección histórica de música.                        | Sí             |

Algunos detalles que la tabla no recoge:

* **Downloads** está en el SSD porque las descargas llegan poco a poco, y así evito muchas escrituras pequeñas en los HDD. Para mí, lo que descargue con QGet es temporal: se consume en un tiempo prudencial y se borra. Por eso no entra en el backup
* **MediaLibrary** es el sitio pensado para guardar a más largo plazo lo descargado con QGet. De momento no la uso, y tampoco entra en el backup
* **ManualBackups** guarda las copias que hago a mano y de forma puntual, además del backup del sistema (sección 6)
* **MediaArchive** y **MediaGallery** guardan el mismo tipo de contenido: multimedia de terceros, o mío pero no hecho con el móvil (por ejemplo, con una cámara réflex). La diferencia es el formato: en `MediaArchive` está en RAW o con poca compresión, para conservarlo, no para verlo; en `MediaGallery` está procesado y comprimido para consumirlo
* **Music** es mi música de hace un porrón de años, de antes de que existieran las plataformas de streaming

### MediaMobile: una carpeta por móvil

Dentro de `MediaMobile` creo una carpeta por cada móvil, y dentro de cada una, dos subcarpetas:

* **Cámara**: se sincroniza la cámara del móvil
* **Selección manual**: se sincroniza otra carpeta del móvil. Las fotos y vídeos que me llegan de terceros por apps de mensajería y que quiero conservar los muevo a esa carpeta, y así acaban en el NAS. La selección es manual y consciente

La sincronización de ambas carpetas la configuro en el móvil con **QFile Pro**, que permite sincronizar carpetas del teléfono con el NAS.

### Multimedia Console e Indexación

He configurado como fuentes de contenido en **Multimedia Console** únicamente las carpetas `MediaMobile` y `MediaGallery`. Esto significa que las miniaturas y el reconocimiento de IA de QuMagie solo trabajarán sobre estas carpetas, ignorando el "archivo muerto" de `MediaArchive`.

## 4. Usuarios y Acceso Seguro

* **Administración**: El usuario `admin` está desactivado. El wizard inicial de QTS propone ahora crear un usuario administrador propio y, al hacerlo, desactiva `admin` automáticamente. Cuando configuré el TS-251 no era así: `admin` seguía activo y tuve que crearme un usuario propio a mano para no usarlo. No sé en qué versión cambió
* **Inicio de sesión sin contraseña**: Mi usuario administrador personal entra **sin contraseña** vía **QNAP Authenticator**
* **Usuarios de Servicio**:
    * `homeassistantbackups`: Lo usa Home Assistant para subir sus copias de seguridad al NAS. Acceso exclusivo a su carpeta `HomeAssistantBackups`
    * `homeassistantmonitor`: Lo usa la integración de QNAP en Home Assistant para monitorizar el NAS. Necesita permisos delegados de "Monitorización del sistema"

## 5. Red y Seguridad: El Perímetro Invisible

* **IP estática**: Reservada en el router (DHCP asociado a la MAC del NAS)
* **Acceso Externo**: Únicamente vía **Tailscale** (VPN), instalado fuera del NAS. Es el único punto de entrada
* **Proxy y DNS**: Uso **AdGuard Home** como DNS local y **Nginx Proxy Manager (NPM)**, que corre en Home Assistant, para los certificados SSL (Let's Encrypt). En AdGuard tengo una entrada *wildcard* para mi dominio: todos los subdominios apuntan al proxy, y el proxy reenvía cada uno a su servicio, el NAS incluido
* **El dilema HTTP**: La conexión interna Proxy -> NAS va por HTTP. Dado que no hay nada expuesto a internet y uso VPN, el riesgo es ínfimo comparado con la complejidad de gestionar certificados Let's Encrypt internos en el NAS sin MyQNAPCloud

Sobre ese último punto: lo más correcto sería cifrar también el tramo proxy -> NAS, pero eso exige un certificado en el NAS. Creo que QTS puede generar certificados de Let's Encrypt, pero no sé qué dominio usaría ni si requeriría MyQNAPCloud. Necesitaría más tiempo de investigación y no le veo un gran beneficio: si alguien entrara en mi red local, el problema sería mucho mayor que el hecho de que el proxy y el NAS hablen por HTTP.

El nombre DNS del NAS lo uso en las apps móviles y cuando entro al NAS desde el navegador del PC.

> [!WARNING]
> **Problema identificado con Qsync**: Al usar el nombre DNS del Proxy, sufría desconexiones. **Solución**: He configurado Qsync en el PC por **IP directa** del NAS (que es estática por MAC). En el móvil, el DNS funciona perfectamente.

> [!NOTE]
> **Solución no entendida del todo**: no sé a ciencia cierta por qué fallaba. Sospecho de los tamaños de los ficheros y de alguna configuración que falta en el proxy host de NPM. Para no complicarme la vida, y como la IP está reservada en el router, tiré por la IP.

En la app móvil que también sube ficheros (QFile Pro) uso el nombre DNS, pasando por el proxy, y no he tenido problemas. Si algún día fallara la subida de algún fichero, aplicaría la misma solución: no pasar por el proxy.

Una alternativa más elegante para seguir usando un nombre DNS sin pasar por el proxy sería crear en AdGuard Home una **entrada específica para el NAS que apunte directamente a su IP**, por encima de la wildcard. La pega: con mi configuración actual esa conexión ya no iría cifrada. Para cifrarla necesitaría un certificado en el propio NAS, con la investigación y configuración que eso implica.

### El caso MyQNAPCloud

Las notificaciones de QNAP requieren MyQNAPCloud. He decidido **no utilizarlo** para notificaciones ni acceso: ninguna app móvil de QNAP lo tiene configurado. La única excepción es la app **Authenticator**, ya que es un requisito técnico de QNAP para el login sin contraseña.

Renunciar a MyQNAPCloud significa renunciar a las notificaciones de QNAP. Para tener un mínimo de monitorización, uso la integración de Home Assistant con el usuario `homeassistantmonitor` y una automatización que me envía una notificación al móvil si el sistema no está bien. Es más limitado que todas las opciones de notificación de QNAP, pero prefiero no usar MyQNAPCloud, y en el TS-251 tampoco usaba las notificaciones.

## 6. Instantáneas (Snapshots) y Backups

### Snapshots: El seguro de vida

Una instantánea congela el estado de un volumen en un momento concreto. En QNAP funcionan a nivel de bloque y con *copy-on-write*:

* **Al crearla**: es casi instantánea y al principio no ocupa prácticamente nada. No copia los datos: solo "marca" qué bloques forman el volumen en ese momento
* **Después**: cuando un bloque cambia o se borra, el bloque original se conserva para la instantánea. La instantánea crece solo con los bloques que han cambiado desde que se tomó. Por eso son incrementales
* **Si nada cambia**: una instantánea nueva no consume casi nada
* **Al llegar al máximo configurado**: se elimina la más antigua
* **Dónde viven**: en el mismo pool. Para eso existe la reserva del 20%: garantiza que siempre haya sitio para instantáneas nuevas

Mi programación:

| Pool      | Frecuencia    | Retención     |
|:----------|:--------------|:--------------|
| SSDSystem | Diaria, 04:00 | 7 versiones   |
| HDDData   | Diaria, 04:15 | 30 versiones  |

Son útiles contra borrados accidentales o ataques de malware (incluido ransomware): basta con volver a una instantánea anterior.

> [!WARNING]
> **Una instantánea no es un backup.** Vive en los mismos discos que los datos. Si se pierde el pool o el NAS, se pierden con él. Para eso están las copias de la siguiente sección.

### Backup del Sistema e HBS3

1. **Backup QTS**: Diario (00:30) cifrado en `ManualBackups`
2. **Backup Cloud**: Diario (05:00) cifrado en OneDrive vía HBS3

#### Backup del sistema (configuración del NAS)

Es una copia de toda la configuración del NAS. Cuando configuré el TS-251 no se podía automatizar: había que hacerla a mano y se generaba un fichero. Ahora se puede programar. La tengo diaria a las **00:30**, guardada en `ManualBackups/qnap/ts264` y **cifrada con una clave**.

#### Backup de datos en la nube con HBS3

La copia fuera de casa del 3-2-1 va a **OneDrive**. **Hybrid Backup Sync 3 (HBS3)** facilita mucho crear copias de seguridad y mandarlas a un proveedor cloud. Esta copia también está **cifrada con una clave**, distinta de la del backup del sistema.

| Parámetro                   | Valor                                                                                                 |
|:----------------------------|:------------------------------------------------------------------------------------------------------|
| Programación                | Diaria, 05:00                                                                                         |
| Carpetas                    | `Documents`, `HomeAssistantBackups`, `ManualBackups`, `MediaArchive`, `MediaGallery`, `MediaMobile`, `Music`, `homes` |
| Retención                   | 30 versiones                                                                                          |
| Comprobación rápida         | Domingos, 07:00                                                                                       |
| Comprobación de contenido   | Día 1 de cada mes, 08:00                                                                              |
| Deduplicación               | QuDedup activado                                                                                      |
| Cifrado                     | Sí, con clave propia                                                                                  |

`homes` es la carpeta compartida donde QTS guarda las carpetas personales de cada usuario. `Downloads` y `MediaLibrary` quedan fuera a propósito (sección 3).

La comprobación rápida es una verificación ligera de la copia; la de contenido revisa los datos a fondo, y por eso la hago con menos frecuencia.

#### QuDedup: qué es y cómo optimiza

**QuDedup** es la tecnología de deduplicación propia de QNAP dentro de HBS 3:

* **En origen y por bloques**: el NAS trocea los datos en bloques y detecta los repetidos antes de enviarlos. Un bloque que ya está en el destino no se vuelve a transferir. Esto reduce ancho de banda, tiempo y tamaño de la copia
* **Cifrado en origen**: los datos salen del NAS ya cifrados
* **Formato propio**: en el destino se guardan en formato `.qdff`, propietario de QNAP
* **Restaurable sin NAS**: con la herramienta gratuita **QuDedup Extract Tool** (Windows, macOS y Ubuntu) se puede restaurar aunque no tenga ningún NAS. Muy relevante para el plan de desastre (sección 7)
* **Renombrar es gratis**: si renombro un fichero, solo se envían metadatos
* **Requisito de hardware**: solo funciona en NAS con CPU x86 (Intel o AMD). El TS-264 lleva un procesador Intel, así que cumple
* **Un matiz**: para ficheros de vídeo, QNAP recomienda snapshots en lugar de deduplicación

#### Cómo es cada copia en la nube

* **La primera copia es completa**: se suben todos los bloques únicos
* **Las siguientes son incrementales**: solo se envían los bloques únicos nuevos, que se añaden al mismo almacén deduplicado. Lo que se genera cada día es proporcional a lo que ha cambiado, no al total
* **Los borrados** se marcan, no se reenvía nada
* **Versiones**: se conservan según la política de retención. Hay una simple (N versiones o N días) y una inteligente (horaria, diaria, semanal, mensual). Yo uso la simple con 30 versiones; con una copia diaria, eso es aproximadamente un mes de historia
* **Al restaurar**: no hace falta ir aplicando a mano una cadena de incrementales. La herramienta reconstruye cualquier versión directamente desde el almacén deduplicado

## 7. Carga Inicial y Plan de Desastre

Como el PC ya tenía todos los datos, en lugar de copiar de un NAS a otro cargué los datos usando **Qsync desde el PC**:

1. Pausé en el PC la sincronización con el NAS viejo (TS-251)
2. Configuré la sincronización con el NAS nuevo (TS-264) y la pausé también
3. Moví localmente el contenido de las carpetas sincronizadas del NAS viejo a las nuevas carpetas sincronizadas del TS-264
4. Fui reanudando la sincronización con el NAS nuevo carpeta a carpeta

Como expliqué en la sección 5, Qsync en el PC no pasa por el proxy: conecta directamente con el NAS por IP y sin cifrar.

### El Kit de Emergencia (Indispensable)

Me di cuenta de un fallo crítico. Todo lo importante está cifrado, y casi todas las claves viven en el mismo sitio: el gestor de contraseñas (VaultWarden, que corre en Home Assistant).

| Elemento cifrado                                     | Dónde se guarda                                            | Dónde está la clave   |
|:-----------------------------------------------------|:-----------------------------------------------------------|:----------------------|
| Backups de Home Assistant (incluyen VaultWarden y sus datos) | NAS                                                 | Gestor de contraseñas |
| Backup del sistema del TS-264                        | NAS                                                        | Gestor de contraseñas |
| Backup de datos del NAS (HBS3, incluye los dos anteriores) | OneDrive                                             | Gestor de contraseñas |
| Export JSON del gestor de contraseñas (hecho a mano una vez) | Una carpeta del NAS (incluida en HBS3) y, vía Qsync, mi PC y mi portátil | La memorizo |

El problema es el escenario de **catástrofe total, en el que solo me queda OneDrive**: el backup está cifrado, y la clave está en un gestor de contraseñas que ya no existe. Tanto el export JSON como los backups de Home Assistant (con VaultWarden dentro) están precisamente dentro de ese backup cifrado.

Para evitar el bloqueo total, he creado un **ZIP cifrado con clave AES-256 (que sí memorizo)** que contiene un TXT con las claves de cifrado:

* Clave de cifrado de HBS3 (backup de datos en OneDrive)
* Clave de cifrado del backup del sistema QTS
* Clave de cifrado de los backups de Home Assistant

El ZIP está en mi PC y en la **raíz de OneDrive, fuera de los backups del NAS**, para que no dependa de nada que haya que descifrar antes. Las dos únicas claves que no están escritas en ningún sitio, la del propio ZIP y la del export de VaultWarden, las memorizo.

Con el ZIP, aunque solo me quede OneDrive, puedo descargarlo, abrirlo y, con la clave de HBS3, restaurar los datos (con QuDedup Extract Tool si no tengo NAS). Eso me devuelve, entre otras cosas, los backups de Home Assistant (y con ellos VaultWarden), el backup del sistema y el export JSON del gestor de contraseñas, y tengo las claves para descifrarlos todos.

Este ZIP es mi "llave maestra" en caso de catástrofe total: me permite descifrar lo necesario y empezar a recuperar cosas.

## 8. Aplicaciones Móviles

| App               | Para qué la uso                                                                                                                    | ¿MyQNAPCloud? |
|:------------------|:-----------------------------------------------------------------------------------------------------------------------------------|:--------------|
| **QManager**      | Consultar el estado general y alguna tarea de administración, como actualizar el firmware                                          | No            |
| **QFile Pro**     | Consultar documentos, subir puntualmente alguno desde el teléfono y sincronizar la cámara y la carpeta de selección manual (sección 3) | No            |
| **QuMagie**       | Ver las fotos y vídeos del NAS                                                                                                     | No            |
| **Authenticator** | Inicio de sesión sin contraseña                                                                                                    | Sí            |

* **Authenticator** es la única app con MyQNAPCloud configurado: sin él no puede funcionar
* Las demás necesitan conexión directa con el NAS: o estoy en la red local, o estoy conectado a la VPN
* **Todas** las aplicaciones están protegidas con PIN

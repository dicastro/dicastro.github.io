---
slug: from-soldered-resistor-to-homelab-necessary-shift
title: "From a Soldered Resistor to a Homelab: The End of an Era and a Change of Course"
summary: "The story of a decade of learning about privacy and self-hosting: from the patched hardware of a QNAP to the ambition of a virtualized Homelab with Proxmox."
date: 2025-08-01
tags:
  - homelab
  - QNAP
  - Privacy
  - self-hosting
  - Proxmox
---

## The beginning: The quest for digital sovereignty

About a decade ago, my relationship with technology took a fundamental turn. I started to become aware of how fragile privacy is in the age of big clouds, and I decided I wanted to be the **sole owner of my data**. The idea was simple but ambitious: stop depending on third parties for my daily digital needs.

After researching the options on the market, I went with the **QNAP** ecosystem. At the time, it seemed the most mature choice: it offered cross-platform apps, for both desktop and mobile, and it showed constant evolution. My goal was ambitious:

* **Replace Dropbox and Google Drive**: Using QNAP's sync tools
* **Replace Google Photos**: With an app able to recognize faces, build timelines, geotag images and recognize objects
* **Replace Google Keep**: Centralizing my notes on a server under my control

QNAP also offered two things that sealed the deal: a very easy way to make **encrypted cloud backups** and **MyQNAPCloud**, a service for connecting to the NAS from outside through QNAP's servers.

To make this vision real, I bought a QNAP **TS-251** with 2x 2TB HDDs in RAID1 and 2GB of RAM (what it came with). It was my first big bet on self-hosting. Over the years the NAS got slower and slower, and I upgraded the RAM to the maximum it supported (4GB) to try to improve performance.

> [!TIP]
> **Lesson learned about redundancy**: Over the years, I had hard drive failures twice. My policy since then has been firm: if a drive fails and both were bought at the same time, the second one is very likely to fail soon. As a precaution, I always replace both drives at once.

## Enter Home Assistant: Beyond storage

Soon after, my curiosity led me to **Home Assistant**. I was fascinated by its philosophy: a home automation solution that didn't tie you to a specific manufacturer and scrupulously respected privacy.

I started with a Raspberry Pi (which over time evolved from a version 3 to a **4B with 8GB** and a 32GB SD card). My home automation network became a melting pot of technologies: IKEA Tradfri bulbs for the living room and a dual Z-Wave relay for the kitchen. I even gave up a bit of my privacy by connecting a Google Home to give voice commands, accepting that *trade-off* for the sake of convenience.

As part of this evolution to the Raspberry Pi 4B, I ran into a technical obstacle: the Z-Wave USB dongle I was using stopped working. Apparently there was a compatibility problem between the dongle's firmware and the new RPI's USB ports, which failed to detect it. After digging through forums, I found a user who had documented a fix: soldering a small resistor onto the dongle itself. I made the modification and, sure enough, the device came back to life. Although it never gave me trouble again, this incident planted in me a first seed of uncertainty about the reliability of my "patched" hardware.

However, I soon discovered that Home Assistant was much more than lights and relays. It became my Swiss Army knife of services:

* **VaultWarden**: As a password manager (replacing all my repeated passwords with unique, complex ones)
* **WireGuard**: To have a secure VPN into my local network
* **NGINX Proxy Manager**: To manage a domain with SSL
* **NUT**: To handle controlled shutdown through a UPS
* **Dynamic DNS**: Since I had no static IP, Home Assistant updated my domain's DNS so it always pointed to my home IP

> [!WARNING]
> **Problem identified**: For years, Home Assistant and QNAP allowed one-click updates. However, in Home Assistant's early stages, breaking changes were frequent. I spent countless hours researching how to fix configurations that the system simply stopped supporting after an update.

## The accumulation of weaknesses: A system at its limit

As time went by, my mental list of "things that aren't right" kept growing. The system that once seemed robust was starting to show worrying cracks:

1. **Insufficient hardware**: The TS-251 was exasperatingly slow, especially with the notes and photos apps. Even with the RAM upgraded to 4GB, performance was poor and there was no physical room left for improvement
1. **Storage risk**: Although I never lost data, I lived with the constant fear of the Raspberry Pi's SD card failing, a problem documented by thousands of users
1. **Poorly understood dependencies**: I wasn't comfortable with Home Assistant hosting services as critical as my password manager or my reverse proxy. To me, HA should be home automation, and the rest of the services needed their own independence
1. **Security holes out of ignorance**: Back then, the sheer volume of information and options overwhelmed me. I made textbook mistakes:
   * I exposed QNAP and Home Assistant ports directly on the router
   * I enabled UPnP to make opening ports easier
   * I didn't understand tools like MyQNAPCloud, configuring things "blindly" without knowing whether they were necessary
   * **Consequence**: Every day I received failed login attempts on the QNAP, which forced me to set up lockouts after failed attempts
   * **Irony**: I had a WireGuard VPN set up that I never used. Since the ports were open, I accessed everything directly from outside
1. **Homemade backups**: I made Home Assistant backups by hand, periodically, and uploaded them manually to the NAS. At the time Home Assistant offered nothing better
1. **Services without a home**: I had started using other services, like ActualBudget, which I kept on a PC and started up every time I wanted to use it. Since they were Docker containers, they could run both on the QNAP (with Container Station) and on Home Assistant, but maintenance, data persistence and backups were another story. For that same reason, I put off others I wanted to try, like Tandoor Recipes (cooking recipes) or PiHole (ad blocking)

> [!NOTE]
> **A solution I didn't understand at the time**: I had a domain constantly pointing to my home IP (updated via dynamic DNS), which made me increasingly uneasy but I didn't know how to avoid it if I wanted outside access.

## What I learned along the way

While the list of flaws grew, so did the list of possible solutions:

* Newer QNAP models allowed adding **SSDs as cache**, which improved performance considerably
* It was now possible to connect an **SSD to the Raspberry Pi** easily and forget about the SD card
* I discovered **Tailscale**, a VPN that doesn't need any open port on the router
* And I made three firm decisions: I wanted **no exposed ports** on the router, I didn't want **my domain pointing to my home IP**, and the solution still had to let me **access from outside**

## The trigger: The resistor surgery

The point of no return came the day the QNAP TS-251 stopped booting. After checking that the drives were healthy, I found the diagnosis on a forum: a **clock failure in the Intel Celeron processor**.

A user had masterfully documented how to solder a 100-ohm resistor onto the motherboard to "trick" the system and resurrect it. With nothing to lose, I did the surgery. **It worked**. But the uncertainty was total. That was a patch, a countdown. I needed a new solution before the patch finally failed. Still, the patch gave me something valuable: time to switch solutions calmly and apply all the improvements I had been identifying. Not everything would be solved, but things would get a lot better.

## The change of course: The Homelab project

This incident was the catalyst for rethinking everything. I didn't want to simply buy another NAS and repeat the same mistakes. I decided to make the leap to a **MiniPC with Proxmox**.

This change of paradigm offered me:

* **Real power**: A modern processor, much more RAM and scalability
* **Virtualization and Docker**: Standardizing software installation and separating Home Assistant from critical services like **VaultWarden**
* **Invisible security**: Replacing port opening with **Tailscale**. Although it depends on a third party (whose open-source part lets me audit it), it lets me eliminate all exposure on the router
* **A Docker-ready proxy**: Replacing NGINX Proxy Manager with **Traefik**, which integrates easily with Let's Encrypt
* **Independence from QNAP**: Replacing its native apps with **OwnCloud** (files) and **Immich** (photos/videos). Except for Tailscale, I would no longer depend on any third party, not even QNAP
* **Infrastructure as Code**: Using **Ansible** to automate the whole installation, making sure that in case of disaster the system could be replicated without manual work
* **New horizons**: Finally being able to run services that used to give me trouble, like ActualBudget, Tandoor Recipes or PiHole

That is how the [Personal Homelab]({{< ref "personal-homelab" >}}) project came about. It's not just about new hardware; it's a manifesto of how I understand privacy, maintenance and full control over my services today. The journey from the "patch" to professional infrastructure has only just begun.

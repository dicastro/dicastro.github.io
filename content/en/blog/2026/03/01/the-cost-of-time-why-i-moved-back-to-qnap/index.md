---
slug: cost-of-time-why-i-moved-back-to-qnap
title: "The Cost of Time: Why I Decided to Shut Down My Homelab and Go Back to QNAP"
summary: "A technical and personal reflection on moving from a complex virtualized infrastructure to a balanced system built on efficiency and simplicity."
date: 2026-03-01
tags:
  - QNAP
  - productivity
  - Home Assistant
  - self-hosting
  - homelab
---

## The "failure" that was a technical success

About a year ago I started the [Personal Homelab]({{< ref "personal-homelab" >}}) project. Today, as I announce its discontinuation, I want to start by putting the word "failure" in quotation marks. From a technical point of view, the project has been a resounding success. I managed to reach a fully functional **MVP (Minimum Viable Product)**, with all services up and running, that solved the weaknesses I had identified in my [previous stage]({{< ref "from-soldered-resistor-to-homelab-the-necessary-pivot" >}}): secure outside access with no exposed ports, full virtualization and a replicable infrastructure.

However, reaching this milestone forced me to overcome constant technical bumps and to master a range of technologies that have meant an incalculable amount of learning:

* **Professional automation**: Mastery of Ansible, including the use of roles to reuse logic and the development of complex scripts
* **Infrastructure as Code**: Deploying virtual machines on Proxmox through its API and using Ubuntu with cloud-init (SSH keys, network and preinstalled software) so they were operational from the very first second
* **Networking and Security**: Configuring Traefik with Let's Encrypt, Tailscale for invisible remote access and AdGuard Home (discovered as an alternative to PiHole) as local DNS to eliminate the dependency on IPs and hosts files, also when connecting from outside
* **A domain that points nowhere**: A domain of my own that lets me generate Let's Encrypt certificates without having it point to any IP
* **Standardization**: Using Portainer, managed via API from Ansible, to centralize the installation of services across the different virtual machines
* **Power**: Configuring NUT for controlled shutdown with the UPS

> [!TIP]
> **Lesson learned**: The system was elegant, auditable and robust. It didn't depend on third parties (except Tailscale) and I had absolute control over every bit of my network. Technically, it was the "ideal" solution.

## The harsh reality: Maintenance as a second job

Despite the success of the MVP, the passing of time made me reconsider the solution. The effort to get here had been immense, and what lay ahead was not small either.

I identified three critical problems that clouded the future of the Homelab:

* **High-complexity pending items**: The solution was designed with two MiniPCs, but I only got to set up the first one. To have a serious backup system, I still had to buy the second, configure Proxmox Backup Server and schedule periodic VM backups
* **The update trap**: I found that automating the detection of new versions of each service and ensuring a "one-click" process with guaranteed rollback was a titanic task. In the time it took me to build the MVP, several services had already become outdated
* **Loss of features**: By installing Home Assistant via Docker to follow the Homelab philosophy, I lost the native backup management and automatic updates of the OS ecosystem

## The human factor: Time as a scarce resource

As the father of a 4-year-old, my time is an extremely limited resource. I have come to a conclusion of technological maturity: **this system is not the end, it is a means**.

My goal is not to spend my free hours being a Systems Administrator of my own home. My goal is to have a string of operational services that guarantee my **privacy**. Tinkering and learning is rewarding, but at this stage of my life I want a solution that simply works and lets me spend my scarce time on what truly fulfills me.

> [!WARNING]
> **Problem identified**: The maintenance cost of a 100% manual, independent solution was too high. I was spending more time "fixing the server" than "using the services".

## The change of perspective: The potential of Home Assistant

I had been using Home Assistant for years almost out of inertia, until I dug deeper into **Custom Repos**. This changed my view completely:

* **Official support**: HA already includes natively tools I had selected for the Homelab, such as **Tailscale** and **AdGuard Home**
* **Simplified management**: Custom repositories let you install Docker-based apps that integrate with the native backups, update with one click and allow an easy rollback if something fails
* **Automation with GitHub Actions**: It is possible to automate version detection in the repository so that HA itself suggests the update

## The definitive solution: QNAP + Home Assistant (2026 Edition)

I have decided to go back to an improved, professional version of what already worked for me in the past, but with renewed hardware and a conscious configuration:

**The Hardware**

* **QNAP TS-264**: A qualitative leap from the TS-251. It has 8GB of RAM out of the box. I installed **2x 500GB NVMe SSDs (RAID1)** for the QTS operating system and apps (maximum fluidity) and **2x 4TB HDDs (RAID1)** for bulk data
* **Raspberry Pi 5 (8GB)**: With a **500GB NVMe SSD** mounted in an **Argon One V5** case, which offers excellent passive cooling (with a fan in case it's needed) and supports one or two M.2 NVMe drives, eliminating the risk of SD cards for good
* **Official Home Assistant Ecosystem**: I took the opportunity to integrate the official hardware (ZBE2 for Zigbee, ZWA2 for Z-Wave and Home Assistant Voice). This has allowed me to:
    * Do without third-party hubs (like the IKEA Tradfri one)
    * Retire the old Z-Wave dongle that had a resistor soldered on
    * Remove Google Home to gain real privacy
    * Gain visual tidiness: all these devices are powered over USB from the RPI 5 itself, drastically reducing the number of power adapters. It is also my way of directly supporting the project (on top of my Nabu Casa subscription)

**The [Home Assistant Apps Repository]({{< ref "home-assistant-apps-repository" >}})**

I have deployed my own repository to include the services I need:

* **ActualBudget** and **Tandoor Recipes**
* **Mailpit**: To capture system emails without configuring external servers.
* **Heimdall**: As a start dashboard (replacing Homer because it is easier to edit via the UI).
* **CouchDB for Obsidian**: After trying Memos (which didn't convince me from the phone's browser) and Logseq (with no official, robust solution for syncing between devices), I settled on **Obsidian**. It has a native mobile app and a free sync plugin via CouchDB (hosted on my HA) with more than 500,000 users, which gives me confidence in its maintenance. And privacy is total.

## Conclusion: Maturity over idealism

This solution "just works". QNAP and Home Assistant are maintained systems that update effortlessly. Now I can automate backups to the NAS and have something operational without sacrificing my weekends.

It is true that, ideally, Home Assistant should be limited to home automation. But the reality is that its ecosystem is the most efficient way to manage Docker services for someone who values their time. This time, I have applied everything I learned, making sure I understood every option before configuring it: **zero exposed ports, no MyQNAPCloud and strict use of Tailscale**. I have documented the details of the NAS configuration in the [QNAP TS-264 guide]({{< ref "qnap-nas-deployment-guide" >}}).

> **Accepting a less "purist" solution is not giving up, it is optimizing the most valuable resource we have: time.**

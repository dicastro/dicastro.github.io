---
slug: engineering-behind-home-assistant-custom-repository
title: "The Engineering Behind My Custom Repository for Home Assistant: Decoupling and Automation"
summary: "Technical reflections and design decisions for building an updatable, agnostic and efficient app repository on Home Assistant OS."
date: 2026-03-15
tags:
  - Home Automation
  - Home Assistant
  - Docker
  - GitHub Actions
---

After nearly a year building and managing a complex infrastructure (several virtual machines on Proxmox, each with its own Docker daemon, Portainer connected to all of them to centralize container installation and decide which VM each one ran on, and extensive automation with Ansible), you reach a point of technical maturity where you start to value efficiency over complexity. My transition back to a [Raspberry Pi 5 with Home Assistant OS and a QNAP NAS]({{< ref "the-cost-of-time-why-i-moved-back-to-qnap" >}}) was not a surrender, but an optimization. However, I soon ran into a limitation: the apps available in the official and community repositories don't always cover my specific needs.

The solution was to develop my own [Custom Repository]({{< ref "home-assistant-apps-repository" >}}). Centralizing my services there lets me take advantage of the simplicity of the RPi5, the robustness of Home Assistant's built-in backups and the ease of updating versions with a single click, including the valuable automatic backup before the upgrade.

## The app stack

My goal was to run a set of services that are critical to my day to day, while keeping the system's integrity:

* **Actual Budget**: Personal finance management
* **Tandoor Recipes**: My recipe and meal planning manager
* **Mailpit**: To read the emails that some applications send (like Vaultwarden or Tandoor Recipes) without having to set up a mail server
* **Heimdall**: An elegant dashboard to centralize access to my services
* **CouchDB**: Implemented not for the service itself, but as a necessary piece for syncing Obsidian notes between my devices

> [!NOTE]
> **Change of concept**: It is worth noting that Home Assistant has evolved its naming; what we used to know as "Add-ons" are now officially called **"Apps"**.

## The challenge of dynamic configuration

Most of these applications are configured through environment variables. My initial approach was to use Home Assistant's native `environment` block.

> [!CAUTION]
> **Problem identified**: I lost a lot of valuable time trying to make the values in the `environment` block dynamic. After many attempts, I found that the documentation isn't clear about this: Home Assistant **does not allow** these variables to reference values entered by the user in the interface (UI).

To overcome this limitation without sacrificing the user experience, I chose to create a **"wrapper" Docker image**. This image acts as a shell that runs a custom `entrypoint` script. This script has access to the user's JSON configuration file at runtime, allowing it to export environment variables dynamically before launching the original service.

> [!TIP]
> **Recommendation**: When there are several candidate applications to cover a need, evaluate how configurable they are through environment variables. The more configurable it is that way, the easier it will be to integrate.

## Design philosophy: Total decoupling

Creating a *wrapper* introduces a layer of complexity: the risk of coupling too tightly to the base image. To keep maintenance from becoming unmanageable, I established strict design principles:

### 1. Operating system independence
For the repository to be agnostic and stand the test of time, my `entrypoint` script must know as little as possible about the base image: not its operating system, not which utilities it ships with, not how the application is started. Even so, it has to be able to read the JSON with the user's configuration that Home Assistant leaves in the container, create the environment variables and start the service exactly as the original image would.
* **Universal language**: I prefer `sh` over `bash` or `zsh`, since it is present in practically any image (especially those based on Alpine).
* **Standard tools**: I only use universal tools such as `sed`, `grep` and `awk`.

> [!IMPORTANT]
> **Lesson learned**: It is tempting to use `jq` to parse Home Assistant's configuration JSON. However, `jq` almost never comes preinstalled. Installing it means knowing the base image's package manager (`apk`, `apt`, `yum`), which couples you directly to the OS. I preferred to complicate the script with `sed` and `awk` rather than lose this independence.

### 2. Justified exceptions
I have only deviated from this rule when the cost of not doing so was higher. For example, I installed `curl` in cases where it was necessary to run a third party's initialization script that contained complex business logic. It is preferable to couple to the presence of `curl` than to try to replicate initialization logic that the original developer could change, breaking my integration.

### 3. Persistence and permissions
I paid special attention to where data lives. Occasionally, I had to manipulate environment variables creatively to force databases to be saved in paths mapped by Home Assistant, to ensure they are included in the automatic backups. Likewise, I explicitly define `PUID` and `PGID` to avoid permission conflicts if the base image's default user changes in the future.

### 4. Explicit values
Even if an application has default values, I prefer to set them explicitly in the script. If the developer decides to change a default port or path in a future version, my static configuration will keep the application from breaking after the update.

## Update workflow: Frictionless CI/CD

To make sure the repository stays up to date without constant manual intervention, I designed a workflow based on **GitHub Actions**:

1.  **`upgrade.yaml` file**: A component of my own where I define the current version and the source (GitHub Releases or Docker Hub Tags).
2.  **Weekly automation**: Every Monday, a GitHub Actions workflow goes through the `upgrade.yaml` files and checks whether there are new versions.
3.  **Inspection with Skopeo**: When it detects a new version, the workflow uses `skopeo` to inspect the original image's metadata. It gets the `ENTRYPOINT` and `CMD` values and saves them in Home Assistant's `build.yaml`.

> [!TIP]
> **Decoupling solution**: Thanks to this inspection, my wrapper script can start the original service without me having to look at the code to know how it is started. This makes the repository truly independent of the applications it contains.

### Robustness in version filtering
The workflow doesn't just grab the latest tag:
* It uses **Regex** (defined in `upgrade.yaml`) to filter and make sure we only download final versions, ignoring development or unstable ones.
* **Smart pagination**: If a service publishes many tags on Docker Hub, the workflow paginates the results, retrieving them in reverse order of creation (from newest to oldest) until it finds a tag that matches the regex. There is a maximum number of pages so the search doesn't go on forever, but since it runs every week, it is very hard to exhaust them without finding a final version.

Finally, the workflow automatically updates the documentation so it stays consistent with the new version. The result is a system where Home Assistant detects the new version, notifies me and, with a single click, updates the application, first making an automatic backup in case I need to roll back.

---

This approach applies software engineering principles to achieve a solution that, although complex to build, is extremely simple and efficient in its day-to-day operation.

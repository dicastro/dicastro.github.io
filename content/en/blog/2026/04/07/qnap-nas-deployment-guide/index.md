---
slug: qnap-ts264-technical-guide-hardened-setup
title: "Master Guide: Technical Configuration and Data Flow on My QNAP TS-264"
summary: "Exhaustive documentation of the storage layer, invisible perimeter security and 3-2-1 backup strategy for a persistent infrastructure."
date: 2026-04-07
tags:
  - QNAP
  - networking
  - sysadmin
  - backup
  - security
---

This document is a detailed guide to the configuration of my new **QNAP TS-264**. After a decade with a TS-251, this transition is not just a hardware change, but an evolution towards a system designed for speed, security and resilience. I'm writing this for "my future self", making sure every technical decision is recorded and understood. Why I went back to QNAP is something I told in [The Cost of Time]({{< ref "the-cost-of-time-why-i-moved-back-to-qnap" >}}).

The guide follows, more or less, the order in which I did things. At each step I explain the QNAP-specific concepts, or concepts general to any NAS, that I needed to understand in order to decide, because months later that is exactly what you forget first.

## 1. Starting Point and Sync Strategy

I come from a TS-251 with 2x 2TB HDDs in RAID1 where, after almost 10 years of use, I barely used between 100 and 200 GB of the 2 TB available. My current workflow relies on a PC with a **1TB HDD dedicated to Qsync**, which has all the NAS data synced. I also have Qsync on a laptop.

This PC is vital because of:

* **Secondary physical copy**: It is a second copy on another physical device, although in the same location. It fulfills the first step of 3-2-1
* **Agility**: From the PC I browse photos, videos and documents locally, and the changes are replicated to the NAS. It is also where I normally create new documents
* **Importing third-party content**: From the PC I import heavy photos, such as those from professional sessions (when we hire a photographer and they hand over the finished, retouched photos, which usually take up a lot of space)
* **Mobile sync**: Most of the media comes from the phone. It reaches the NAS via **QFile Pro** (one-way, from the phone to the NAS) and from there it is replicated to the PC

> [!NOTE]
> **The 3-2-1 rule**: have **3** copies of the data, on **2** different media, and **1** of them off-site. In my case: the NAS, the PC (another device, same location) and OneDrive (off-site, see section 6).

## 2. Storage Layer: The "SSD Effect"

The TS-264, unlike the TS-251, supports NVMe SSDs. Like its predecessor, it has 2 bays for HDDs.

I found two ways to make use of the SSDs:

1. **Install the OS and applications on them**
2. **Use them as cache**, which forces you to install the OS on the HDDs

My decision was the first: **install the OS (QTS) and the QNAP applications on the SSDs**. That way the applications run very fast, and the internal databases they create are also hosted on the SSD. The clear example is QuMagie, which generates a database with thumbnails, identified faces and everything it needs to work: being on the SSD, it is very fast.

### Fundamental concepts

* **Storage Pool**: The physical base where we group disks (RAID). It is the layer on which volumes are later created, and where snapshot reservation, capacity alert and over-provisioning are configured
* **RAID1 (mirror)**: Both disks store exactly the same thing. If one dies, the other keeps working with all the data. The price is that the usable capacity is that of a single disk: 2x 500 GB give about 500 GB usable, not 1 TB
* **Volume**: The space that shared folders actually see. QTS offers three types:
    * **Thick**: Reserves the space in advance within the pool. It avoids fragmentation and performs better than *Thin*, ideal for applications and databases
    * **Thin**: Grows on demand. It only takes up in the pool what it actually contains
    * **Static**: Created directly on the disks, with no intermediate pool. That is why it doesn't support snapshots
* **System volume**: The volume where QTS is installed. When installing the OS on the SSD, that volume becomes the system volume, and that is where the applications and their internal data end up
* **Over-provisioning**: SSD space that is left unused so the disk controller can better manage wear and maintain performance when the disk fills up. A very full SSD performs worse. QTS reserves the indicated percentage on each SSD of the RAID group, and it can be reduced later. It only applies to SSDs

### The three optional Storage Pool settings

When creating a storage pool, the QTS 5 wizard offers three optional settings. I used all three:

| Setting                                 | What it does                                                                       | My value                  |
|:----------------------------------------|:-----------------------------------------------------------------------------------|:--------------------------|
| **SSD over-provisioning**               | Reserves a % of each SSD to improve write performance and extend its life          | 10% (SSD pool only)       |
| **Alert threshold**                     | QTS warns when the used space of the pool reaches that %                           | 80%                       |
| **Guaranteed snapshot space**           | Reserves pool space so there is always room for new snapshots                      | 20%                       |

> [!IMPORTANT]
> **The snapshot reservation counts as used space.** From the pool's point of view, the space guaranteed for snapshots is already occupied, even if there isn't a single snapshot yet. That is why it goes into the alert threshold calculation: volume + snapshot reservation is what has to be compared with the 80%.

### GB vs GiB: why disks "shrink"

Manufacturers sell in **base 10** (1 GB = 1,000,000,000 bytes; 1 TB = 10¹² bytes). QTS, like most operating systems, measures in **base 2** (1 GiB = 2³⁰ = 1,073,741,824 bytes; 1 TiB = 2⁴⁰ bytes). The bytes are the same, but the number shown is smaller:

| Disk purchased | Actual bytes     | What QTS shows     |
|:---------------|:-----------------|:-------------------|
| 500 GB (SSD)   | 500 × 10⁹        | **465 GiB**        |
| 4 TB (HDD)     | 4 × 10¹²         | **3.64 TiB**       |

All the calculations below use the GiB/TiB figures, which are the ones QNAP shows.

### The installation sequence

> [!TIP]
> **Lesson learned**: To force the system to install on the SSDs, I ran the initial Wizard **with only the SSDs installed**, without the HDDs.

The exact order was:

1. Install **only the two SSDs** in the NAS, without the HDDs
2. Boot the NAS and follow the **initial setup wizard**
3. Create the `SSDSystem` storage pool with the 2 SSDs in **RAID1**, configuring the three optional settings (over-provisioning, alert and snapshot reservation)
4. Create a **thick volume** inside the pool (choosing between thick, thin and static), with a size calculated so the 80% alert wouldn't fire right away (details below)
5. With the system already running (and QTS on the SSD as the system volume), **install all the applications**: both the ones I knew I would use and the ones I thought I might use in the future, to make sure they were installed on the SSD. For example:
    * **Container Station**: so containers run faster. I don't plan to run any for now, but this way I'm prepared
    * **Plex**: I won't use it in the short term, but I will in the medium or long term, for my music and for the occasional movie or series
6. With all the applications installed, **install the HDDs** and repeat the same steps (pool, settings, thick volume)

### Detailed Configuration

#### SSDSystem (RAID1 - Applications and OS)

* **Disks**: 2x 500GB (which the system sees as 465 GiB)
* **Over-provisioning (10%)**: I reserve 45 GiB. Between this reservation and what RAID1 itself consumes, the available space drops to **410 GiB**
* **Snapshots (20%)**: I reserve **82 GiB** (calculated on the 410 GiB)
* **Capacity alert (80%)**: Triggers at **328 GiB** (calculated on the 410 GiB)
* **Thick Volume**: I allocated **220 GiB**
    * *Safety calculation*: 220 (Volume) + 82 (Snapshots) = 302 GiB. Being below 328 GiB, the alert doesn't fire from the start

#### HDDData (RAID1 - Bulk Storage)

* **Disks**: 2x 4TB (which the system sees as 3.64 TiB). Over-provisioning doesn't apply here: it is a technique for SSDs
* **Available Capacity**: 3.63 TiB (RAID1 also consumes some space)
* **Snapshots (20%)**: I reserve **0.73 TiB** (calculated on the 3.63 TiB)
* **Capacity alert (80%)**: Triggers at **2.9 TiB** (calculated on the 3.63 TiB)
* **Thick Volume**: I allocated **2.1 TiB**
    * *Safety calculation*: 2.1 + 0.73 = 2.83 TiB (just below the 2.9 TiB alert threshold)

Summary of both pools:

| Item                           | SSDSystem | HDDData        |
|:-------------------------------|:----------|:---------------|
| Capacity purchased             | 500 GB    | 4 TB           |
| Capacity in base 2             | 465 GiB   | 3.64 TiB       |
| Over-provisioning              | 10%       | Not applicable |
| Available in the pool          | 410 GiB   | 3.63 TiB       |
| Snapshot reservation (20%)     | 82 GiB    | 0.73 TiB       |
| Alert threshold (80%)          | 328 GiB   | 2.9 TiB        |
| Thick volume                   | 220 GiB   | 2.1 TiB        |
| Volume + snapshots             | 302 GiB   | 2.83 TiB       |

## 3. Shared Folder Structure

I designed a scheme that separates performance from persistence:

| Folder                   | Pool      | Purpose                                                  | Cloud Backup? |
|:-------------------------|:----------|:---------------------------------------------------------|:--------------|
| **Documents**            | HDDData   | Documents in general (invoices, contracts, spreadsheets, etc) | Yes      |
| **Downloads**            | SSDSystem | Temporary QGet downloads (saves the HDD stress)          | No            |
| **HomeAssistantBackups** | HDDData   | Full Home Assistant backups                              | Yes           |
| **ManualBackups**        | HDDData   | Manual backups and QTS system backups                    | Yes           |
| **MediaArchive**         | HDDData   | RAW or third-party media (Not indexed)                   | Yes           |
| **MediaGallery**         | HDDData   | Media processed for consumption (Indexed)                | Yes           |
| **MediaLibrary**         | HDDData   | Long-term storage for downloads (QGet).                  | No            |
| **MediaMobile**          | HDDData   | Photos/Videos from phones via **QFile Pro** (Indexed)    | Yes           |
| **Music**                | HDDData   | My historical music collection.                          | Yes           |

Some details the table doesn't capture:

* **Downloads** is on the SSD because downloads arrive little by little, and this way I avoid lots of small writes on the HDDs. For me, whatever I download with QGet is temporary: it gets consumed within a reasonable time and deleted. That is why it isn't included in the backup
* **MediaLibrary** is the place meant for longer-term storage of what is downloaded with QGet. I'm not using it for now, and it isn't included in the backup either
* **ManualBackups** holds the copies I make by hand and on specific occasions, as well as the system backup (section 6)
* **MediaArchive** and **MediaGallery** hold the same type of content: third-party media, or mine but not made with the phone (for example, with a DSLR camera). The difference is the format: in `MediaArchive` it is RAW or lightly compressed, to preserve it, not to view it; in `MediaGallery` it is processed and compressed for consumption
* **Music** is my music from a whole lot of years ago, from before streaming platforms existed

### MediaMobile: one folder per phone

Inside `MediaMobile` I create one folder per phone, and inside each one, two subfolders:

* **Cámara**: the phone's camera is synced
* **Selección manual**: another folder on the phone is synced. The photos and videos that reach me from third parties through messaging apps and that I want to keep, I move to that folder, and that's how they end up on the NAS. The selection is manual and deliberate

I configure the sync of both folders on the phone with **QFile Pro**, which lets you sync phone folders with the NAS.

### Multimedia Console and Indexing

I have configured only the `MediaMobile` and `MediaGallery` folders as content sources in **Multimedia Console**. This means QuMagie's thumbnails and AI recognition will only work on these folders, ignoring the "dead archive" of `MediaArchive`.

## 4. Users and Secure Access

* **Administration**: The `admin` user is disabled. QTS's initial wizard now proposes creating your own administrator user and, when you do, it disables `admin` automatically. When I set up the TS-251 it wasn't like that: `admin` was still active and I had to create my own user by hand so as not to use it. I don't know in which version it changed
* **Passwordless login**: My personal administrator user logs in **without a password** via **QNAP Authenticator**
* **Service Users**:
    * `homeassistantbackups`: Used by Home Assistant to upload its backups to the NAS. Exclusive access to its `HomeAssistantBackups` folder
    * `homeassistantmonitor`: Used by the QNAP integration in Home Assistant to monitor the NAS. It needs delegated "System monitoring" permissions

## 5. Network and Security: The Invisible Perimeter

* **Static IP**: Reserved on the router (DHCP tied to the NAS's MAC)
* **External Access**: Only via **Tailscale** (VPN), installed outside the NAS. It is the only entry point
* **Proxy and DNS**: I use **AdGuard Home** as local DNS and **Nginx Proxy Manager (NPM)**, which runs on Home Assistant, for SSL certificates (Let's Encrypt). In AdGuard I have a *wildcard* entry for my domain: all subdomains point to the proxy, and the proxy forwards each one to its service, the NAS included
* **The HTTP dilemma**: The internal Proxy -> NAS connection goes over HTTP. Since nothing is exposed to the internet and I use a VPN, the risk is minimal compared with the complexity of managing internal Let's Encrypt certificates on the NAS without MyQNAPCloud

On that last point: the most correct approach would be to also encrypt the proxy -> NAS leg, but that requires a certificate on the NAS. I believe QTS can generate Let's Encrypt certificates, but I don't know which domain it would use or whether it would require MyQNAPCloud. I would need more research time and I don't see a big benefit: if someone got into my local network, the problem would be much bigger than the fact that the proxy and the NAS talk over HTTP.

I use the NAS's DNS name in the mobile apps and when I access the NAS from the PC's browser.

> [!WARNING]
> **Problem identified with Qsync**: When using the Proxy's DNS name, I suffered disconnections. **Solution**: I configured Qsync on the PC by the NAS's **direct IP** (which is static by MAC). On the phone, DNS works perfectly.

> [!NOTE]
> **Solution not fully understood**: I don't know for sure why it was failing. I suspect file sizes and some missing configuration in NPM's proxy host. To avoid making life complicated, and since the IP is reserved on the router, I went with the IP.

In the mobile app that also uploads files (QFile Pro) I use the DNS name, going through the proxy, and I haven't had problems. If one day the upload of some file failed, I would apply the same solution: not going through the proxy.

A more elegant alternative to keep using a DNS name without going through the proxy would be to create in AdGuard Home a **specific entry for the NAS that points directly to its IP**, above the wildcard. The catch: with my current configuration that connection would no longer be encrypted. To encrypt it I would need a certificate on the NAS itself, with the research and configuration that implies.

### The MyQNAPCloud case

QNAP notifications require MyQNAPCloud. I have decided **not to use it** for notifications or access: no QNAP mobile app has it configured. The only exception is the **Authenticator** app, since it is a technical requirement of QNAP for passwordless login.

Giving up MyQNAPCloud means giving up QNAP notifications. To have a minimum of monitoring, I use the Home Assistant integration with the `homeassistantmonitor` user and an automation that sends me a notification on my phone if the system is not well. It is more limited than all of QNAP's notification options, but I prefer not to use MyQNAPCloud, and on the TS-251 I didn't use notifications either.

## 6. Snapshots and Backups

### Snapshots: The life insurance

A snapshot freezes the state of a volume at a specific moment. On QNAP they work at block level and with *copy-on-write*:

* **When created**: it is almost instant and at first takes up practically nothing. It doesn't copy the data: it only "marks" which blocks make up the volume at that moment
* **Afterwards**: when a block changes or is deleted, the original block is preserved for the snapshot. The snapshot grows only with the blocks that have changed since it was taken. That is why they are incremental
* **If nothing changes**: a new snapshot consumes almost nothing
* **On reaching the configured maximum**: the oldest one is deleted
* **Where they live**: in the same pool. That is what the 20% reservation is for: it guarantees there is always room for new snapshots

My schedule:

| Pool      | Frequency     | Retention     |
|:----------|:--------------|:--------------|
| SSDSystem | Daily, 04:00  | 7 versions    |
| HDDData   | Daily, 04:15  | 30 versions   |

They are useful against accidental deletions or malware attacks (including ransomware): you just go back to an earlier snapshot.

> [!WARNING]
> **A snapshot is not a backup.** It lives on the same disks as the data. If the pool or the NAS is lost, they are lost with it. That is what the copies in the next section are for.

### System Backup and HBS3

1. **QTS Backup**: Daily (00:30) encrypted in `ManualBackups`
2. **Cloud Backup**: Daily (05:00) encrypted to OneDrive via HBS3

#### System backup (NAS configuration)

It is a copy of the entire NAS configuration. When I set up the TS-251 it couldn't be automated: you had to do it by hand and it generated a file. Now it can be scheduled. I have it daily at **00:30**, stored in `ManualBackups/qnap/ts264` and **encrypted with a key**.

#### Cloud data backup with HBS3

The off-site copy of the 3-2-1 goes to **OneDrive**. **Hybrid Backup Sync 3 (HBS3)** makes it very easy to create backups and send them to a cloud provider. This copy is also **encrypted with a key**, different from the system backup's.

| Parameter                   | Value                                                                                                 |
|:----------------------------|:------------------------------------------------------------------------------------------------------|
| Schedule                    | Daily, 05:00                                                                                          |
| Folders                     | `Documents`, `HomeAssistantBackups`, `ManualBackups`, `MediaArchive`, `MediaGallery`, `MediaMobile`, `Music`, `homes` |
| Retention                   | 30 versions                                                                                           |
| Quick check                 | Sundays, 07:00                                                                                        |
| Content check               | Day 1 of each month, 08:00                                                                            |
| Deduplication               | QuDedup enabled                                                                                       |
| Encryption                  | Yes, with its own key                                                                                 |

`homes` is the shared folder where QTS stores each user's personal folders. `Downloads` and `MediaLibrary` are left out on purpose (section 3).

The quick check is a lightweight verification of the copy; the content check reviews the data in depth, which is why I run it less often.

#### QuDedup: what it is and how it optimizes

**QuDedup** is QNAP's own deduplication technology within HBS 3:

* **At the source and by blocks**: the NAS splits the data into blocks and detects the repeated ones before sending them. A block that is already at the destination is not transferred again. This reduces bandwidth, time and copy size
* **Encryption at the source**: the data leaves the NAS already encrypted
* **Proprietary format**: at the destination they are stored in `.qdff` format, proprietary to QNAP
* **Restorable without a NAS**: with the free **QuDedup Extract Tool** (Windows, macOS and Ubuntu) you can restore even if you have no NAS at all. Very relevant for the disaster plan (section 7)
* **Renaming is free**: if I rename a file, only metadata is sent
* **Hardware requirement**: it only works on NAS units with an x86 CPU (Intel or AMD). The TS-264 has an Intel processor, so it qualifies
* **One caveat**: for video files, QNAP recommends snapshots instead of deduplication

#### What each cloud copy looks like

* **The first copy is full**: all unique blocks are uploaded
* **The following ones are incremental**: only the new unique blocks are sent, and they are added to the same deduplicated store. What is generated each day is proportional to what has changed, not to the total
* **Deletions** are marked, nothing is resent
* **Versions**: they are kept according to the retention policy. There is a simple one (N versions or N days) and a smart one (hourly, daily, weekly, monthly). I use the simple one with 30 versions; with a daily copy, that is roughly a month of history
* **On restore**: there is no need to apply a chain of increments by hand. The tool reconstructs any version directly from the deduplicated store

## 7. Initial Load and Disaster Plan

Since the PC already had all the data, instead of copying from one NAS to the other I loaded the data using **Qsync from the PC**:

1. I paused the sync with the old NAS (TS-251) on the PC
2. I configured the sync with the new NAS (TS-264) and paused it too
3. I moved the content of the old NAS's synced folders locally to the TS-264's new synced folders
4. I resumed the sync with the new NAS folder by folder

As I explained in section 5, Qsync on the PC doesn't go through the proxy: it connects directly to the NAS by IP and unencrypted.

### The Emergency Kit (Essential)

I realized there was a critical flaw. Everything important is encrypted, and almost all the keys live in the same place: the password manager (VaultWarden, which runs on Home Assistant).

| Encrypted item                                       | Where it is stored                                         | Where the key is      |
|:-----------------------------------------------------|:-----------------------------------------------------------|:----------------------|
| Home Assistant backups (include VaultWarden and its data) | NAS                                                   | Password manager      |
| TS-264 system backup                                 | NAS                                                        | Password manager      |
| NAS data backup (HBS3, includes the two above)       | OneDrive                                                   | Password manager      |
| JSON export of the password manager (done by hand once) | A NAS folder (included in HBS3) and, via Qsync, my PC and my laptop | I memorize it |

The problem is the scenario of **total catastrophe, where only OneDrive is left**: the backup is encrypted, and the key is in a password manager that no longer exists. Both the JSON export and the Home Assistant backups (with VaultWarden inside) are precisely inside that encrypted backup.

To avoid a total lockout, I created an **AES-256 encrypted ZIP with a password (which I do memorize)** containing a TXT with the encryption keys:

* HBS3 encryption key (data backup on OneDrive)
* QTS system backup encryption key
* Home Assistant backups encryption key

The ZIP is on my PC and in the **root of OneDrive, outside the NAS backups**, so it doesn't depend on anything that has to be decrypted first. The only two keys that are not written down anywhere, the ZIP's own and the VaultWarden export's, I memorize.

With the ZIP, even if only OneDrive is left, I can download it, open it and, with the HBS3 key, restore the data (with QuDedup Extract Tool if I have no NAS). That gives me back, among other things, the Home Assistant backups (and with them VaultWarden), the system backup and the password manager's JSON export, and I have the keys to decrypt them all.

This ZIP is my "master key" in case of total catastrophe: it lets me decrypt what's needed and start recovering things.

## 8. Mobile Applications

| App               | What I use it for                                                                                                                  | MyQNAPCloud?  |
|:------------------|:-----------------------------------------------------------------------------------------------------------------------------------|:--------------|
| **QManager**      | Checking the general status and some administration tasks, such as updating the firmware                                           | No            |
| **QFile Pro**     | Browsing documents, occasionally uploading one from the phone and syncing the camera and the manual selection folder (section 3)   | No            |
| **QuMagie**       | Viewing the NAS's photos and videos                                                                                                | No            |
| **Authenticator** | Passwordless login                                                                                                                 | Yes           |

* **Authenticator** is the only app with MyQNAPCloud configured: it cannot work without it
* The others need a direct connection to the NAS: either I'm on the local network, or I'm connected to the VPN
* **All** the applications are protected with a PIN

---
slug: wind-solar-panels-shadow-simulator-story
title: "Why I built a solar panel shadow simulator"
summary: "The wind kept moving my solar panels and nobody could give me data to reposition them. That's how a browser-based shadow simulator was born."
date: 2026-06-16
lastmod: 2026-12-05
draft: false
tags:
  - Software Development
  - React
  - Three.js
---

There are windy nights when I struggle to sleep, and the culprit is the solar panels on my terrace. I wanted to place them differently, but nobody could tell me, with actual data, how much production I would lose to shadows. So I built a [solar panel shadow simulator]({{< ref "projects/solar-panel-shadow-simulator" >}}) to find out.

## Nine panels and a lot of wind

I live in a terraced house with a flat, walkable roof terrace. About three years ago we replaced the gas boiler with an air-source heat pump and built a swimming pool. With the whole house running on electricity, solar panels made sense and could be paid back in a reasonable time.

The installation had nine 2x1 meter panels rated at 415 Wp (about 3.7 kWp in total) and a Huawei SUN2000 inverter. They were mounted in three rows of three, tight against each other, like one huge panel. It faced south, tilted at 20°, on a structure that raised it 70 or 80 cm, the height of the low wall around the terrace.

Nothing was bolted to the floor: the structure was held down with ballast. That was my request. We'd had damp problems, fixing them cost quite a lot of money, and I didn't want a single new hole in the terrace.

It all looked perfect, until the windy days arrived. Where I live there are strong gusts many days a year, and I wasn't aware of it until I had the panels up there. The wind moved the structure, which stopped sitting properly and spreading the weight as it should. I reinforced the fastening and repositioned it as best I could, but putting it back exactly where it was was impossible and I wasn't happy with the result. The installation company had stopped answering.

It caused me a lot of anxiety. After several years like that, I asked for quotes to arrange the panels differently. I was willing to lose some production in exchange for peace of mind and safety.

## Plenty of opinions and no data

Several installers came by, and one of them gave me a few proposals, some of them interesting. The problem was knowing how the change would affect production. The answers were along the lines of "I reckon..." or "you're going to lose a lot".

They made me doubt myself. If shadows were going to bring production down to zero, it made no sense to spend money repositioning the panels. I might as well take them down.

I needed to compare my current installation with the new proposals, with at least a minimum of accuracy. The hard part was taking every possible shadow into account, and that's where the project started.

## What I asked of the tool

- **Help me decide with numbers.** It sounds obvious, but it was the main goal. Everything else was secondary
- **Cost zero euros.** It had to be reliable and always available, but without renting a server or paying every month. That's why I didn't want a backend: keeping one running 24 hours a day for free is hard. Everything had to run in the browser
- **Respect privacy.** An accurate calculation needs the coordinates of the house, which is sensitive data. I didn't want to store them in a database or send them to just any server. Only Open-Meteo, the weather data service, receives them, and that's optional: with the geometric estimate nothing is sent
- **Be useful to more people.** To homeowners in a situation similar to mine, or to professionals who wanted to back their proposals with data instead of opinions. I even daydreamed about making some money from it and striking a deal with an installer, although I'm aware my case is very particular

I had already published [EnergyDatum]({{< ref "projects/energydatum" >}}) this way, another web tool deployed on GitHub Pages. It worked very well, but the development was convoluted, very much a "do it all myself" affair: I didn't use any frontend framework, so I had to define the whole structure on my own, with JavaScript, jQuery and Plotly for the interactive charts. This time I preferred a framework: React. My thing is backend with Java and Spring, but with the help of AI I thought I could manage.

## The result

The application does everything I had set out to do. It's a static website on GitHub Pages, with no backend, and it lets you:

- Define the shape of the terrace, the low walls, the railings and the position of the panels
- See the installation and its shadows in 3D, with the estimated production at a given moment
- Show the points checked on each panel and which ones are in shadow. This helps you understand why the annual estimate comes out odd on a particular day or month
- Compare several panel layouts
- Estimate production using the weather of previous years
- Take optimizers into account, which let each panel work at its own pace even if others are in the shade
- Export PDF reports and save backups of the configuration

It also spreads the calculations across the processor's available threads to finish faster. Both how it works and how to configure it are documented, and on the [project page]({{< ref "projects/solar-panel-shadow-simulator" >}}) you'll find the links to try it.

## Is the change worth it?

The new layout uses the same panels, but in three separate rows, closer to the floor, tilted at 9° and with optimizers. According to the simulator, it would produce more or less the same as the current installation, or even a bit more.

These are the numbers, with the 2025 weather:

| Layout | Annual production |
|---|---|
| Current, actual production | 5.55 MWh |
| Current, according to the simulator | 5.52 MWh |
| New, according to the simulator | 5.60 MWh |

The estimate is very close to the actual production, but it shouldn't be trusted too much, because it depends on the measurements. If I set the current panels 10 cm higher in the configuration, it goes up by 4%. In an upcoming post I'll explain the calculation in more detail, with numbers.

I was willing to lose production, and it turns out I can stay more or less the same. With that result, we decided to make the change. We'll wait until summer is over, though.

## What I've learned

### About estimating production

It's very complex, because many variables come into play: the exact position of the panels, the walls, the heights, the tilts... And also the settings of the calculation itself, such as how many points are checked in each zone of the panel and how many have to be in shadow for the zone to be considered lost.

### Technical

- **How an installation produces power.** I now have a better understanding of the diodes that split each panel into zones, the *strings* (panels connected in series to the inverter) and the optimizers
- **How shadows are calculated.** Rays are cast from the panels toward the sun to see whether anything blocks them (*ray casting*), and a data structure called BVH speeds up the search
- **Document, document, document.** From the start it was clear to me that the concepts and the development had to be documented, both technically and functionally
- **Having no backend is also a limitation.** A browser only lets a website read data from another domain if that domain allows it (CORS). I wanted to use PVGIS, which estimates the production of a typical year from past years and is useful to get an idea of the coming ones, but it doesn't accept calls from the browser. In the end I used Open-Meteo's historical API, which does accept them, although it only has data for past dates

## Developing with AI without being a frontend developer

I didn't use agent mode: I copied and pasted the code. That way I was a bit more aware of what I was doing and sometimes spotted parts that could be simplified. But when the project grew, I felt I was losing control. I don't know React, so I had to trust the technologies, architecture and patterns the AI proposed. I wasn't familiar with Three.js or the angle and projection formulas either, which is why I tried to document the essentials.

The most maddening part was the errors the AI couldn't fix. Its explanation was convincing, but the problem was still there. With agent mode it would have been easier. Also, I didn't have a paid plan: I ran out of tokens many times and had to wait to continue.

## Update: November 2026

The change is done. There are now three separate rows of three panels, all with optimizers and tilted at 9°, on Sunballast concrete bases that act as ballast, again with no fixing to the floor. The lower edge of the panels sits a little over half a meter above the floor, and the upper edge only sticks out about 5 or 10 cm above the low wall.

![Three rows of nearly flat solar panels on concrete bases on a rooftop terrace](new-installation.jpg)

When I resumed the conversations after the summer, I decided to also add a battery and island mode, which lets the installation keep working when the power goes out. During the major blackout in Spain, the power went out and it was as if I had no panels at all.

Changing the inverter was a side decision. Huawei's batteries were too expensive, and it worked out better financially to install a DEYE inverter and battery. Besides, it isn't a closed solution like Huawei's: it accepts batteries from other brands. On top of that, the Huawei integration with Home Assistant didn't allow full privacy, and the DEYE one does.

And most importantly: the wind problem is solved. Now we wait a year to see how accurate the production estimates were.

## Correction: December 2026

The first version of this post said that the simulator estimated 4.5 MWh for the old installation, and I blamed the measurements for the difference with the actual production. In fact, the simulator had a bug: it assumed that, without optimizers, the most shaded panel limited all the others in its *string*. The diodes allow the shaded part to be skipped, so the rest keeps producing almost normally.

It's now fixed, and the figures in this post are the new ones. The conclusion doesn't change: the new layout would produce more or less the same as the old one.

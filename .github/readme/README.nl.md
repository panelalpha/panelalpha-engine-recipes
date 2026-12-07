<div align="center">

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="../assets/panelalpha-engine.svg"><img src="../assets/panelalpha-engine-light.svg" alt="PanelAlpha Engine" width="360"></picture></p>

<h1>App-recepten<br>voor PanelAlpha Engine.</h1>

<h3>
Kant-en-klare instructies voor 987 open-sourceapps die meer nodig hebben dan hun code om te draaien.
</h3>

<h3>
<a href="#hoe-het-werkt"><b>Hoe het werkt</b></a> ·
<a href="#een-recept-toevoegen-of-verbeteren"><b>Recept toevoegen</b></a> ·
<a href="#praat-met-ons-op-discord"><b>Discord</b></a>
</h3>

<p>
<a href="../../README.md">English</a>
· <a href="README.pl.md">Polski</a>
· <a href="README.de.md">Deutsch</a>
· <b>Nederlands</b>
· <a href="README.es.md">Español</a>
· <a href="README.fr.md">Français</a>
· <a href="README.it.md">Italiano</a>
· <a href="README.pt-BR.md">Português</a>
· <a href="README.uk.md">Українська</a>
· <a href="README.ar.md">العربية</a>
· <a href="README.zh-CN.md">简体中文</a>
</p>

<p>
<a href="#een-recept-vinden"><img src="https://img.shields.io/badge/recipes-987-2f8f46" alt="987 recepten"></a>
<a href="https://github.com/panelalpha/panelalpha-engine"><img src="https://img.shields.io/badge/PanelAlpha_Engine-2.5.0+-E65E12" alt="Voor PanelAlpha Engine 2.5.0 of nieuwer"></a>
<a href="https://discord.gg/9twHWR7xGX"><img src="https://img.shields.io/badge/Discord-join-5865F2?logo=discord&logoColor=white" alt="Word lid van Discord"></a>
</p>

</div>

---

## Wat is deze repository?

[PanelAlpha Engine](https://github.com/panelalpha/panelalpha-engine) rolt de meeste apps zelf uit vanuit Git. Sommige apps hebben meer nodig dan de code laat zien: een eerst ingerichte database, een secret, een beheerderslogin of een vast instellingenbestand.

Een **recept** regelt dat voor één app. Deze repository bevat recepten voor 987 open-sourceapps, zoals WordPress, n8n, Umami en listmonk. Als je er een uitrolt, vindt de engine het recept en gebruikt het. Je hoeft niets te doen.

## Hoe het werkt

Elke engine downloadt deze repository één keer per dag. Een nieuw of verbeterd recept bereikt elke engine binnen een dag, zonder update van de engine.

**Een uitrol wacht nooit op de download en mislukt er nooit door.** Als de download niet lukt, houdt de engine de recepten die hij al heeft.

### Welk recept wordt gebruikt

Voor elke app neemt de engine het eerste van deze dat bestaat:

1. Instructies die de repository van de app zelf meelevert, in een map `.panelalpha/`.
2. Een recept dat je op je eigen engine zet.
3. Het recept uit deze repository.

## Een recept vinden

Elk recept staat in een map die is genoemd naar het adres van de repository van de app. Het recept voor `https://github.com/umami-software/umami` staat in [`github.com/umami-software/umami/`](../../github.com/umami-software/umami/). De `README.md` ervan zegt wat de app nodig heeft en hoe het recept dat geeft.

## Een recept toevoegen of verbeteren

Open een merge request naar `master`. Elke merge wordt op GitHub gepubliceerd en engines krijgen hem binnen een dag.

Hoe je een recept schrijft en test: [Een recept schrijven](../../CONTRIBUTING.md).

## Op je engine

Voer deze uit op de server van de engine.

| Opdracht | Wat het doet |
|:---|:---|
| `pae recipes:status` | Toont waar de recepten vandaan komen en wat de laatste download vond |
| `pae recipes:update` | Downloadt de recepten nu, zonder een dag te wachten |
| `pae configure recipes` | Zet de download uit of aan, of wijst de engine naar een andere repository |

Je assistent kan dezelfde instellingen controleren en wijzigen via de MCP-tools van de engine.

## Praat met ons op Discord

[Discord](https://discord.gg/9twHWR7xGX) is de belangrijkste plek om het PanelAlpha-team te bereiken. Stel een vraag over een recept, vertel ons welke app zich niet laat uitrollen of laat ons een recept zien dat je schreef.

<br><div align="center">
<a href="https://discord.gg/9twHWR7xGX">
<img src="https://raw.githubusercontent.com/panelalpha/panelalpha-engine/main/docs/assets/discord-banner.png" alt="Praat met ons op Discord, de belangrijkste plek om het PanelAlpha-team te bereiken" width="760">
</a>
</div><br>

Heb je liever een forum, gebruik dan [community.panelalpha.com](https://community.panelalpha.com/).

## Beveiliging

Een recept draait op elke engine die het downloadt. Meld een kwetsbaarheid privé, nooit in een openbare issue: [manage.panelalpha.com/contact](https://manage.panelalpha.com/contact).

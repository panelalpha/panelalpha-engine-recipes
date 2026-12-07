<div align="center">

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset=".github/assets/panelalpha-engine.svg"><img src=".github/assets/panelalpha-engine-light.svg" alt="PanelAlpha Engine" width="360"></picture></p>

<h1>App recipes<br>for PanelAlpha Engine.</h1>

<h3>
Ready instructions for 987 open-source apps that need more than their code to run.
</h3>

<h3>
<a href="#how-it-works"><b>How it works</b></a> ·
<a href="#add-or-fix-a-recipe"><b>Add a recipe</b></a> ·
<a href="#talk-to-us-on-discord"><b>Discord</b></a>
</h3>

<p>
<b>English</b>
· <a href=".github/readme/README.pl.md">Polski</a>
· <a href=".github/readme/README.de.md">Deutsch</a>
· <a href=".github/readme/README.nl.md">Nederlands</a>
· <a href=".github/readme/README.es.md">Español</a>
· <a href=".github/readme/README.fr.md">Français</a>
· <a href=".github/readme/README.it.md">Italiano</a>
· <a href=".github/readme/README.pt-BR.md">Português</a>
· <a href=".github/readme/README.uk.md">Українська</a>
· <a href=".github/readme/README.ar.md">العربية</a>
· <a href=".github/readme/README.zh-CN.md">简体中文</a>
</p>

<p>
<a href="#find-a-recipe"><img src="https://img.shields.io/badge/recipes-987-2f8f46" alt="987 recipes"></a>
<a href="https://github.com/panelalpha/panelalpha-engine"><img src="https://img.shields.io/badge/PanelAlpha_Engine-2.5.0+-E65E12" alt="For PanelAlpha Engine 2.5.0 or later"></a>
<a href="https://discord.gg/9twHWR7xGX"><img src="https://img.shields.io/badge/Discord-join-5865F2?logo=discord&logoColor=white" alt="Join Discord"></a>
</p>

</div>

---

## What is this repository?

[PanelAlpha Engine](https://github.com/panelalpha/panelalpha-engine) deploys most apps from Git on its own. Some apps need more than the code shows: a database set up first, a secret, an admin login or a fixed setup file.

A **recipe** covers that for one app. This repository holds recipes for 987 open-source apps, such as WordPress, n8n, Umami and listmonk. When you deploy one of them, the engine finds its recipe and uses it. You do not have to do anything.

## How it works

Every engine downloads this repository once a day. A new or fixed recipe reaches every engine within a day, without an engine update.

**A deploy never waits for the download and never fails because of it.** When the download does not work, the engine keeps the recipes it already has.

### Which recipe is used

For each app the engine takes the first of these that exists:

1. Instructions the app's own repository ships, in a `.panelalpha/` folder.
2. A recipe you put on your own engine.
3. The recipe from this repository.

## Find a recipe

Each recipe sits in a folder named after the address of the app's repository. The recipe for `https://github.com/umami-software/umami` is in [`github.com/umami-software/umami/`](github.com/umami-software/umami/). Its `README.md` says what the app needs and how the recipe gives it.

## Add or fix a recipe

Open a merge request into `master`. Every merge is published to GitHub, and engines get it within a day.

How to write and test a recipe: [Writing a recipe](CONTRIBUTING.md).

## On your engine

Run these on the engine server.

| Command | What it does |
|:---|:---|
| `pae recipes:status` | Shows where the recipes come from and what the last download found |
| `pae recipes:update` | Downloads the recipes now, without waiting a day |
| `pae configure recipes` | Turns the download off or on, or points the engine at another repository |

Your assistant can check and change the same settings through the engine's MCP tools.

## Talk to us on Discord

[Discord](https://discord.gg/9twHWR7xGX) is the main place to reach the PanelAlpha team. Ask about a recipe, tell us which app does not deploy or show us a recipe you wrote.

<br><div align="center">
<a href="https://discord.gg/9twHWR7xGX">
<img src="https://raw.githubusercontent.com/panelalpha/panelalpha-engine/main/docs/assets/discord-banner.png" alt="Talk to us on Discord, the main place to reach the PanelAlpha team" width="760">
</a>
</div><br>

If you prefer a forum, use [community.panelalpha.com](https://community.panelalpha.com/).

## Security

A recipe runs on every engine that downloads it. Report a vulnerability privately, never in a public issue: [manage.panelalpha.com/contact](https://manage.panelalpha.com/contact).

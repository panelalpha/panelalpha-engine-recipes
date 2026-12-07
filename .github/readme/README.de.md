<div align="center">

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="../assets/panelalpha-engine.svg"><img src="../assets/panelalpha-engine-light.svg" alt="PanelAlpha Engine" width="360"></picture></p>

<h1>App-Rezepte<br>für PanelAlpha Engine.</h1>

<h3>
Fertige Anleitungen für 987 Open-Source-Apps, die mehr als ihren Code brauchen, um zu laufen.
</h3>

<h3>
<a href="#so-funktioniert-es"><b>So funktioniert es</b></a> ·
<a href="#ein-rezept-hinzufügen-oder-korrigieren"><b>Rezept hinzufügen</b></a> ·
<a href="#sprich-mit-uns-auf-discord"><b>Discord</b></a>
</h3>

<p>
<a href="../../README.md">English</a>
· <a href="README.pl.md">Polski</a>
· <b>Deutsch</b>
· <a href="README.nl.md">Nederlands</a>
· <a href="README.es.md">Español</a>
· <a href="README.fr.md">Français</a>
· <a href="README.it.md">Italiano</a>
· <a href="README.pt-BR.md">Português</a>
· <a href="README.uk.md">Українська</a>
· <a href="README.ar.md">العربية</a>
· <a href="README.zh-CN.md">简体中文</a>
</p>

<p>
<a href="#ein-rezept-finden"><img src="https://img.shields.io/badge/recipes-987-2f8f46" alt="987 Rezepte"></a>
<a href="https://github.com/panelalpha/panelalpha-engine"><img src="https://img.shields.io/badge/PanelAlpha_Engine-2.5.0+-E65E12" alt="Für PanelAlpha Engine 2.5.0 oder neuer"></a>
<a href="https://discord.gg/9twHWR7xGX"><img src="https://img.shields.io/badge/Discord-join-5865F2?logo=discord&logoColor=white" alt="Discord beitreten"></a>
</p>

</div>

---

## Was ist dieses Repository?

[PanelAlpha Engine](https://github.com/panelalpha/panelalpha-engine) stellt die meisten Apps allein aus Git bereit. Manche Apps brauchen mehr, als der Code zeigt: eine zuerst eingerichtete Datenbank, ein Secret, einen Admin-Login oder eine feste Setup-Datei.

Ein **Rezept** deckt das für eine App ab. Dieses Repository enthält Rezepte für 987 Open-Source-Apps, zum Beispiel WordPress, n8n, Umami und listmonk. Wenn du eine davon bereitstellst, findet die Engine ihr Rezept und nutzt es. Du musst nichts tun.

## So funktioniert es

Jede Engine lädt dieses Repository einmal am Tag herunter. Ein neues oder korrigiertes Rezept erreicht jede Engine innerhalb eines Tages, ohne Update der Engine.

**Eine Bereitstellung wartet nie auf den Download und schlägt nie wegen ihm fehl.** Wenn der Download nicht klappt, behält die Engine die Rezepte, die sie schon hat.

### Welches Rezept verwendet wird

Für jede App nimmt die Engine das erste davon, das es gibt:

1. Anleitungen, die das Repository der App selbst mitliefert, in einem Ordner `.panelalpha/`.
2. Ein Rezept, das du auf deiner eigenen Engine ablegst.
3. Das Rezept aus diesem Repository.

## Ein Rezept finden

Jedes Rezept liegt in einem Ordner, der nach der Adresse des App-Repositorys benannt ist. Das Rezept für `https://github.com/umami-software/umami` liegt in [`github.com/umami-software/umami/`](../../github.com/umami-software/umami/). Seine `README.md` sagt, was die App braucht und wie das Rezept es liefert.

## Ein Rezept hinzufügen oder korrigieren

Öffne einen Merge Request nach `master`. Jeder Merge wird auf GitHub veröffentlicht, und die Engines bekommen ihn innerhalb eines Tages.

Wie du ein Rezept schreibst und testest: [Ein Rezept schreiben](../../CONTRIBUTING.md).

## Auf deiner Engine

Führe diese Befehle auf dem Server der Engine aus.

| Befehl | Was er tut |
|:---|:---|
| `pae recipes:status` | Zeigt, woher die Rezepte kommen und was der letzte Download gefunden hat |
| `pae recipes:update` | Lädt die Rezepte jetzt herunter, ohne einen Tag zu warten |
| `pae configure recipes` | Schaltet den Download aus oder an oder richtet die Engine auf ein anderes Repository |

Dein Assistent kann dieselben Einstellungen über die MCP-Tools der Engine prüfen und ändern.

## Sprich mit uns auf Discord

[Discord](https://discord.gg/9twHWR7xGX) ist der wichtigste Ort, um das PanelAlpha-Team zu erreichen. Frag nach einem Rezept, sag uns, welche App sich nicht bereitstellen lässt, oder zeig uns ein Rezept, das du geschrieben hast.

<br><div align="center">
<a href="https://discord.gg/9twHWR7xGX">
<img src="https://raw.githubusercontent.com/panelalpha/panelalpha-engine/main/docs/assets/discord-banner.png" alt="Sprich mit uns auf Discord, dem wichtigsten Ort, um das PanelAlpha-Team zu erreichen" width="760">
</a>
</div><br>

Wenn du ein Forum bevorzugst, nutze [community.panelalpha.com](https://community.panelalpha.com/).

## Sicherheit

Ein Rezept läuft auf jeder Engine, die es herunterlädt. Melde eine Sicherheitslücke privat, nie in einem öffentlichen Issue: [manage.panelalpha.com/contact](https://manage.panelalpha.com/contact).

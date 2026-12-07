<div align="center">

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="../assets/panelalpha-engine.svg"><img src="../assets/panelalpha-engine-light.svg" alt="PanelAlpha Engine" width="360"></picture></p>

<h1>Ricette per le app<br>di PanelAlpha Engine.</h1>

<h3>
Istruzioni pronte per 987 app open source che per funzionare hanno bisogno di più del loro codice.
</h3>

<h3>
<a href="#come-funziona"><b>Come funziona</b></a> ·
<a href="#aggiungi-o-correggi-una-ricetta"><b>Aggiungi una ricetta</b></a> ·
<a href="#parla-con-noi-su-discord"><b>Discord</b></a>
</h3>

<p>
<a href="../../README.md">English</a>
· <a href="README.pl.md">Polski</a>
· <a href="README.de.md">Deutsch</a>
· <a href="README.nl.md">Nederlands</a>
· <a href="README.es.md">Español</a>
· <a href="README.fr.md">Français</a>
· <b>Italiano</b>
· <a href="README.pt-BR.md">Português</a>
· <a href="README.uk.md">Українська</a>
· <a href="README.ar.md">العربية</a>
· <a href="README.zh-CN.md">简体中文</a>
</p>

<p>
<a href="#trova-una-ricetta"><img src="https://img.shields.io/badge/recipes-987-2f8f46" alt="987 ricette"></a>
<a href="https://github.com/panelalpha/panelalpha-engine"><img src="https://img.shields.io/badge/PanelAlpha_Engine-2.5.0+-E65E12" alt="Per PanelAlpha Engine 2.5.0 o successivo"></a>
<a href="https://discord.gg/9twHWR7xGX"><img src="https://img.shields.io/badge/Discord-join-5865F2?logo=discord&logoColor=white" alt="Unisciti a Discord"></a>
</p>

</div>

---

## Cos'è questo repository?

[PanelAlpha Engine](https://github.com/panelalpha/panelalpha-engine) fa il deploy da Git della maggior parte delle app da solo. Alcune app hanno bisogno di più di ciò che mostra il codice: un database da creare prima, un segreto, un login da amministratore o un file di configurazione fisso.

Una **ricetta** se ne occupa per una singola app. Questo repository contiene le ricette per 987 app open source, come WordPress, n8n, Umami e listmonk. Quando fai il deploy di una di queste app, l'engine trova la sua ricetta e la usa. Non devi fare nulla.

## Come funziona

Ogni engine scarica questo repository una volta al giorno. Una ricetta nuova o corretta arriva a ogni engine entro un giorno, senza aggiornare l'engine.

**Un deploy non aspetta mai il download e non fallisce mai a causa sua.** Quando il download non funziona, l'engine tiene le ricette che ha già.

### Quale ricetta viene usata

Per ogni app l'engine prende la prima di queste che esiste:

1. Le istruzioni che il repository dell'app include, in una cartella `.panelalpha/`.
2. Una ricetta che metti sul tuo engine.
3. La ricetta di questo repository.

## Trova una ricetta

Ogni ricetta sta in una cartella con il nome dell'indirizzo del repository dell'app. La ricetta per `https://github.com/umami-software/umami` è in [`github.com/umami-software/umami/`](../../github.com/umami-software/umami/). Il suo `README.md` dice di cosa ha bisogno l'app e come la ricetta glielo dà.

## Aggiungi o correggi una ricetta

Apri una merge request verso `master`. Ogni merge viene pubblicato su GitHub, e gli engine lo ricevono entro un giorno.

Come scrivere e testare una ricetta: [Scrivere una ricetta](../../CONTRIBUTING.md).

## Sul tuo engine

Esegui questi comandi sul server dell'engine.

| Comando | Cosa fa |
|:---|:---|
| `pae recipes:status` | Mostra da dove arrivano le ricette e cosa ha trovato l'ultimo download |
| `pae recipes:update` | Scarica subito le ricette, senza aspettare un giorno |
| `pae configure recipes` | Disattiva o attiva il download, oppure indirizza l'engine a un altro repository |

Il tuo assistente può controllare e cambiare le stesse impostazioni con gli strumenti MCP dell'engine.

## Parla con noi su Discord

[Discord](https://discord.gg/9twHWR7xGX) è il posto principale per raggiungere il team PanelAlpha. Fai una domanda su una ricetta, dicci quale app non va in deploy o mostraci una ricetta che hai scritto.

<br><div align="center">
<a href="https://discord.gg/9twHWR7xGX">
<img src="https://raw.githubusercontent.com/panelalpha/panelalpha-engine/main/docs/assets/discord-banner.png" alt="Parla con noi su Discord, il posto principale per raggiungere il team PanelAlpha" width="760">
</a>
</div><br>

Se preferisci un forum, usa [community.panelalpha.com](https://community.panelalpha.com/).

## Sicurezza

Una ricetta viene eseguita su ogni engine che la scarica. Segnala una vulnerabilità in privato, mai in una issue pubblica: [manage.panelalpha.com/contact](https://manage.panelalpha.com/contact).

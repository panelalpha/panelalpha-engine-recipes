<div align="center">

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="../assets/panelalpha-engine.svg"><img src="../assets/panelalpha-engine-light.svg" alt="PanelAlpha Engine" width="360"></picture></p>

<h1>Des recettes d'apps<br>pour PanelAlpha Engine.</h1>

<h3>
Des instructions prêtes à l'emploi pour 987 apps open source qui ont besoin de plus que leur code pour tourner.
</h3>

<h3>
<a href="#comment-ça-marche"><b>Comment ça marche</b></a> ·
<a href="#ajouter-ou-corriger-une-recette"><b>Ajouter une recette</b></a> ·
<a href="#parlez-nous-sur-discord"><b>Discord</b></a>
</h3>

<p>
<a href="../../README.md">English</a>
· <a href="README.pl.md">Polski</a>
· <a href="README.de.md">Deutsch</a>
· <a href="README.nl.md">Nederlands</a>
· <a href="README.es.md">Español</a>
· <b>Français</b>
· <a href="README.it.md">Italiano</a>
· <a href="README.pt-BR.md">Português</a>
· <a href="README.uk.md">Українська</a>
· <a href="README.ar.md">العربية</a>
· <a href="README.zh-CN.md">简体中文</a>
</p>

<p>
<a href="#trouver-une-recette"><img src="https://img.shields.io/badge/recipes-987-2f8f46" alt="987 recettes"></a>
<a href="https://github.com/panelalpha/panelalpha-engine"><img src="https://img.shields.io/badge/PanelAlpha_Engine-2.5.0+-E65E12" alt="Pour PanelAlpha Engine 2.5.0 ou une version ultérieure"></a>
<a href="https://discord.gg/9twHWR7xGX"><img src="https://img.shields.io/badge/Discord-join-5865F2?logo=discord&logoColor=white" alt="Rejoindre Discord"></a>
</p>

</div>

---

## Qu'est-ce que ce dépôt ?

[PanelAlpha Engine](https://github.com/panelalpha/panelalpha-engine) déploie seul la plupart des apps depuis Git. Certaines apps ont besoin de plus que ce que montre le code : une base de données à créer d'abord, un secret, un identifiant d'administrateur ou un fichier de configuration fixe.

Une **recette** s'en charge pour une app. Ce dépôt contient des recettes pour 987 apps open source, comme WordPress, n8n, Umami et listmonk. Quand vous déployez l'une d'elles, l'engine trouve sa recette et l'utilise. Vous n'avez rien à faire.

## Comment ça marche

Chaque engine télécharge ce dépôt une fois par jour. Une recette nouvelle ou corrigée arrive sur chaque engine en un jour, sans mise à jour de l'engine.

**Un déploiement n'attend jamais le téléchargement et n'échoue jamais à cause de lui.** Quand le téléchargement ne marche pas, l'engine garde les recettes qu'il a déjà.

### Quelle recette est utilisée

Pour chaque app, l'engine prend la première de cette liste qui existe :

1. Les instructions que le dépôt de l'app fournit, dans un dossier `.panelalpha/`.
2. Une recette que vous mettez sur votre propre engine.
3. La recette de ce dépôt.

## Trouver une recette

Chaque recette se trouve dans un dossier nommé d'après l'adresse du dépôt de l'app. La recette de `https://github.com/umami-software/umami` se trouve dans [`github.com/umami-software/umami/`](../../github.com/umami-software/umami/). Son `README.md` dit ce dont l'app a besoin et comment la recette le lui donne.

## Ajouter ou corriger une recette

Ouvrez une merge request vers `master`. Chaque merge est publié sur GitHub, et les engines le reçoivent en un jour.

Comment écrire et tester une recette : [Écrire une recette](../../CONTRIBUTING.md).

## Sur votre engine

Lancez ces commandes sur le serveur de l'engine.

| Commande | Ce qu'elle fait |
|:---|:---|
| `pae recipes:status` | Montre d'où viennent les recettes et ce qu'a trouvé le dernier téléchargement |
| `pae recipes:update` | Télécharge les recettes tout de suite, sans attendre un jour |
| `pae configure recipes` | Désactive ou active le téléchargement, ou pointe l'engine vers un autre dépôt |

Votre assistant peut vérifier et modifier les mêmes réglages avec les outils MCP de l'engine.

## Parlez-nous sur Discord

[Discord](https://discord.gg/9twHWR7xGX) est le principal endroit pour joindre l'équipe PanelAlpha. Posez une question sur une recette, dites-nous quelle app ne se déploie pas ou montrez-nous une recette que vous avez écrite.

<br><div align="center">
<a href="https://discord.gg/9twHWR7xGX">
<img src="https://raw.githubusercontent.com/panelalpha/panelalpha-engine/main/docs/assets/discord-banner.png" alt="Parlez-nous sur Discord, le principal endroit pour joindre l'équipe PanelAlpha" width="760">
</a>
</div><br>

Si vous préférez un forum, utilisez [community.panelalpha.com](https://community.panelalpha.com/).

## Sécurité

Une recette s'exécute sur chaque engine qui la télécharge. Signalez une vulnérabilité en privé, jamais dans une issue publique : [manage.panelalpha.com/contact](https://manage.panelalpha.com/contact).

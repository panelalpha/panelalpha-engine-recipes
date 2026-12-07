<div align="center">

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="../assets/panelalpha-engine.svg"><img src="../assets/panelalpha-engine-light.svg" alt="PanelAlpha Engine" width="360"></picture></p>

<h1>Recetas de apps<br>para PanelAlpha Engine.</h1>

<h3>
Instrucciones listas para 987 apps open source que necesitan algo más que su código para funcionar.
</h3>

<h3>
<a href="#cómo-funciona"><b>Cómo funciona</b></a> ·
<a href="#añade-o-corrige-una-receta"><b>Añadir una receta</b></a> ·
<a href="#habla-con-nosotros-en-discord"><b>Discord</b></a>
</h3>

<p>
<a href="../../README.md">English</a>
· <a href="README.pl.md">Polski</a>
· <a href="README.de.md">Deutsch</a>
· <a href="README.nl.md">Nederlands</a>
· <b>Español</b>
· <a href="README.fr.md">Français</a>
· <a href="README.it.md">Italiano</a>
· <a href="README.pt-BR.md">Português</a>
· <a href="README.uk.md">Українська</a>
· <a href="README.ar.md">العربية</a>
· <a href="README.zh-CN.md">简体中文</a>
</p>

<p>
<a href="#encuentra-una-receta"><img src="https://img.shields.io/badge/recipes-987-2f8f46" alt="987 recetas"></a>
<a href="https://github.com/panelalpha/panelalpha-engine"><img src="https://img.shields.io/badge/PanelAlpha_Engine-2.5.0+-E65E12" alt="Para PanelAlpha Engine 2.5.0 o posterior"></a>
<a href="https://discord.gg/9twHWR7xGX"><img src="https://img.shields.io/badge/Discord-join-5865F2?logo=discord&logoColor=white" alt="Unirse a Discord"></a>
</p>

</div>

---

## ¿Qué es este repositorio?

[PanelAlpha Engine](https://github.com/panelalpha/panelalpha-engine) despliega por sí solo la mayoría de las apps desde Git. Algunas apps necesitan más de lo que muestra el código: una base de datos preparada antes, un secreto, un login de administrador o un archivo de configuración fijo.

Una **receta** cubre eso para una app. Este repositorio tiene recetas para 987 apps open source, como WordPress, n8n, Umami y listmonk. Cuando despliegas una de ellas, el engine encuentra su receta y la usa. No tienes que hacer nada.

## Cómo funciona

Cada engine descarga este repositorio una vez al día. Una receta nueva o corregida llega a cada engine en un día, sin actualizar el engine.

**Un despliegue nunca espera a la descarga y nunca falla por ella.** Cuando la descarga no funciona, el engine conserva las recetas que ya tiene.

### Qué receta se usa

Para cada app, el engine toma la primera de estas que exista:

1. Instrucciones que el propio repositorio de la app incluye, en una carpeta `.panelalpha/`.
2. Una receta que pones en tu propio engine.
3. La receta de este repositorio.

## Encuentra una receta

Cada receta está en una carpeta con el nombre de la dirección del repositorio de la app. La receta de `https://github.com/umami-software/umami` está en [`github.com/umami-software/umami/`](../../github.com/umami-software/umami/). Su `README.md` dice qué necesita la app y cómo se lo da la receta.

## Añade o corrige una receta

Abre un merge request hacia `master`. Cada merge se publica en GitHub y los engines lo reciben en un día.

Cómo escribir y probar una receta: [Escribir una receta](../../CONTRIBUTING.md).

## En tu engine

Ejecuta esto en el servidor del engine.

| Comando | Qué hace |
|:---|:---|
| `pae recipes:status` | Muestra de dónde vienen las recetas y qué encontró la última descarga |
| `pae recipes:update` | Descarga las recetas ahora, sin esperar un día |
| `pae configure recipes` | Apaga o enciende la descarga, o apunta el engine a otro repositorio |

Tu asistente puede revisar y cambiar los mismos ajustes con las herramientas MCP del engine.

## Habla con nosotros en Discord

[Discord](https://discord.gg/9twHWR7xGX) es el lugar principal para hablar con el equipo de PanelAlpha. Pregunta por una receta, cuéntanos qué app no se despliega o enséñanos una receta que hayas escrito.

<br><div align="center">
<a href="https://discord.gg/9twHWR7xGX">
<img src="https://raw.githubusercontent.com/panelalpha/panelalpha-engine/main/docs/assets/discord-banner.png" alt="Habla con nosotros en Discord, el lugar principal para hablar con el equipo de PanelAlpha" width="760">
</a>
</div><br>

Si prefieres un foro, usa [community.panelalpha.com](https://community.panelalpha.com/).

## Seguridad

Una receta se ejecuta en cada engine que la descarga. Informa de una vulnerabilidad en privado, nunca en un issue público: [manage.panelalpha.com/contact](https://manage.panelalpha.com/contact).

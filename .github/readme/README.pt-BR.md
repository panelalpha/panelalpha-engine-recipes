<div align="center">

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="../assets/panelalpha-engine.svg"><img src="../assets/panelalpha-engine-light.svg" alt="PanelAlpha Engine" width="360"></picture></p>

<h1>Receitas de apps<br>para o PanelAlpha Engine.</h1>

<h3>
Instruções prontas para 987 apps de código aberto que precisam de mais do que o código para rodar.
</h3>

<h3>
<a href="#como-funciona"><b>Como funciona</b></a> ·
<a href="#adicione-ou-corrija-uma-receita"><b>Adicione uma receita</b></a> ·
<a href="#fale-conosco-no-discord"><b>Discord</b></a>
</h3>

<p>
<a href="../../README.md">English</a>
· <a href="README.pl.md">Polski</a>
· <a href="README.de.md">Deutsch</a>
· <a href="README.nl.md">Nederlands</a>
· <a href="README.es.md">Español</a>
· <a href="README.fr.md">Français</a>
· <a href="README.it.md">Italiano</a>
· <b>Português</b>
· <a href="README.uk.md">Українська</a>
· <a href="README.ar.md">العربية</a>
· <a href="README.zh-CN.md">简体中文</a>
</p>

<p>
<a href="#encontre-uma-receita"><img src="https://img.shields.io/badge/recipes-987-2f8f46" alt="987 receitas"></a>
<a href="https://github.com/panelalpha/panelalpha-engine"><img src="https://img.shields.io/badge/PanelAlpha_Engine-2.5.0+-E65E12" alt="Para o PanelAlpha Engine 2.5.0 ou posterior"></a>
<a href="https://discord.gg/9twHWR7xGX"><img src="https://img.shields.io/badge/Discord-join-5865F2?logo=discord&logoColor=white" alt="Entrar no Discord"></a>
</p>

</div>

---

## O que é este repositório?

O [PanelAlpha Engine](https://github.com/panelalpha/panelalpha-engine) faz sozinho o deploy da maioria dos apps a partir do Git. Alguns apps precisam de mais do que o código mostra: um banco de dados criado antes, um segredo, um login de administrador ou um arquivo de configuração fixo.

Uma **receita** cuida disso para um app. Este repositório tem receitas para 987 apps de código aberto, como WordPress, n8n, Umami e listmonk. Quando você faz o deploy de um deles, o engine encontra a receita e a usa. Você não precisa fazer nada.

## Como funciona

Cada engine baixa este repositório uma vez por dia. Uma receita nova ou corrigida chega a todos os engines em até um dia, sem atualizar o engine.

**Um deploy nunca espera o download e nunca falha por causa dele.** Quando o download não funciona, o engine mantém as receitas que já tem.

### Qual receita é usada

Para cada app, o engine pega a primeira da lista que existir:

1. As instruções que o repositório do app traz, em uma pasta `.panelalpha/`.
2. Uma receita que você coloca no seu próprio engine.
3. A receita deste repositório.

## Encontre uma receita

Cada receita fica em uma pasta com o nome do endereço do repositório do app. A receita de `https://github.com/umami-software/umami` está em [`github.com/umami-software/umami/`](../../github.com/umami-software/umami/). O `README.md` dela diz o que o app precisa e como a receita dá isso a ele.

## Adicione ou corrija uma receita

Abra uma merge request para `master`. Cada merge é publicado no GitHub, e os engines o recebem em até um dia.

Como escrever e testar uma receita: [Escrevendo uma receita](../../CONTRIBUTING.md).

## No seu engine

Execute estes comandos no servidor do engine.

| Comando | O que faz |
|:---|:---|
| `pae recipes:status` | Mostra de onde vêm as receitas e o que o último download encontrou |
| `pae recipes:update` | Baixa as receitas agora, sem esperar um dia |
| `pae configure recipes` | Desliga ou liga o download, ou aponta o engine para outro repositório |

Seu assistente pode verificar e mudar essas mesmas configurações pelas ferramentas MCP do engine.

## Fale conosco no Discord

O [Discord](https://discord.gg/9twHWR7xGX) é o principal lugar para falar com a equipe do PanelAlpha. Faça uma pergunta sobre uma receita, conte qual app não faz o deploy ou mostre uma receita que você escreveu.

<br><div align="center">
<a href="https://discord.gg/9twHWR7xGX">
<img src="https://raw.githubusercontent.com/panelalpha/panelalpha-engine/main/docs/assets/discord-banner.png" alt="Fale conosco no Discord, o principal lugar para falar com a equipe do PanelAlpha" width="760">
</a>
</div><br>

Se você prefere um fórum, use [community.panelalpha.com](https://community.panelalpha.com/).

## Segurança

Uma receita roda em cada engine que a baixa. Relate uma vulnerabilidade em privado, nunca em uma issue pública: [manage.panelalpha.com/contact](https://manage.panelalpha.com/contact).

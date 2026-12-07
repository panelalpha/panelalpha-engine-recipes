<div align="center">

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="../assets/panelalpha-engine.svg"><img src="../assets/panelalpha-engine-light.svg" alt="PanelAlpha Engine" width="360"></picture></p>

<h1>应用配方<br>适用于 PanelAlpha Engine。</h1>

<h3>
为 987 个开源应用准备的现成说明，这些应用运行时需要的不只是它们的代码。
</h3>

<h3>
<a href="#工作方式"><b>工作方式</b></a> ·
<a href="#添加或修复配方"><b>添加配方</b></a> ·
<a href="#在-discord-上找我们"><b>Discord</b></a>
</h3>

<p>
<a href="../../README.md">English</a>
· <a href="README.pl.md">Polski</a>
· <a href="README.de.md">Deutsch</a>
· <a href="README.nl.md">Nederlands</a>
· <a href="README.es.md">Español</a>
· <a href="README.fr.md">Français</a>
· <a href="README.it.md">Italiano</a>
· <a href="README.pt-BR.md">Português</a>
· <a href="README.uk.md">Українська</a>
· <a href="README.ar.md">العربية</a>
· <b>简体中文</b>
</p>

<p>
<a href="#查找配方"><img src="https://img.shields.io/badge/recipes-987-2f8f46" alt="987 个配方"></a>
<a href="https://github.com/panelalpha/panelalpha-engine"><img src="https://img.shields.io/badge/PanelAlpha_Engine-2.5.0+-E65E12" alt="适用于 PanelAlpha Engine 2.5.0 或更高版本"></a>
<a href="https://discord.gg/9twHWR7xGX"><img src="https://img.shields.io/badge/Discord-join-5865F2?logo=discord&logoColor=white" alt="加入 Discord"></a>
</p>

</div>

---

## 这个仓库是什么？

[PanelAlpha Engine](https://github.com/panelalpha/panelalpha-engine) 可以自行从 Git 部署大多数应用。有些应用需要的比代码里看到的更多：要先建好的数据库、密钥、管理员登录信息，或固定的配置文件。

**配方**为一个应用提供这些内容。这个仓库收录了 987 个开源应用的配方，例如 WordPress、n8n、Umami 和 listmonk。当你部署其中一个应用时，引擎会找到它的配方并使用。你不需要做任何事。

## 工作方式

每个引擎每天下载一次这个仓库。新增或修复的配方会在一天内到达每个引擎，不需要更新引擎。

**部署从不等待下载，也不会因为下载而失败。** 下载不成功时，引擎会保留它已有的配方。

### 使用哪个配方

对每个应用，引擎会按下面的顺序，取第一个存在的：

1. 应用自己的仓库在 `.panelalpha/` 文件夹里提供的说明。
2. 你放在自己引擎上的配方。
3. 这个仓库里的配方。

## 查找配方

每个配方都放在一个文件夹里，文件夹以应用仓库的地址命名。`https://github.com/umami-software/umami` 的配方在 [`github.com/umami-software/umami/`](../../github.com/umami-software/umami/) 里。其中的 `README.md` 会说明应用需要什么，以及配方如何提供。

## 添加或修复配方

向 `master` 提交 merge request。每次合并都会发布到 GitHub，引擎会在一天内获取。

如何编写和测试配方：[编写配方](../../CONTRIBUTING.md)。

## 在你的引擎上

在引擎所在的服务器上运行这些命令。

| 命令 | 作用 |
|:---|:---|
| `pae recipes:status` | 显示配方的来源，以及最近一次下载的结果 |
| `pae recipes:update` | 立即下载配方，不用等一天 |
| `pae configure recipes` | 关闭或开启下载，或让引擎使用另一个仓库 |

你的助手可以通过引擎的 MCP 工具查看并修改同样的设置。

## 在 Discord 上找我们

[Discord](https://discord.gg/9twHWR7xGX) 是联系 PanelAlpha 团队的主要地方。你可以询问某个配方，告诉我们哪个应用部署不了，或者给我们看你写的配方。

<br><div align="center">
<a href="https://discord.gg/9twHWR7xGX">
<img src="https://raw.githubusercontent.com/panelalpha/panelalpha-engine/main/docs/assets/discord-banner.png" alt="在 Discord 上找我们，这是联系 PanelAlpha 团队的主要地方" width="760">
</a>
</div><br>

如果你更喜欢论坛，请使用 [community.panelalpha.com](https://community.panelalpha.com/)。

## 安全

配方会在每个下载它的引擎上运行。请私下报告漏洞，不要发在公开的 issue 里：[manage.panelalpha.com/contact](https://manage.panelalpha.com/contact)。

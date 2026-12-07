<div align="center">

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="../assets/panelalpha-engine.svg"><img src="../assets/panelalpha-engine-light.svg" alt="PanelAlpha Engine" width="360"></picture></p>

<h1>Рецепти застосунків<br>для PanelAlpha Engine.</h1>

<h3>
Готові інструкції для 987 застосунків з відкритим кодом, яким для роботи потрібно більше, ніж їхній код.
</h3>

<h3>
<a href="#як-це-працює"><b>Як це працює</b></a> ·
<a href="#додайте-або-виправте-рецепт"><b>Додати рецепт</b></a> ·
<a href="#поговоріть-з-нами-в-discord"><b>Discord</b></a>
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
· <b>Українська</b>
· <a href="README.ar.md">العربية</a>
· <a href="README.zh-CN.md">简体中文</a>
</p>

<p>
<a href="#знайдіть-рецепт"><img src="https://img.shields.io/badge/recipes-987-2f8f46" alt="987 рецептів"></a>
<a href="https://github.com/panelalpha/panelalpha-engine"><img src="https://img.shields.io/badge/PanelAlpha_Engine-2.5.0+-E65E12" alt="Для PanelAlpha Engine 2.5.0 або новішого"></a>
<a href="https://discord.gg/9twHWR7xGX"><img src="https://img.shields.io/badge/Discord-join-5865F2?logo=discord&logoColor=white" alt="Приєднатися до Discord"></a>
</p>

</div>

---

## Що це за репозиторій?

[PanelAlpha Engine](https://github.com/panelalpha/panelalpha-engine) сам розгортає більшість застосунків із Git. Деяким застосункам потрібно більше, ніж видно з коду: спочатку створена база даних, секрет, логін адміністратора або фіксований файл налаштувань.

**Рецепт** дає все це для одного застосунку. У цьому репозиторії зібрано рецепти для 987 застосунків з відкритим кодом, таких як WordPress, n8n, Umami і listmonk. Коли ви розгортаєте один із них, engine знаходить його рецепт і користується ним. Вам нічого робити не потрібно.

## Як це працює

Кожен engine завантажує цей репозиторій раз на добу. Новий або виправлений рецепт потрапляє до кожного engine протягом доби, без оновлення engine.

**Розгортання ніколи не чекає на завантаження і ніколи не падає через нього.** Якщо завантаження не вдалося, engine залишає рецепти, які вже має.

### Який рецепт використовується

Для кожного застосунку engine бере перше з цього, що існує:

1. Інструкції, які постачає сам репозиторій застосунку, у папці `.panelalpha/`.
2. Рецепт, який ви поклали на власний engine.
3. Рецепт із цього репозиторію.

## Знайдіть рецепт

Кожен рецепт лежить у папці, названій за адресою репозиторію застосунку. Рецепт для `https://github.com/umami-software/umami` лежить у [`github.com/umami-software/umami/`](../../github.com/umami-software/umami/). Його `README.md` каже, що потрібно застосунку і як рецепт це забезпечує.

## Додайте або виправте рецепт

Відкрийте merge request у `master`. Кожне злиття публікується на GitHub, а engine отримують його протягом доби.

Як написати і перевірити рецепт: [Як написати рецепт](../../CONTRIBUTING.md).

## На вашому engine

Виконуйте це на сервері з engine.

| Команда | Що робить |
|:---|:---|
| `pae recipes:status` | Показує, звідки беруться рецепти і що знайшло останнє завантаження |
| `pae recipes:update` | Завантажує рецепти зараз, не чекаючи доби |
| `pae configure recipes` | Вимикає або вмикає завантаження, або вказує engine інший репозиторій |

Ваш асистент може перевіряти й змінювати ті самі налаштування через MCP-інструменти engine.

## Поговоріть з нами в Discord

[Discord](https://discord.gg/9twHWR7xGX) це основне місце, де можна зв'язатися з командою PanelAlpha. Запитайте про рецепт, розкажіть, який застосунок не розгортається, або покажіть рецепт, який ви написали.

<br><div align="center">
<a href="https://discord.gg/9twHWR7xGX">
<img src="https://raw.githubusercontent.com/panelalpha/panelalpha-engine/main/docs/assets/discord-banner.png" alt="Поговоріть з нами в Discord, основному місці зв'язку з командою PanelAlpha" width="760">
</a>
</div><br>

Якщо ви віддаєте перевагу форуму, скористайтеся [community.panelalpha.com](https://community.panelalpha.com/).

## Безпека

Рецепт запускається на кожному engine, який його завантажує. Повідомляйте про вразливість приватно, ніколи в публічному issue: [manage.panelalpha.com/contact](https://manage.panelalpha.com/contact).

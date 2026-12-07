<div align="center">

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="../assets/panelalpha-engine.svg"><img src="../assets/panelalpha-engine-light.svg" alt="PanelAlpha Engine" width="360"></picture></p>

<h1>Przepisy do aplikacji<br>dla PanelAlpha Engine.</h1>

<h3>
Gotowe instrukcje dla 987 aplikacji open source, które do uruchomienia potrzebują czegoś więcej niż samego kodu.
</h3>

<h3>
<a href="#jak-to-działa"><b>Jak to działa</b></a> ·
<a href="#dodaj-lub-popraw-przepis"><b>Dodaj przepis</b></a> ·
<a href="#porozmawiaj-z-nami-na-discordzie"><b>Discord</b></a>
</h3>

<p>
<a href="../../README.md">English</a>
· <b>Polski</b>
· <a href="README.de.md">Deutsch</a>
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
<a href="#znajdź-przepis"><img src="https://img.shields.io/badge/recipes-987-2f8f46" alt="987 przepisów"></a>
<a href="https://github.com/panelalpha/panelalpha-engine"><img src="https://img.shields.io/badge/PanelAlpha_Engine-2.5.0+-E65E12" alt="Dla PanelAlpha Engine 2.5.0 lub nowszego"></a>
<a href="https://discord.gg/9twHWR7xGX"><img src="https://img.shields.io/badge/Discord-join-5865F2?logo=discord&logoColor=white" alt="Dołącz do Discorda"></a>
</p>

</div>

---

## Czym jest to repozytorium?

[PanelAlpha Engine](https://github.com/panelalpha/panelalpha-engine) sam wdraża większość aplikacji z Gita. Niektóre aplikacje potrzebują więcej, niż widać w kodzie: wcześniej przygotowanej bazy danych, sekretu, loginu administratora albo gotowego pliku konfiguracji.

**Przepis** załatwia to dla jednej aplikacji. To repozytorium zawiera przepisy dla 987 aplikacji open source, takich jak WordPress, n8n, Umami i listmonk. Gdy wdrażasz jedną z nich, silnik znajduje jej przepis i go używa. Nie musisz nic robić.

## Jak to działa

Każdy silnik pobiera to repozytorium raz na dobę. Nowy lub poprawiony przepis trafia do każdego silnika w ciągu doby, bez aktualizacji silnika.

**Wdrożenie nigdy nie czeka na pobranie i nigdy nie kończy się przez nie błędem.** Gdy pobieranie nie działa, silnik zostaje przy przepisach, które już ma.

### Który przepis jest używany

Dla każdej aplikacji silnik bierze pierwszą z tych rzeczy, która istnieje:

1. Instrukcje z repozytorium samej aplikacji, w folderze `.panelalpha/`.
2. Przepis, który dodasz na własnym silniku.
3. Przepis z tego repozytorium.

## Znajdź przepis

Każdy przepis leży w folderze nazwanym od adresu repozytorium aplikacji. Przepis dla `https://github.com/umami-software/umami` jest w [`github.com/umami-software/umami/`](../../github.com/umami-software/umami/). Jego `README.md` opisuje, czego aplikacja potrzebuje i jak przepis jej to daje.

## Dodaj lub popraw przepis

Otwórz merge request do `master`. Każdy merge jest publikowany na GitHubie, a silniki dostają go w ciągu doby.

Jak napisać i przetestować przepis: [Pisanie przepisu](../../CONTRIBUTING.md).

## Na Twoim silniku

Uruchom to na serwerze z silnikiem.

| Polecenie | Co robi |
|:---|:---|
| `pae recipes:status` | Pokazuje, skąd pochodzą przepisy i co znalazło ostatnie pobieranie |
| `pae recipes:update` | Pobiera przepisy teraz, bez czekania na dobę |
| `pae configure recipes` | Wyłącza lub włącza pobieranie albo wskazuje silnikowi inne repozytorium |

Twój asystent może sprawdzić i zmienić te same ustawienia przez narzędzia MCP silnika.

## Porozmawiaj z nami na Discordzie

[Discord](https://discord.gg/9twHWR7xGX) to główne miejsce kontaktu z zespołem PanelAlpha. Zapytaj o przepis, napisz nam, która aplikacja się nie wdraża, albo pokaż swój przepis.

<br><div align="center">
<a href="https://discord.gg/9twHWR7xGX">
<img src="https://raw.githubusercontent.com/panelalpha/panelalpha-engine/main/docs/assets/discord-banner.png" alt="Porozmawiaj z nami na Discordzie, głównym miejscu kontaktu z zespołem PanelAlpha" width="760">
</a>
</div><br>

Jeśli wolisz forum, użyj [community.panelalpha.com](https://community.panelalpha.com/).

## Bezpieczeństwo

Przepis działa na każdym silniku, który go pobierze. Lukę w zabezpieczeniach zgłoś prywatnie, nigdy w publicznym zgłoszeniu: [manage.panelalpha.com/contact](https://manage.panelalpha.com/contact).

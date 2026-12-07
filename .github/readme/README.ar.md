<div align="center" dir="rtl">

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="../assets/panelalpha-engine.svg"><img src="../assets/panelalpha-engine-light.svg" alt="PanelAlpha Engine" width="360"></picture></p>

<h1>وصفات التطبيقات<br>لـ PanelAlpha Engine.</h1>

<h3>
تعليمات جاهزة لـ 987 تطبيقاً مفتوح المصدر تحتاج إلى أكثر من شيفرتها كي تعمل.
</h3>

<h3>
<a href="#كيف-يعمل"><b>كيف يعمل</b></a> ·
<a href="#أضف-وصفة-أو-أصلحها"><b>أضف وصفة</b></a> ·
<a href="#تحدث-معنا-على-discord"><b>Discord</b></a>
</h3>

<p dir="ltr">
<a href="../../README.md">English</a>
· <a href="README.pl.md">Polski</a>
· <a href="README.de.md">Deutsch</a>
· <a href="README.nl.md">Nederlands</a>
· <a href="README.es.md">Español</a>
· <a href="README.fr.md">Français</a>
· <a href="README.it.md">Italiano</a>
· <a href="README.pt-BR.md">Português</a>
· <a href="README.uk.md">Українська</a>
· <b>العربية</b>
· <a href="README.zh-CN.md">简体中文</a>
</p>

<p>
<a href="#ابحث-عن-وصفة"><img src="https://img.shields.io/badge/recipes-987-2f8f46" alt="987 وصفة"></a>
<a href="https://github.com/panelalpha/panelalpha-engine"><img src="https://img.shields.io/badge/PanelAlpha_Engine-2.5.0+-E65E12" alt="لـ PanelAlpha Engine 2.5.0 أو أحدث"></a>
<a href="https://discord.gg/9twHWR7xGX"><img src="https://img.shields.io/badge/Discord-join-5865F2?logo=discord&logoColor=white" alt="انضم إلى Discord"></a>
</p>

---

## ما هذا المستودع؟

يقوم [PanelAlpha Engine](https://github.com/panelalpha/panelalpha-engine) بنشر معظم التطبيقات من Git بنفسه. بعض التطبيقات تحتاج إلى أكثر مما تُظهره الشيفرة: قاعدة بيانات تُجهَّز أولاً، أو سر، أو بيانات دخول للمدير، أو ملف إعداد ثابت.

**الوصفة** تغطي ذلك لتطبيق واحد. يضم هذا المستودع وصفات لـ 987 تطبيقاً مفتوح المصدر، مثل WordPress وn8n وUmami وlistmonk. عندما تنشر أحد هذه التطبيقات، يجد المحرك وصفته ويستخدمها. ليس عليك فعل أي شيء.

## كيف يعمل

يحمّل كل محرك هذا المستودع مرة في اليوم. تصل الوصفة الجديدة أو المصلَّحة إلى كل محرك خلال يوم، دون تحديث للمحرك.

**النشر لا ينتظر التحميل ولا يفشل بسببه أبداً.** عندما لا ينجح التحميل، يحتفظ المحرك بالوصفات التي لديه.

### أي وصفة تستخدم

لكل تطبيق، يأخذ المحرك أول ما يوجد من هذه:

1. التعليمات التي يوفرها مستودع التطبيق نفسه، في مجلد `.panelalpha/`.
2. وصفة وضعتها على المحرك الخاص بك.
3. الوصفة من هذا المستودع.

## ابحث عن وصفة

كل وصفة توجد في مجلد يحمل اسم عنوان مستودع التطبيق. وصفة `https://github.com/umami-software/umami` موجودة في [`github.com/umami-software/umami/`](../../github.com/umami-software/umami/). يوضح ملف `README.md` فيها ما يحتاجه التطبيق وكيف تلبّي الوصفة ذلك.

## أضف وصفة أو أصلحها

افتح merge request إلى `master`. يُنشر كل دمج على GitHub، وتحصل عليه المحركات خلال يوم.

كيف تكتب وصفة وتختبرها: [كتابة وصفة](../../CONTRIBUTING.md).

## على المحرك الخاص بك

نفّذ هذه الأوامر على خادم المحرك.

| الأمر | ماذا يفعل |
|:---|:---|
| `pae recipes:status` | يعرض مصدر الوصفات وما وجده آخر تحميل |
| `pae recipes:update` | يحمّل الوصفات الآن، دون انتظار يوم |
| `pae configure recipes` | يوقف التحميل أو يشغّله، أو يوجّه المحرك إلى مستودع آخر |

يستطيع مساعدك فحص الإعدادات نفسها وتغييرها عبر أدوات MCP الخاصة بالمحرك.

## تحدث معنا على Discord

[Discord](https://discord.gg/9twHWR7xGX) هو المكان الأساسي للتواصل مع فريق PanelAlpha. اسأل عن وصفة، أو أخبرنا أي تطبيق لا يُنشر، أو أرنا وصفة كتبتها.

<br><div align="center">
<a href="https://discord.gg/9twHWR7xGX">
<img src="https://raw.githubusercontent.com/panelalpha/panelalpha-engine/main/docs/assets/discord-banner.png" alt="تحدث معنا على Discord، المكان الأساسي للتواصل مع فريق PanelAlpha" width="760">
</a>
</div><br>

إذا كنت تفضّل منتدى، فاستخدم [community.panelalpha.com](https://community.panelalpha.com/).

## الأمان

تعمل الوصفة على كل محرك يحمّلها. أبلغ عن أي ثغرة بشكل خاص، وليس أبداً في بلاغ عام: [manage.panelalpha.com/contact](https://manage.panelalpha.com/contact).

</div>

# Landing screenshot slots

`index.html` ships with four clearly marked placeholder slots (dashed
phone-shaped boxes labelled «لقطة شاشة حقيقية قريبًا»). They are **not**
screenshots and must be replaced before the landing is presented as final.

Before publishing:

1. Run the release build on a real device (or emulator, disclosed as such)
   with a real Google Books API key so covers/data are real.
2. Capture, in order: الرئيسية (Home), البحث (Search), تفاصيل الكتاب
   (Book Details), رفّي (My Shelf). Arabic UI first; add English shots only
   if the gallery stays uncluttered.
3. Save them under `docs/screenshots/` (e.g. `01-home.png`) and replace each
   `<figure class="shot">…</figure>` with a real `<img>` in a phone frame,
   keeping a caption per shot. Never use stock/generated/CSS-drawn UI.
4. Fill the app-info size from the measured, device-verified release APK,
   set the update date to the actual release date, and only then replace
   the “Coming soon” buttons with the official public download link
   (GitHub Release or store). Never publish private tester links.
5. Re-check no horizontal scroll at 320/360/390/402 px widths
   (`document.documentElement.scrollWidth === innerWidth`).

Publishing (owner): GitHub repo → Settings → Pages → deploy from branch
`master`, folder `/docs`.

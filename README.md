# MSB Medical Diagnostics — website

A fast, dependency-free website for **MSB Medical Diagnostics**, a medical diagnostic laboratory at 17, Seed Mall Plaza, Radio Estate, Ozuoba, Rivers State, Nigeria.

Built with plain HTML, CSS and JavaScript. There is no framework, no build step, no database and no npm install: the files in this folder are the website.

---

## 1. What is included

| Page | File | Purpose |
| --- | --- | --- |
| Home | `index.html` | Hero, introduction, featured tests, why MSB, home collection, how booking works, hours, payment, FAQs, contact |
| About | `about.html` | Who we are, at-a-glance facts, mission and vision, values, our story and commitment |
| Our tests | `services.html` | Searchable, filterable catalogue of all listed tests |
| Home collection | `home-collection.html` | How home sample collection works, what is confirmed by the lab, FAQs |
| Contact | `contact.html` | Address, phone, WhatsApp, opening hours, map links |
| Privacy policy | `privacy.html` | Plain-language policy, marked for review before publication |
| Terms & conditions | `terms.html` | Plain-language terms, marked for review before publication |
| Not found | `404.html` | Friendly fallback page, excluded from search engines |

Supporting files:

```
assets/
  css/      base.css, components.css, sections.css, chrome.css, responsive.css
  js/       config.js (all business data), main.js (all behaviour)
  img/      logo.svg, logo-light.svg, og-image.png,
            icon-192.png, icon-512.png, apple-touch-icon.png,
            photos/
              people/    hero photo plus portraits (doctors, laboratory
                         scientists, home visit)
              services/  one photo per listed test (800x500)
tools/
  serve.ps1          local preview server (Windows PowerShell)
  build-pages.ps1    rebuilds interior pages from index.html + fragments,
                     and regenerates JSON-LD, sitemap.xml and robots.txt
                     from assets/js/config.js and the FAQ markup
  make-og-image.ps1  regenerates the 1200x630 social sharing image
  make-icons.ps1     regenerates the PNG app icons
  fragments/         page bodies used by build-pages.ps1
robots.txt
sitemap.xml
site.webmanifest
package.json           project metadata only; the site does not need Node.js
```

### Design and content rules used

- **Palette:** navy `#123B63`, teal `#18A7B5`, ice `#EAF5F8`, white, slate `#263746`. All colours are CSS variables in `assets/css/base.css`.
- **WhatsApp first:** every enquiry button opens WhatsApp with a short, pre-written message. Buttons also work without JavaScript as plain `wa.me` links.
- **No data collection:** no patient accounts, no forms, no medical questionnaires, no online payments, no analytics, no cookies.
- **Verified details only:** no prices, turnaround times, accreditation claims, staff names, coverage areas or invented service promises. Anything not supplied by the laboratory is either omitted or shown in a block marked “pending confirmation”.
- **Photographs are stock images.** The hero, people and test photos are free-to-use stock images (sourced from Pexels), used for warmth and context. Never present stock or generated images as photographs of the real laboratory, its staff or its patients; replace them with the laboratory’s own verified photographs when supplied (section 7).

---

## 2. Run it locally

The site works by double-clicking `index.html`, but a local server is better because it mirrors how hosting behaves.

### Option A — included Windows preview server

```powershell
powershell -ExecutionPolicy Bypass -File tools/serve.ps1
```

Then open <http://localhost:8080>. Press `Ctrl+C` to stop. Use a different port if needed:

```powershell
powershell -ExecutionPolicy Bypass -File tools/serve.ps1 -Port 8090
```

Unknown paths on this preview server return `404.html` with a 404 status, so you can test the error page at <http://localhost:8080/not-a-real-page>.

### Option B — VS Code Live Server

Open the folder in VS Code, install the **Live Server** extension, right-click `index.html` and choose **Open with Live Server**.

### Option C — any static server

Python (`python -m http.server 8080`), PHP (`php -S localhost:8080`), Node (`npx serve`) and similar all work. There is nothing to compile.

> The site loads Google Fonts from the internet. Offline, it falls back to system fonts and remains fully usable.

---

## 3. Before publishing: replace the domain

The placeholder domain `https://msbmedicaldiagnostics.com` is used for canonical URLs, Open Graph/Twitter tags, JSON-LD, `sitemap.xml` and `robots.txt`. All of it is generated from one value:

1. Open `assets/js/config.js` and set `site.url` to the live domain (no trailing slash).
2. Run the builder from the project folder:

```powershell
powershell -ExecutionPolicy Bypass -File tools\build-pages.ps1
```

The builder rewrites the canonical, Open Graph, Twitter and structured-data URLs on every page, regenerates `sitemap.xml` and `robots.txt` from `site.url`, and rebuilds the interior pages from `index.html` plus `tools/fragments/*.html`. `site.webmanifest` uses relative paths and needs no change.

If the site is served from a subfolder rather than a domain root (for example `https://example.com/msb/`), add that subfolder to the canonical/OG paths and sitemap entries manually after building. A custom domain at the root needs no extra change.

Editing the generated `.html` files directly is fine for content tweaks, but the builder overwrites `about.html`, `services.html`, `home-collection.html`, `contact.html`, `privacy.html`, `terms.html` and `404.html` (and the shared `<head>` of all pages) the next time it runs. Make lasting changes in `index.html`, `tools/fragments/*.html` or `tools/build-pages.ps1` (titles/descriptions live in its `$pages` table), then rebuild. The shared header/footer/head is duplicated on each page by design, so the site works with JavaScript disabled and remains crawlable.

---

## 4. Deployment

The site is fully static, so any static host works.

**Netlify (no account setup needed to try):** drag the whole folder onto <https://app.netlify.com/drop>. Add the custom domain in Site settings → Domain management.

**Vercel:** import the folder as a project; framework preset **Other**, no build command, output directory `.`.

**GitHub Pages:** push the folder to a repository, then Settings → Pages → deploy from the branch root.

**cPanel / shared hosting:** upload the contents of this folder to `public_html` (not the folder itself). Keep `index.html` at the root.

**After deployment:**

- Visit every page and confirm the domain in canonical/OG tags matches the live URL.
- Submit `sitemap.xml` in Google Search Console.
- Check `robots.txt` loads at `/robots.txt`.
- Test one WhatsApp link on a real phone.
- Replace the `404.html` handling in your host settings if it does not serve it automatically (Netlify does; on cPanel add an `ErrorDocument 404 /404.html` rule).

**Google visibility after launch (outside the code):**

- Verify the live domain in Google Search Console (DNS or HTML-file verification), then submit `https://<live-domain>/sitemap.xml` and request indexing for the homepage.
- Create or claim a Google Business Profile for MSB Medical Diagnostics using the same name, address, phone number and opening hours as `config.js`. Only claim profiles the laboratory owns.
- Validate the deployed pages with Google's Rich Results Test and the Schema Markup Validator.
- The site claims no ratings, prices, accreditations or social profiles. Do not add those to structured data unless the laboratory confirms them and they are visible on the page.

---

## 5. Update business information

Almost everything lives in **`assets/js/config.js`**:

| What | Where |
| --- | --- |
| Name, tagline, domain, logo paths | `site` |
| Phone, WhatsApp number, address, map query, social flags | `contact` |
| Opening hours (24h values + display labels) | `hours`, `hoursSummary` |
| Test catalogue and categories | `categories`, `services` |
| Pre-filled WhatsApp messages | `messages` |
| Section flags | `content` |

### Phone and address: two places, on purpose

JavaScript replaces any element marked `data-phone`, `data-tel`, `data-address` or `data-address-short` with the values from `config.js`. This keeps the live page consistent. However, each page also contains **plain HTML fallbacks** (so links work without JavaScript), and search engines read those. When the phone number or address changes, update:

- `assets/js/config.js` (`contact.*`, `hours` and the `showPaymentSection` flag)
- every visible `.html` file or fragment - search for `+2347056812499`, `+234 705 681 2499`, `Seed Mall Plaza`, `Radio Estate` and `Ozuoba`
- the page titles/descriptions in `tools/build-pages.ps1` if they mention the address or phone
- run `tools/build-pages.ps1` so the JSON-LD (name, tagline, NAP, hours, test list), `sitemap.xml` and `robots.txt` pick up the change
- `site.webmanifest` (description) and `tools/make-og-image.ps1` (address/phone printed on the social image)

### Opening hours

Edit the `hours` array. Times use 24-hour `HH:MM` strings; `label` is what visitors see. The “Open now / Closed” badge is calculated in `Africa/Lagos` time and refreshes every minute. Set `open` and `close` to `null` for a closed day.

### Social links

Social profiles are intentionally absent because none were supplied. To add them, insert ordinary links into the footer (and the contact page if useful), then update `config.js`: set `contact.social` entries and `showSocial: true`. The JavaScript does not create social buttons on its own, so the markup you add is the source of truth.

---

## 6. Add or edit a test

Open `assets/js/config.js` and add an object to `services`:

```js
{
  id: "thyroid-profile",              // unique, lowercase, hyphenated
  name: "Thyroid Profile",            // shown on the test card
  category: "hormones",               // must match a category id
  icon: "gauge",                      // see icon list below
  image: "assets/img/photos/services/thyroid.jpg", // 16:10 photo, about 800x500
  imageAlt: "A laboratory scientist pipetting a blood sample", // describes the photo
  featured: true,                     // show in the homepage highlights (first 6)
  description: "A group of blood tests that measure thyroid hormone levels. The specific tests included are confirmed by the laboratory when you enquire.",
  keywords: "thyroid t3 t4 tsh hormone endocrine"   // extra search terms
}
```

If `image` is omitted the card simply renders without a photo.

The homepage highlights (`data-featured="6"`), the services catalogue and category counts update automatically. Keep descriptions neutral: **do not add prices, turnaround times, preparation instructions or clinical claims** unless the laboratory has verified them.

To add a category, add `{ id: "new-id", label: "Display label" }` to `categories`.

### Available icons

Service icons come from the inline sprite in each page:

`cells`, `flask`, `filter`, `kidney`, `shield`, `shield-check`, `gauge`, `vial`, `virus`, `drop`, `home`, `clock`, `pin`, `phone`, `wa`, `calendar`, `wallet`, `search`, `copy`, `info`, `alert`, `check`, `check-circle`, `arrow-up-right`, `menu`, `close`, `map`

If you need a new icon, add a `<symbol id="i-name" viewBox="0 0 24 24">…</symbol>` inside the `<svg class="sprite">` block on **every** page (the sprite is inlined per page so it works from `file://`), then reference it as `icon: "name"`.

---

## 7. Replace the logo, people photos and test photos

- `assets/img/logo.svg` — header mark, favicon and manifest icon. Square, transparent background.
- `assets/img/logo-light.svg` — footer mark on the dark background.
- `assets/img/og-image.png` — 1200×630 social preview.
- `assets/img/icon-192.png`, `icon-512.png` — manifest icons.
- `assets/img/apple-touch-icon.png` — 180×180 icon for iOS home screens.

Photos (`assets/img/photos/`):

| File | Where it is used | Size / crop |
| --- | --- | --- |
| `people/hero-lab-team.jpg` | Homepage hero background (full-bleed) | 1920×1200 (16:10) |
| `people/lab-scientist.jpg` | Homepage people strip | 900×1125 (4:5) |
| `people/male-scientist.jpg` | Homepage people strip (landscape tile) | 900×675 (4:3) |
| `people/female-doctor.jpg` | Homepage people strip, About page | 900×1125 (4:5) |
| `people/male-researcher.jpg` | About page | 900×1125 (4:5) |
| `people/collection-visit-home.jpg` | Home page and Home collection page | 1100×733 (3:2) |
| `people/male-doctor.jpg` | Contact page | 900×1350 (portrait, cropped wide by CSS) |
| `services/*.jpg` | One per test in `config.js` (`fbc`, `hormones`, `lft`, `kft`, `hiv-screening`, `hiv-confirmation`, `psa-quantitative`, `psa-qualitative`, `malaria`) | 800×500 (16:10) |

To replace a photo, overwrite the file with the same name (keeping roughly the same dimensions and aspect ratio), or change the path in the markup / `config.js`. Keep `alt` text accurate and describe what is in the photo, and **never present stock or generated images as photographs of the laboratory, its staff, patients or equipment**. The site’s images were optimised with Windows’ built-in drawing library (there is no build step for images); compress new files to roughly 30–120 KB each before publishing.

To regenerate the social image after changing the address or phone:

```powershell
powershell -ExecutionPolicy Bypass -File tools\make-og-image.ps1
```

To regenerate the PNG app icons after changing the logo colours or mark:

```powershell
powershell -ExecutionPolicy Bypass -File tools\make-icons.ps1
```

Both scripts use Windows' built-in drawing library; they are the only parts of the project that require Windows.

---

## 8. How the behaviour works

`assets/js/main.js` is a single vanilla script. It:

1. Fills phone, address and year placeholders from `config.js`.
2. Upgrades every `[data-wa]` link to a `wa.me` URL with the matching message from `messages` in `config.js` (the test-list CTA uses `tests`).
3. Renders the opening-hours table and live open/closed status (with correct Lagos timezone handling).
4. Marks the current navigation item with `aria-current="page"`.
5. Handles the mobile menu (Escape closes it, focus moves into it, body scroll is locked).
6. Renders featured tests and the catalogue, with search, category filters, result count, empty state, reset button and URL sync (`?q=`, `?category=`).
7. Animates `.reveal` elements once they enter the viewport, and respects `prefers-reduced-motion`.
8. Closes other FAQ items when one opens, and copies address/phone values with a toast confirmation.
9. Hides optional sections whose flag in `content` is `false`.

No JavaScript is required to read the site or to use any WhatsApp or phone link: the markup ships with working `https://wa.me/...` and `tel:...` fallbacks.

### Section flags

```js
content: {
  showDifferentiators: false,   // hidden until verified strengths are supplied
  showPaymentSection: true
}
```

---

## 9. Content that still needs the laboratory’s input

These are deliberately **not invented**:

- Prices, turnaround times and test preparation instructions.
- Accreditation, certifications, equipment and professional registrations.
- Team names, roles, real staff photographs and professional registrations. (The people photos on the site are stock images.)
- Home-collection coverage areas and any visit charges.
- Social media profiles.
- An exact Google Maps pin. The site therefore links out to Google Maps instead of embedding a pin that might be wrong.

The privacy policy and terms are plain-language templates and carry a visible **“Review before publication”** notice. Have them reviewed by the laboratory’s management (and a qualified adviser where appropriate), then remove or update the notice.

---

## 10. Pre-launch check

- [ ] Domain set once in `config.js` (`site.url`), builder run, and canonical/OG/JSON-LD/sitemap/robots all show the live domain.
- [ ] Structured data validates and is regenerated after any edit to services, hours, NAP or FAQs.
- [ ] Phone number tested on a mobile phone (call and WhatsApp, including the pre-filled messages).
- [ ] Home collection and test-enquiry WhatsApp messages read correctly.
- [ ] All seven pages open from the navigation, footer and sitemap.
- [ ] Tests search, category filters, empty state and reset work.
- [ ] Mobile menu opens, closes with Escape, and each link navigates.
- [ ] Opening hours and the “Open now” badge are correct at different times of day.
- [ ] Keyboard navigation, focus outlines and the skip link work.
- [ ] Colour contrast checked on the navy and teal sections.
- [ ] Logos, photos and social image display, with sensible `alt` text.
- [ ] Privacy policy and terms reviewed and the review notice removed.
- [ ] Privacy policy still matches reality (no analytics/cookies/forms added later).
- [ ] `404.html` served for unknown URLs by the host.
- [ ] Google Search Console sitemap submitted.

---

## 11. Technical notes

- **Browsers:** current Chrome, Edge, Firefox and Safari. Uses CSS custom properties, `IntersectionObserver`, `Intl.DateTimeFormat` and `URLSearchParams`. If `IntersectionObserver` is missing, all content is shown immediately.
- **JavaScript disabled:** navigation, content, phone and WhatsApp links still work. The test catalogue shows a `<noscript>` note listing every test instead of the interactive grid.
- **Print:** a print stylesheet hides navigation, the floating button and the toast.
- **SEO:** unique titles/descriptions, canonical URLs, `robots` meta (`index, follow, max-image-preview:large`; `noindex` on `404.html`), Open Graph/Twitter cards with a 1200x630 image, semantic landmarks and heading order, descriptive alt text, lazy-loaded below-the-fold images, a preload for the homepage hero image, `sitemap.xml`, `robots.txt`, and JSON-LD: `MedicalBusiness`/`DiagnosticLab` (name, address, phone, hours, payment methods and the test list, all read from `config.js`), `WebSite` search action (the catalogue reads `?q=` on load), per-page `WebPage` types with `BreadcrumbList`, `FAQPage` for the homepage and home-collection FAQs, and `ItemList` for the full test catalogue. Structured data only states facts visible on the page and is regenerated by `tools/build-pages.ps1`.
- **Analytics:** none. If you add any later, update the privacy policy first.

The site is supplied for MSB Medical Diagnostics. Fonts are loaded from Google Fonts under their own licences; the CSS, JavaScript and SVG artwork were created for this project. The photographs in `assets/img/photos/` are free-to-use stock photos from Pexels (used under the Pexels licence); if the laboratory later supplies its own verified photographs, replace them as described in section 7.

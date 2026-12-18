/* ==========================================================================
   MSB Medical Diagnostics — site behaviour
   Vanilla JavaScript, no dependencies. Everything reads from config.js.
   ========================================================================== */
(function () {
  "use strict";

  var CFG = window.MSB;
  if (!CFG) return;

  var doc = document;
  var root = doc.documentElement;
  root.classList.add("js");

  function $(sel, ctx) { return (ctx || doc).querySelector(sel); }
  function $$(sel, ctx) { return Array.prototype.slice.call((ctx || doc).querySelectorAll(sel)); }
  function esc(value) {
    return String(value).replace(/[&<>"']/g, function (c) {
      return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c];
    });
  }
  function icon(name, cls) {
    return '<svg class="' + (cls || "") + '" viewBox="0 0 24 24" aria-hidden="true" focusable="false"><use href="#i-' + name + '"></use></svg>';
  }

  /* 1. WhatsApp ----------------------------------------------------------- */
  function waLink(message) {
    return "https://wa.me/" + CFG.contact.whatsapp + "?text=" + encodeURIComponent(message);
  }
  function messageFor(el) {
    var key = el.getAttribute("data-wa");
    return CFG.messages[key] || CFG.messages.general;
  }
  function hydrateWhatsApp(ctx) {
    $$("[data-wa]", ctx).forEach(function (el) {
      var href = waLink(messageFor(el));
      el.setAttribute("href", href);
      el.setAttribute("target", "_blank");
      el.setAttribute("rel", "noopener noreferrer");
    });
  }

  /* 2. Token hydration (phone, address, year) ----------------------------- */
  function hydrateTokens() {
    $$("[data-phone]").forEach(function (el) { el.textContent = CFG.contact.phoneDisplay; });
    $$("[data-tel]").forEach(function (el) { el.setAttribute("href", "tel:" + CFG.contact.phoneHref); });
    $$("[data-wa-display]").forEach(function (el) { el.textContent = CFG.contact.whatsappDisplay; });
    $$("[data-address]").forEach(function (el) { el.textContent = CFG.contact.address.full; });
    $$("[data-address-short]").forEach(function (el) { el.textContent = CFG.contact.address.short; });
    $$("[data-year]").forEach(function (el) { el.textContent = new Date().getFullYear(); });
    $$("[data-tagline]").forEach(function (el) { el.textContent = CFG.site.tagline; });
    $$("[data-site-name]").forEach(function (el) { el.textContent = CFG.site.name; });
    $$("[data-hours-summary]").forEach(function (el) { el.textContent = CFG.hoursSummary; });
  }

  /* 3. Hours + live open status ------------------------------------------ */
  function toMinutes(value) {
    var parts = String(value).split(":");
    return parseInt(parts[0], 10) * 60 + parseInt(parts[1], 10);
  }
  function prettyTime(value) {
    var mins = toMinutes(value);
    var h = Math.floor(mins / 60);
    var m = mins % 60;
    var suffix = h >= 12 ? "PM" : "AM";
    var hour12 = h % 12 === 0 ? 12 : h % 12;
    return hour12 + ":" + (m < 10 ? "0" + m : m) + " " + suffix;
  }
  function nowInLagos() {
    var parts = new Intl.DateTimeFormat("en-GB", {
      timeZone: CFG.contact.timezone,
      weekday: "long",
      hour: "2-digit",
      minute: "2-digit",
      hourCycle: "h23",
    }).formatToParts(new Date());
    var out = {};
    parts.forEach(function (p) { out[p.type] = p.value; });
    return { day: out.weekday, minutes: parseInt(out.hour, 10) * 60 + parseInt(out.minute, 10) };
  }
  function nextOpening(fromIndex) {
    for (var i = 1; i <= 7; i++) {
      var entry = CFG.hours[(fromIndex + i) % CFG.hours.length];
      if (entry.open) return entry.short + " at " + prettyTime(entry.open);
    }
    return "soon";
  }
  function statusNow() {
    var now = nowInLagos();
    var index = CFG.hours.findIndex(function (h) { return h.day === now.day; });
    if (index < 0) {
      return { open: false, headline: "Hours unavailable", detail: "Message us on WhatsApp", label: "Please message us on WhatsApp" };
    }
    var today = CFG.hours[index];
    if (!today.open) {
      var nextClosed = nextOpening(index);
      return { open: false, headline: "Closed today", detail: "Opens " + nextClosed, label: "Closed today · opens " + nextClosed };
    }
    var open = toMinutes(today.open);
    var close = toMinutes(today.close);
    if (now.minutes < open) {
      return { open: false, headline: "Closed now", detail: "Opens today at " + prettyTime(today.open), label: "Closed now · opens today at " + prettyTime(today.open) };
    }
    if (now.minutes >= close) {
      var next = nextOpening(index);
      return { open: false, headline: "Closed now", detail: "Opens " + next, label: "Closed now · opens " + next };
    }
    return { open: true, headline: "Open now", detail: "Closes at " + prettyTime(today.close), label: "Open now · closes " + prettyTime(today.close) };
  }
  function paintStatus() {
    var status = statusNow();
    $$("[data-open-status]").forEach(function (el) {
      el.textContent = status.label;
      var pill = el.closest(".status-pill");
      if (pill) pill.setAttribute("data-state", status.open ? "open" : "closed");
    });
    $$("[data-live]").forEach(function (el) {
      el.setAttribute("data-state", status.open ? "open" : "closed");
    });
    $$("[data-open-headline]").forEach(function (el) {
      el.textContent = status.headline;
    });
    $$("[data-open-detail]").forEach(function (el) {
      el.textContent = status.detail;
    });
  }
  function renderHours() {
    $$("[data-hours-list]").forEach(function (list) {
      var today = nowInLagos().day;
      list.innerHTML = CFG.hours
        .map(function (h) {
          var isToday = h.day === today;
          return (
            '<li class="hours-row' + (isToday ? " hours-row--today" : "") + (h.open ? "" : " hours-row--closed") + '"' +
            (isToday ? ' aria-current="date"' : "") + ">" +
            '<span class="hours-row__day">' + esc(h.day) + "</span>" +
            '<span class="hours-row__time">' + esc(h.label) + "</span>" +
            "</li>"
          );
        })
        .join("");
    });
  }

  /* 4. Navigation --------------------------------------------------------- */
  function initNav() {
    var header = $("#siteHeader");
    var toggle = $(".nav-toggle");
    var menu = $("#mobileMenu");
    var page = doc.body.getAttribute("data-page");

    $$("[data-nav]").forEach(function (link) {
      if (link.getAttribute("data-nav") === page) link.setAttribute("aria-current", "page");
    });

    function closeMenu() {
      if (!menu || !toggle) return;
      menu.setAttribute("data-open", "false");
      toggle.setAttribute("aria-expanded", "false");
      toggle.setAttribute("aria-label", "Open menu");
      doc.body.classList.remove("menu-open");
    }
    function openMenu() {
      if (!menu || !toggle) return;
      menu.setAttribute("data-open", "true");
      toggle.setAttribute("aria-expanded", "true");
      toggle.setAttribute("aria-label", "Close menu");
      doc.body.classList.add("menu-open");
      var first = menu.querySelector("a, button");
      if (first) first.focus({ preventScroll: true });
    }
    if (toggle && menu) {
      toggle.addEventListener("click", function () {
        if (toggle.getAttribute("aria-expanded") === "true") closeMenu();
        else openMenu();
      });
      doc.addEventListener("keydown", function (e) {
        if (e.key === "Escape" && toggle.getAttribute("aria-expanded") === "true") {
          closeMenu();
          toggle.focus();
        }
      });
      $$("a", menu).forEach(function (a) { a.addEventListener("click", closeMenu); });
      window.addEventListener("resize", function () {
        if (window.innerWidth > 940) closeMenu();
      });
    }

    if (header) {
      var onScroll = function () {
        header.classList.toggle("is-stuck", window.scrollY > 8);
      };
      onScroll();
      window.addEventListener("scroll", onScroll, { passive: true });
    }
  }

  /* 5. Scroll reveals ----------------------------------------------------- */
  var revealObserver = null;
  function observeReveals(scope) {
    var items = $$(".reveal:not(.is-visible)", scope || doc);
    if (!("IntersectionObserver" in window)) {
      items.forEach(function (el) { el.classList.add("is-visible"); });
      return;
    }
    if (!revealObserver) {
      revealObserver = new IntersectionObserver(
        function (entries) {
          entries.forEach(function (entry) {
            if (entry.isIntersecting) {
              entry.target.classList.add("is-visible");
              revealObserver.unobserve(entry.target);
            }
          });
        },
        { rootMargin: "0px 0px -6% 0px", threshold: 0.08 }
      );
    }
    items.forEach(function (el) { revealObserver.observe(el); });
  }
  function stagger(scopeSel) {
    $$(scopeSel).forEach(function (wrap) {
      Array.prototype.forEach.call(wrap.children, function (child, i) {
        child.style.setProperty("--d", Math.min(i, 8) * 65 + "ms");
      });
    });
  }

  /* 6. Service catalogue -------------------------------------------------- */
  function categoryLabel(id) {
    var found = CFG.categories.find(function (c) { return c.id === id; });
    return found ? found.label : "Laboratory test";
  }
  function cardMarkup(service, index) {
    return (
      '<article class="service-card reveal" data-category="' + esc(service.category) + '"' +
      ' data-search="' + esc((service.name + " " + service.description + " " + (service.keywords || "")).toLowerCase()) + '"' +
      ' style="--d:' + Math.min(index, 8) * 55 + 'ms">' +
      (service.image
        ? '<figure class="service-card__media">' +
          '<img src="' + esc(service.image) + '" alt="' + esc(service.imageAlt || service.name + " laboratory test") + '"' +
          ' width="800" height="500" loading="lazy" decoding="async">' +
          "</figure>"
        : "") +
      '<div class="service-card__top">' +
      '<span class="icon-tile" aria-hidden="true">' + icon(service.icon) + "</span>" +
      '<span class="chip">' + esc(categoryLabel(service.category)) + "</span>" +
      "</div>" +
      "<h3>" + esc(service.name) + "</h3>" +
      "<p>" + esc(service.description) + "</p>" +
      "</article>"
    );
  }

  function renderFeatured() {
    var wrap = $("[data-featured]");
    if (!wrap) return;
    var limit = parseInt(wrap.getAttribute("data-featured"), 10) || 6;
    var list = CFG.services.filter(function (s) { return s.featured; }).slice(0, limit);
    wrap.innerHTML = list.map(cardMarkup).join("");
    hydrateWhatsApp(wrap);
    observeReveals(wrap);
  }

  function renderCatalogue() {
    var grid = $("#serviceGrid");
    if (!grid) return;

    var filterBar = $("[data-filters]");
    var searchInput = $("#serviceSearch");
    var countEl = $("[data-service-count]");
    var empty = $("[data-empty]");
    var reset = $("[data-reset]");
    var state = { q: "", cat: "all" };

    if (filterBar) {
      filterBar.innerHTML = CFG.categories
        .map(function (c) {
          var n = c.id === "all" ? CFG.services.length : CFG.services.filter(function (s) { return s.category === c.id; }).length;
          return (
            '<button class="filter" type="button" data-cat="' + c.id + '" aria-pressed="' + (c.id === "all") + '">' +
            esc(c.label) + " <span aria-hidden=\"true\">" + n + "</span>" +
            "</button>"
          );
        })
        .join("");
    }

    grid.innerHTML = CFG.services.map(cardMarkup).join("");
    hydrateWhatsApp(grid);
    observeReveals(grid);

    function apply() {
      var cards = $$(".service-card", grid);
      var shown = 0;
      cards.forEach(function (card) {
        var matchesCat = state.cat === "all" || card.getAttribute("data-category") === state.cat;
        var matchesQuery = !state.q || (card.getAttribute("data-search") || "").indexOf(state.q) > -1;
        var visible = matchesCat && matchesQuery;
        card.hidden = !visible;
        card.classList.toggle("is-visible", true);
        if (visible) shown++;
      });
      if (countEl) countEl.textContent = "Showing " + shown + " of " + cards.length + " tests";
      if (empty) empty.classList.toggle("is-visible", shown === 0);
      if (reset) reset.hidden = state.q === "" && state.cat === "all";
      $$("[data-filters] .filter").forEach(function (btn) {
        btn.setAttribute("aria-pressed", String(btn.getAttribute("data-cat") === state.cat));
      });
      var params = new URLSearchParams(window.location.search);
      if (state.q) params.set("q", state.q); else params.delete("q");
      if (state.cat !== "all") params.set("category", state.cat); else params.delete("category");
      var qs = params.toString();
      history.replaceState(null, "", qs ? "?" + qs : window.location.pathname + window.location.hash);
    }

    if (filterBar) {
      filterBar.addEventListener("click", function (e) {
        var btn = e.target.closest(".filter");
        if (!btn) return;
        state.cat = btn.getAttribute("data-cat");
        apply();
      });
    }
    if (searchInput) {
      var params = new URLSearchParams(window.location.search);
      var initialQ = params.get("q") || "";
      var initialCat = params.get("category") || "all";
      if (initialQ) { searchInput.value = initialQ; state.q = initialQ.toLowerCase().trim(); }
      if (CFG.categories.some(function (c) { return c.id === initialCat; })) state.cat = initialCat;
      searchInput.addEventListener("input", function () {
        state.q = searchInput.value.toLowerCase().trim();
        apply();
      });
      searchInput.addEventListener("keydown", function (e) {
        if (e.key === "Escape") {
          searchInput.value = "";
          state.q = "";
          apply();
        }
      });
    }
    if (reset) {
      reset.addEventListener("click", function () {
        state.q = "";
        state.cat = "all";
        if (searchInput) { searchInput.value = ""; searchInput.focus(); }
        apply();
      });
    }
    apply();
  }

  function initCatalogueLinks() {
    $$('a[href*="services.html?category="]').forEach(function (link) {
      var url = new URL(link.href, window.location.href);
      var cat = url.searchParams.get("category");
      if (cat) link.setAttribute("aria-label", link.textContent.trim() + " — " + categoryLabel(cat));
    });
  }

  /* 7. FAQ accordion ------------------------------------------------------ */
  function initFaq() {
    $$("[data-faq]").forEach(function (list) {
      var items = $$("details", list);
      items.forEach(function (item) {
        item.addEventListener("toggle", function () {
          if (!item.open) return;
          items.forEach(function (other) { if (other !== item) other.open = false; });
        });
      });
    });
  }

  /* 8. Map + copy + toast ------------------------------------------------- */
  var toastTimer = null;
  function toast(message) {
    var el = $("#toast");
    if (!el) return;
    el.querySelector("[data-toast-text]").textContent = message;
    el.classList.add("is-visible");
    clearTimeout(toastTimer);
    toastTimer = setTimeout(function () { el.classList.remove("is-visible"); }, 2600);
  }

  // No map is embedded: the exact building pin has not been confirmed, so the
  // site links out to Google Maps instead of showing a potentially wrong pin.
  // If a verified pin is supplied later, set contact.mapVerified to true in
  // config.js and add an embed here.

  function initCopy() {
    $$("[data-copy]").forEach(function (btn) {
      btn.addEventListener("click", function () {
        var value = btn.getAttribute("data-copy");
        var done = function () { toast("Copied to clipboard"); };
        var fail = function () { toast("Copy not available — please select the text"); };
        if (navigator.clipboard && navigator.clipboard.writeText) {
          navigator.clipboard.writeText(value).then(done, fail);
        } else {
          try {
            var ta = doc.createElement("textarea");
            ta.value = value;
            ta.setAttribute("readonly", "");
            ta.style.position = "absolute";
            ta.style.left = "-9999px";
            doc.body.appendChild(ta);
            ta.select();
            doc.execCommand("copy");
            doc.body.removeChild(ta);
            done();
          } catch (err) { fail(); }
        }
      });
    });
  }

  /* 9. Optional sections driven by config flags -------------------------- */
  function initFlags() {
    $$("[data-flag]").forEach(function (el) {
      var key = el.getAttribute("data-flag");
      if (CFG.content[key] === false) el.hidden = true;
    });
    // Hide empty social links entirely rather than showing dead icons.
    var socials = CFG.contact.social || {};
    var hasSocial = Object.keys(socials).some(function (k) { return socials[k]; });
    $$("[data-social]").forEach(function (el) { el.hidden = !(CFG.contact.showSocial && hasSocial); });
    $$("[data-social-link]").forEach(function (el) {
      var network = el.getAttribute("data-social-link");
      if (socials[network]) {
        el.hidden = false;
        el.setAttribute("href", socials[network]);
        el.setAttribute("target", "_blank");
        el.setAttribute("rel", "noopener noreferrer");
      } else {
        el.hidden = true;
      }
    });
  }

  /* 10. Boot -------------------------------------------------------------- */
  function init() {
    hydrateTokens();
    hydrateWhatsApp();
    initFlags();
    initNav();
    renderHours();
    paintStatus();
    setInterval(paintStatus, 60000);
    stagger("[data-stagger]");
    renderFeatured();
    renderCatalogue();
    initCatalogueLinks();
    initFaq();
    initCopy();
    observeReveals();
  }

  if (doc.readyState === "loading") doc.addEventListener("DOMContentLoaded", init);
  else init();
})();

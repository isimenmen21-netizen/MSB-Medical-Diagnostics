/* ==========================================================================
   MSB Medical Diagnostics — central configuration
   --------------------------------------------------------------------------
   EDIT THIS FILE to update business details, opening hours, services,
   WhatsApp messages and feature flags across every page.

   Nothing here is invented: values marked "CONFIRM" were not supplied by the
   laboratory and are intentionally empty or hidden.
   ========================================================================== */

window.MSB = {
  /* Identity ------------------------------------------------------------- */
  site: {
    name: "MSB Medical Diagnostics",
    shortName: "MSB",
    initials: "MSB",
    tagline: "Accurate Results. Trusted Care. Better Health.",
    // Placeholder domain used for canonical/OG/sitemap URLs. Replace with the
    // live domain before publishing (also update sitemap.xml and robots.txt).
    url: "https://msbmedicaldiagnostics.com",
    description:
      "MSB Medical Diagnostics is a medical laboratory at 17, Seed Mall Plaza, Radio Estate, Ozuoba, Rivers State. Browse available tests and book on WhatsApp.",
    logo: "assets/img/logo.svg",
    logoLight: "assets/img/logo-light.svg",
    ogImage: "assets/img/og-image.png", // 1200×630 brand artwork; replace with a photograph if one is supplied
    established: "", // CONFIRM — leave empty until verified
  },

  /* Contact -------------------------------------------------------------- */
  contact: {
    phoneDisplay: "+234 705 681 2499",
    phoneHref: "+2347056812499",
    whatsapp: "2347056812499",
    whatsappDisplay: "+234 705 681 2499",
    address: {
      line1: "17, Seed Mall Plaza, Radio Estate",
      line2: "Ozuoba",
      region: "Rivers State",
      country: "Nigeria",
      full: "17, Seed Mall Plaza, Radio Estate, Ozuoba, Rivers State, Nigeria",
      short: "Seed Mall Plaza, Ozuoba, Rivers State",
    },
    // Google Maps links are built from the confirmed address.
    mapsQuery: "17, Seed Mall Plaza, Radio Estate, Ozuoba, Rivers State, Nigeria",
    // The exact building pin has not been confirmed. Keep this false so the
    // site shows a clearly-labelled map panel instead of a wrong pin.
    mapVerified: false,
    timezone: "Africa/Lagos",
    social: {
      facebook: "",
      instagram: "",
      x: "",
      linkedin: "",
    },
    showSocial: false,
  },

  /* Opening hours -------------------------------------------------------- */
  hours: [
    { day: "Monday", short: "Mon", open: "08:00", close: "18:00", label: "8:00 AM – 6:00 PM" },
    { day: "Tuesday", short: "Tue", open: "08:00", close: "18:00", label: "8:00 AM – 6:00 PM" },
    { day: "Wednesday", short: "Wed", open: "08:00", close: "18:00", label: "8:00 AM – 6:00 PM" },
    { day: "Thursday", short: "Thu", open: "08:00", close: "18:00", label: "8:00 AM – 6:00 PM" },
    { day: "Friday", short: "Fri", open: "08:00", close: "18:00", label: "8:00 AM – 6:00 PM" },
    { day: "Saturday", short: "Sat", open: "08:00", close: "16:00", label: "8:00 AM – 4:00 PM" },
    { day: "Sunday", short: "Sun", open: null, close: null, label: "Closed" },
  ],
  hoursSummary: "Mon – Fri 8:00 AM – 6:00 PM · Sat 8:00 AM – 4:00 PM · Sun closed",
  hoursNote:
    "These are the laboratory's regular opening hours. Please confirm availability on WhatsApp before travelling, especially on public holidays.",

  /* Service catalogue ----------------------------------------------------
     Add a new object to this array to publish a new test: the services page,
     the homepage highlights and every enquiry link update automatically.
     Keep descriptions neutral — do not add prices, turnaround times,
     preparation instructions or clinical claims that are not verified.
     -------------------------------------------------------------------- */
  categories: [
    { id: "all", label: "All tests" },
    { id: "routine", label: "Routine blood tests" },
    { id: "organs", label: "Organ function" },
    { id: "hormones", label: "Hormone testing" },
    { id: "infection", label: "Infection screening" },
    { id: "prostate", label: "Prostate health" },
  ],

  services: [
    {
      id: "full-blood-count",
      name: "Full Blood Count (FBC)",
      category: "routine",
      icon: "cells",
      image: "assets/img/photos/services/fbc.jpg",
      imageAlt: "A rack of purple-topped blood collection tubes used for blood counts",
      featured: true,
      description:
        "A routine blood test that counts and measures the red cells, white cells and platelets in your blood sample.",
      keywords: "fbc blood count red white cells platelets anaemia full haemogram hemogram",
    },
    {
      id: "hormonal-profile",
      name: "Hormonal Profile",
      category: "hormones",
      icon: "flask",
      image: "assets/img/photos/services/hormones.jpg",
      imageAlt: "A laboratory scientist pipetting a sample for hormone testing",
      featured: true,
      description:
        "A group of blood tests that measure hormone levels. The specific hormones included in the profile are confirmed by the laboratory when you enquire.",
      keywords: "hormone hormones hormonal profile endocrine fertility thyroid",
    },
    {
      id: "liver-function-test",
      name: "Liver Function Test (LFT)",
      category: "organs",
      icon: "filter",
      image: "assets/img/photos/services/lft.jpg",
      imageAlt: "A gloved hand holding a sample tube beside a chemistry analyser",
      featured: true,
      description:
        "A group of blood tests that look at how well your liver is working by measuring certain enzymes and substances in the blood.",
      keywords: "lft liver function enzymes hepatic",
    },
    {
      id: "kidney-function-test",
      name: "Kidney Function Test (KFT)",
      category: "organs",
      icon: "kidney",
      image: "assets/img/photos/services/kft.jpg",
      imageAlt: "Blood samples in a rack loaded on a chemistry analyser",
      featured: true,
      description:
        "A group of blood tests that look at how well your kidneys are working by measuring waste products and other markers in the blood.",
      keywords: "kft kidney renal function urea creatinine electrolytes",
    },
    {
      id: "hiv-screening",
      name: "HIV Screening",
      category: "infection",
      icon: "shield",
      image: "assets/img/photos/services/hiv-screening.jpg",
      imageAlt: "Blood sample tubes labelled HIV-Test",
      featured: true,
      description:
        "A screening test that looks for signs of HIV infection in a blood sample. If a result needs confirmation, the laboratory will advise on the next step.",
      keywords: "hiv screening test infection retroviral",
    },
    {
      id: "hiv-confirmation",
      name: "HIV Confirmation",
      category: "infection",
      icon: "shield-check",
      image: "assets/img/photos/services/hiv-confirmation.jpg",
      imageAlt: "Gloved hands pipetting a sample in a laboratory",
      featured: false,
      description:
        "A follow-up test used to confirm the result of an initial HIV screening test, using a separate blood sample.",
      keywords: "hiv confirmation confirmatory western blot test",
    },
    {
      id: "psa-quantitative",
      name: "PSA – Quantitative",
      category: "prostate",
      icon: "gauge",
      image: "assets/img/photos/services/psa-quantitative.jpg",
      imageAlt: "A gloved hand placing a yellow-topped serum tube into a rack",
      featured: true,
      description:
        "A blood test that measures the amount of prostate-specific antigen (PSA) in your sample and reports it as a number.",
      keywords: "psa prostate quantitative antigen prostate health men",
    },
    {
      id: "psa-qualitative",
      name: "PSA – Qualitative",
      category: "prostate",
      icon: "vial",
      image: "assets/img/photos/services/psa-qualitative.jpg",
      imageAlt: "A gloved hand holding a rapid test cassette beside a blood sample",
      featured: false,
      description:
        "A blood test that checks whether prostate-specific antigen (PSA) is detected in your sample, reported as a qualitative (detected / not detected) result.",
      keywords: "psa prostate qualitative antigen prostate health men",
    },
    {
      id: "malaria-test",
      name: "Malaria Test",
      category: "infection",
      icon: "virus",
      image: "assets/img/photos/services/malaria.jpg",
      imageAlt: "A laboratory scientist examining a slide under a microscope",
      featured: true,
      description:
        "A test that looks for malaria parasites in a blood sample.",
      keywords: "malaria parasite blood film rapid test fever",
    },
  ],

  /* WhatsApp messages ----------------------------------------------------
     Plain text only. Never include patient names, results, symptoms or other
     sensitive medical details in a prefilled message.
     -------------------------------------------------------------------- */
  messages: {
    appointment:
      "Hello MSB Medical Diagnostics. I visited your website and would like to enquire about booking a laboratory appointment. Please guide me through the booking process. Thank you.",
    tests:
      "Hello MSB Medical Diagnostics. I visited your website and would like to enquire about a laboratory test. Please share availability, cost and how to book. Thank you.",
    home:
      "Hello MSB Medical Diagnostics. I would like to enquire about your home sample collection service. Please provide more information about availability and arrangements. Thank you.",
    cost:
      "Hello MSB Medical Diagnostics. I would like to enquire about the cost of a laboratory test and the payment arrangements. Thank you.",
    general:
      "Hello MSB Medical Diagnostics. I visited your website and would like to ask a question. Thank you.",
    results:
      "Hello MSB Medical Diagnostics. I would like to ask how I can follow up on a laboratory test I have done. Thank you.",
  },

  /* Editability flags ----------------------------------------------------
     Sections that depend on information the laboratory has not supplied are
     switched off by default so nothing looks unfinished or misleading.
     -------------------------------------------------------------------- */
  content: {
    showDifferentiators: false, // set true once verified strengths are supplied
    showPaymentSection: true,
  },

  /* Brand tokens (mirror of assets/css/base.css :root) ------------------- */
  brand: {
    navy: "#123B63",
    teal: "#18A7B5",
    ice: "#EAF5F8",
    white: "#FFFFFF",
    slate: "#263746",
  },
};

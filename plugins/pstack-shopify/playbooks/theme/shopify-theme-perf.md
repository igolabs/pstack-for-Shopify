---
extends: perf-issue
when: Making a Shopify theme render or load faster, including Liquid render time and Core Web Vitals.
---

### Shopify theme performance

Adds Shopify measurement to the bundled Perf issue playbook. If the repository has neither `config/settings_schema.json` nor a `sections/` folder, ignore this playbook.

- **In** "Capture a baseline trace via the matching driver skill." Take two baselines on the same URLs: server-side Liquid render time with `shopify theme profile --url <path>`, and browser metrics (LCP, CLS, INP, total JS and CSS bytes) from Lighthouse or the browser's performance trace. Measure the browser numbers on an unpublished theme's preview (`shopify theme push --unpublished`) rather than only on the local dev server, whose proxy adds its own overhead. Record device profile, URL and run count with each number.
- **In** "Trace the code to ground hypotheses." Theme suspects to check against the trace, not assume: nested loops over `collection.products` or `all_products`; `render` inside large loops; images without `image_url` width limits and `image_tag` `widths`/`sizes`; above-the-fold images lazy-loaded; render-blocking scripts or stylesheets in `layout/theme.liquid`; app embed scripts. Treat app scripts as a finding for the user, not code to remove.
- **Before** "Cite the measurement in the PR." Run `shopify theme check` and the toolkit's full-theme validator on the changed files, so a speed-up never ships a Liquid error.

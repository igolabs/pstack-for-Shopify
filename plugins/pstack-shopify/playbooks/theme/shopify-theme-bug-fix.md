---
extends: bug-fix
when: Fixing broken rendering, behaviour, editor or translation bugs in a Shopify Online Store 2.0 theme.
---

### Shopify theme bug fix

Adds Shopify gates to the bundled Bug fix playbook. Use the Shopify AI Toolkit's `shopify` skill, topic `liquid` (older installs: `shopify-liquid`), for every Liquid object, filter or tag you are not sure of. If the repository has neither `config/settings_schema.json` nor a `sections/` folder, ignore this playbook.

- **In** "Reproduce it yourself on the matching surface via the driver skill" Reproduce on `shopify theme dev` against a development store, with the data shape of the report: product and variant counts, locale, market and currency, logged-in or guest customer, and storefront versus theme editor (`request.design_mode`). Use `shopify theme console --url <path>` to evaluate Liquid objects in the page's context instead of guessing their values. Capture the rendered HTML or the Liquid error as the repro artifact.
- **In** "Binary-search the cause." Cheap splits for themes: theme code versus app blocks and app embeds (turn the app embed off in the editor on a development store); code versus saved settings (render the same template with default settings); one locale or market versus all; a loop over more than 50 items without `paginate`; a resource setting read as a handle instead of an object.
- **Before** "Verify on the same surface." Run `shopify theme check` and the toolkit's full-theme validator (`validate.mjs --api liquid --theme-path <absolute theme root> --files <changed files>`) on the fix.
- **In** "Stage the commits so the failing repro lands before the fix" Themes rarely have unit tests. When there is none, the failing repro is a `verify` feature-map journey or a recorded screenshot of the broken state, committed or attached before the fix.

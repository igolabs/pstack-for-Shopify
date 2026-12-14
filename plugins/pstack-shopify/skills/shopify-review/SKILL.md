---
name: shopify-review
description: "Review a Shopify theme or app diff for the problems generic code review misses: lost merchant settings, untranslated strings, Liquid limits, accessibility, performance, access scopes, webhooks and API versions. Use for /shopify-review, \"review this Shopify change\", or as an extra lens beside pstack's review skills before Opening a PR."
---

# Shopify review lens

Review the diff, not the whole codebase. This is a lens on top of pstack's own review (`thermo-nuclear-review`, `interrogate`), not a replacement. For every finding, name the file and line, the failure a merchant or shopper would see, and the fix. Check facts you are unsure of with the Shopify AI Toolkit's `shopify` skill (search its docs); do not report a rule from memory as certain.

Run the tools first and report their results as findings: `shopify theme check` for themes; the toolkit validator for changed Liquid, GraphQL and extension code; `shopify app config validate --json` when a TOML changed.

## Themes

- **Merchant data.** A renamed or removed setting `id`, block `type`, preset or section file drops saved settings in `templates/*.json` and `config/settings_data.json` on live stores. Flag each one unless the PR says how it is handled.
- **Translations.** Every shopper-facing string uses `t` with a key in `locales/en.default.json`. Editor labels use `t:` keys in `locales/en.default.schema.json`. No hard-coded English.
- **Liquid structure.** Snippets, and blocks that are rendered statically, have a LiquidDoc header matching their parameters. `{% stylesheet %}` and `{% javascript %}` appear only in sections, blocks and snippets, contain no Liquid, and appear at most once per file. Resource settings are used as objects, not handles.
- **Limits.** `for` loops over collections that can exceed 50 items use `paginate`. No `all_products` lookups in loops.
- **Empty states.** Blank image settings, zero blocks, missing metafields and sold-out products render something sensible.
- **Accessibility.** Semantic elements, visible labels, keyboard operation, focus management in drawers and dialogs, alt text from the image's `alt`, sufficient contrast for setting-driven colours.
- **Performance.** Images through `image_url` with a width and `image_tag` with `widths`/`sizes`; the above-the-fold image not lazy-loaded; no new render-blocking scripts in the layout; no third-party libraries added without a reason.

## Apps

- **Access scopes.** Each new scope is necessary and named in the PR. Merchants must re-approve on change.
- **API versions.** Code and TOML use the same API version; GraphQL was validated against it.
- **Webhooks and auth.** Webhook requests are verified before use; session tokens are validated on the server; no access token, API secret or customer data in logs, client bundles or URLs. Mandatory compliance webhooks are still handled.
- **Admin API usage.** `userErrors` checked on every mutation; pagination on list queries; throttling handled.
- **Extensions.** Built with the CLI scaffold, correct target, components from the toolkit's topic for that surface, no unsupported DOM or network assumptions.
- **Functions.** The input query asks only for fields the logic reads; fixtures cover the new branches; configuration comes from metafields.

**Reply:** tool results, then findings ordered by merchant impact, then anything you could not verify.

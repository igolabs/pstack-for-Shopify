---
extends: feature
when: Adding or changing a section, block, snippet, template, layout, theme setting or locale string in a Shopify Online Store 2.0 theme.
---

### Shopify theme feature

Adds Shopify gates to the bundled Feature playbook. The Shopify AI Toolkit's `shopify` skill, topic `liquid`, is the source of truth for Liquid, `{% schema %}` and theme architecture. This file says when to use it and what counts as done. It does not restate Shopify's rules. On an older toolkit install the skill is `shopify-liquid`.

If the repository has neither `config/settings_schema.json` nor a `sections/` folder, it is not a theme. Ignore this playbook.

- **After** "Trace the affected subsystem." Map the theme surface the change touches: the `templates/*.json` and section groups that place the section, the block types it accepts (`@theme`, or static `content_for 'block'`), the snippets it renders, global settings it reads, and every metafield or metaobject it reads. Saved merchant data is part of the contract. Renaming or deleting a setting `id`, a block `type` or a preset silently drops what merchants configured on live stores, so list every such change as a decision for the user.
- **In** "`architect` for the shape." Settle the split before any code. Merchant-editable and reorderable content is a block. A full-width module is a section. Reused markup that merchants never edit is a snippet with a LiquidDoc header. Store-wide values go in `config/settings_schema.json`. Expose only the settings that change the core behaviour.
- **In** "Delegate code-writing to a subagent" Put these in the delegate's brief: load the `shopify` skill and read its `references/liquid.md` before writing; search the docs for every object, filter and tag it is unsure of; validate the change in full-theme mode, one call for the whole change set (`validate.mjs --api liquid --theme-path <absolute theme root> --files <every created or changed file>`). Every user-facing string goes through the `t` filter, with keys in `locales/en.default.json` and editor strings in `locales/en.default.schema.json`.
- **Before** "Verify on the matching surface." Run `shopify theme check` from the theme root. Fix every error. Fix each warning or justify it in the PR. Re-run the toolkit validator on the final file list, because fixes after the delegate's run are unvalidated.
- **In** "Verify on the matching surface." The surface is the storefront served by `shopify theme dev` against a development store, driven through the project `verify` skill (`/setup-pstack-shopify` generates it). Never push to or publish the live theme to verify; use `shopify theme dev`, or `shopify theme push --unpublished` when a shareable preview is needed. Prove, with a screenshot per state: the section adds from the theme editor with each preset; each new setting changes the output; empty states render (no blocks, no image, missing metafield); mobile and desktop widths; keyboard focus order and visible labels.
- **Before** "Run **Opening a PR**." In the PR body, `## Verification` lists the Theme Check result, the validator result and the screenshot paths. `## Blast Radius` names every template and section group that uses the changed files, and every renamed or removed setting `id`, block `type` or preset with what happens to saved merchant data.

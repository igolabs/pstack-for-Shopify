---
extends: refactoring
when: Restructuring Shopify theme code without changing what shoppers or merchants see, such as moving section markup into blocks or snippets.
---

### Shopify theme refactoring

Adds Shopify contracts to the bundled Refactoring playbook. If the repository has neither `config/settings_schema.json` nor a `sections/` folder, ignore this playbook.

- **In** "Pin the behavior contract first." A theme has two contracts. The shopper contract is the rendered storefront: pin it with screenshots of every template that uses the code, rendered with real saved settings from `templates/*.json` and `config/settings_data.json`. The merchant contract is the editor: pin the list of every setting `id`, block `type`, preset name and `t:` key the code exposes. A changed `id` or `type` drops saved merchant data on live stores, so it is a behaviour change, not a refactor. Route it to Feature.
- **In** "Prove behavior is unchanged on the real artifact" Re-render the pinned templates on `shopify theme dev` through the `verify` skill and diff the screenshots against the pin. Re-extract the settings, block and preset list and diff it against the merchant pin. Run `shopify theme check` and the toolkit's full-theme validator on every moved file.

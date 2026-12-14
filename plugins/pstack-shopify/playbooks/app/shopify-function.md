---
extends: feature
when: Writing or changing a Shopify Function, such as a discount, cart transform, delivery or payment customization, cart and checkout validation, fulfillment constraint or order routing rule.
---

### Shopify function

Adds Shopify Functions gates to the bundled Feature playbook. The Shopify AI Toolkit's `shopify` skill, topic `functions` (older installs: `shopify-functions`), is the source of truth for Function APIs, targets and limits. If the repository has no `shopify.app.toml` and no extension whose `shopify.extension.toml` declares a function target, ignore this playbook.

- **In** "`architect` for the shape." The input query is the Function's contract: request only the fields the logic reads, because every field costs input size and run time. Decide the target and its `export` name, and put merchant configuration in a metafield the input query reads, not in code.
- **In** "Delegate code-writing to a subagent" Put these in the delegate's brief: read the toolkit's `functions` reference first; validate the input query with the Function API's `validate` cell and the extension's `api_version`; run `shopify app function typegen --json` after every input query change; scaffold with `shopify app generate extension --json`.
- **Before** "Verify on the matching surface." Inside the function folder, run `shopify app function build --json`, then `shopify app function run --input=<fixture>.json --export=<export> --json` for each fixture: the happy path, an empty cart, a large cart, missing or malformed configuration, and each branch the logic adds. Commit the fixtures beside the function as its regression suite. Read the resource usage the run reports and keep headroom against the limits in the toolkit's `functions` reference.
- **In** "Verify on the matching surface." After the fixtures pass, run the Function end to end under `shopify app dev --json` on a development store and capture the checkout or cart state it produces.

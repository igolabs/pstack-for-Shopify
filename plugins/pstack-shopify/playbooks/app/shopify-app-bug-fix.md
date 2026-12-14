---
extends: bug-fix
when: Fixing a bug in a Shopify app, its extensions, its Shopify Functions, its webhooks or its Admin API calls.
---

### Shopify app bug fix

Adds Shopify gates to the bundled Bug fix playbook. Use the Shopify AI Toolkit's `shopify` skill with the topic for the failing surface. If the repository has no `shopify.app.toml` (or `shopify.app.<name>.toml`), ignore this playbook.

- **In** "Reproduce it yourself on the matching surface via the driver skill" Reproduce under `shopify app dev --json` on a development store, never on a merchant's store. For a Function, copy the failing input from the Dev Dashboard logs into a fixture and run `shopify app function run --input=<fixture>.json --export=<export> --json`; that fixture is the failing repro. For a webhook, trigger the topic against the dev app (see `shopify help` for the webhook commands your CLI version has). For an Admin API failure, capture the full response, including `userErrors` and `extensions`, with secrets removed.
- **In** "Binary-search the cause." Cheap splits for apps: the API version in the TOML versus the version the client sends; a missing access scope; an expired session token; API throttling; the extension target or `api_version`; the dev store's data versus the merchant's (markets, currencies, B2B, product and variant counts).
- **Before** "Verify on the same surface." Validate every changed GraphQL operation and extension component with the toolkit for the project's configured API version, and run `shopify app config validate --json` if any TOML changed.

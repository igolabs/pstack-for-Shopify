---
extends: feature
when: Adding or changing a Shopify app's embedded admin UI, UI extensions (admin, checkout, customer account, POS), theme app extension, webhooks, Admin API usage or app configuration.
---

### Shopify app feature

Adds Shopify gates to the bundled Feature playbook. The Shopify AI Toolkit's `shopify` skill is the source of truth for every Shopify API and extension surface. Pick its topic from its routing table: `admin`, `polaris-app-home`, `polaris-admin-extensions`, `polaris-checkout-extensions`, `polaris-customer-account-extensions`, `pos-ui`, `custom-data`, `use-shopify-cli`, or `liquid` with `--context app` for a theme app extension. For Shopify Functions, the Shopify function playbook applies as well. On an older toolkit install the topics are separate skills named `shopify-<topic>`.

If the repository has no `shopify.app.toml` (or `shopify.app.<name>.toml`), it is not a Shopify app. Ignore this playbook.

- **After** "Trace the affected subsystem." Map the app surface the change touches: each app config TOML (access scopes, webhook subscriptions, API version), each extension under `extensions/` with its `shopify.extension.toml` targets and `api_version`, and the Admin API operations the change adds or edits. A new access scope makes every installed merchant re-approve the app, and an API version change can change response shapes. List each as a decision for the user.
- **In** "Delegate code-writing to a subagent" Put these in the delegate's brief: load the `shopify` skill and read the chosen topic's reference file before writing; search with the API version from the project's TOML, not the latest; validate every GraphQL operation and every extension component with that topic's `validate` cell and the same `--version`. Scaffold new extensions with `shopify app generate extension --json`. Never hand-write extension scaffolding.
- **Before** "Verify on the matching surface." Run `shopify app config validate --json` for each app config file (`--config=<name>` for named configs) and fix every error. Re-run the toolkit validator on any GraphQL or extension code changed after the delegate's run.
- **In** "Verify on the matching surface." The surface is the app running under `shopify app dev --json` on a development store, driven through the project `verify` skill (`/setup-pstack-shopify` generates it). Never verify against a merchant's production store. Exercise the change in its real host (admin, checkout, customer account, POS or storefront) and capture screenshots, the GraphQL responses including `userErrors`, and webhook deliveries. Signing in to the Shopify admin is the user's step; ask them to sign in in the browser, never type their credentials.
- **Before** "Run **Opening a PR**." When the change touches authentication, session tokens, webhooks, OAuth or stored merchant or customer data, run `shopify app security check --print-instructions --json` and follow its instructions. In the PR body, `## Blast Radius` lists new or removed access scopes, API version changes, new webhook topics and new extension targets.

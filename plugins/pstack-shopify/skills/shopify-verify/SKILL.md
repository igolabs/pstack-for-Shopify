---
name: shopify-verify
description: "Generate the project verify skill (.claude/skills/verify/) for a Shopify theme or app, so pstack's playbooks can drive the real storefront, editor, admin or Function and capture evidence. Use for /shopify-verify, \"make a verify skill for this Shopify theme/app\", or when a Shopify repo has no .claude/skills/verify/."
---

# Generate a Shopify verify skill

pstack's playbooks prove work through a project skill named `verify` at `.claude/skills/verify/`. Follow pstack's **create-verification-skill** skill for the structure (Launch, Doctor, Drive, Evidence, Cleanup, Helpers, and the feature map) and its rule that the generated skill is run end to end once before handover. This skill supplies the Shopify answers to its interview, so you ask the user only what the repository cannot tell you: the development store domain, and for a password-protected store, that the user sets the password in an environment variable you never read aloud.

Never point the generated skill at a merchant's production store or the published theme. Everything runs against a development store.

## Theme repositories

- **Launch.** `shopify theme dev --store <dev-store>.myshopify.com --live-reload off`, plus `--store-password "$SHOPIFY_STOREFRONT_PASSWORD"` when the storefront is password-protected and `--port <port>` when another instance may be running. Ready means the command has printed its local preview URL (by default `http://127.0.0.1:9292`) and a GET to it returns HTML, not only that the process started. Live reload is off so the browser harness sees stable pages.
- **Doctor.** `shopify version`; the dev server answers on its port and the port belongs to the process this run started; `shopify theme check` runs clean enough to render.
- **Drive.** Use the repository's Playwright or browser harness if one exists, otherwise Playwright against the local URL. Real routes: `/`, a product (`/products/<handle>`), a collection, `/cart`, `/search?q=<term>`, plus each template the theme defines under `templates/`. Use stable handles: section wrapper ids (`shopify-section-<id>`), `data-` attributes and ARIA labels, not coordinates. For theme editor checks, open the editor link `shopify theme dev` prints; the user signs in to the admin themselves.
- **Evidence.** Screenshots per state and width (390px and 1440px at least), the rendered HTML of the section under test, console errors, and for performance work `shopify theme profile --url <path>` output. Store under `.verify/evidence/<date>-<slug>/` and add `.verify/` to `.gitignore` unless the user wants evidence committed.
- **Cleanup.** Stop only the `shopify theme dev` process this run started, by its process id. Never delete or publish themes on the store.
- **Feature map.** Seed it from `templates/*.json` and `sections/`: one file per key journey (product page and variant picker, add to cart and cart drawer, collection filtering and sorting, search, header navigation).

## App repositories

- **Launch.** `shopify app dev --json` from the app root. It streams JSON Lines; read records as they arrive and treat the app as ready when the record with the preview URL appears. Note the dev store it bound to.
- **Doctor.** `shopify version`; `shopify app config validate --json` passes; the dev process is alive and is this run's.
- **Drive.** Per surface:
  - Shopify Functions: `shopify app function build --json` and `shopify app function run --input=<fixture>.json --export=<export> --json` in the function folder. This needs no browser and no sign-in, so it is the first proof for any Function change.
  - Embedded admin UI and admin, checkout and customer account extensions: drive them in the browser at the preview URL. Signing in to the Shopify admin is the user's step. Ask them to sign in, then drive the page.
  - Webhooks: trigger the topic against the dev app with the CLI's webhook command (`shopify help` lists it for the installed version) and assert on the app's handler log or stored side effect.
  - Admin API calls: assert on the app's own logged request and response, including `userErrors`.
- **Evidence.** Screenshots of each extension target, Function run outputs, GraphQL responses with tokens removed, webhook handler logs. Store under `.verify/evidence/<date>-<slug>/`.
- **Cleanup.** Stop only the `shopify app dev` process this run started, by its process id. Never run `shopify app deploy` from the verify skill.
- **Feature map.** Seed it from `shopify.app*.toml` and `extensions/*/shopify.extension.toml`: one file per extension target, one per Function export, one per webhook topic, and the install and first-run journey.

## Repositories that are both

An app with a theme app extension gets one verify skill with both halves; the theme half drives the app block or app embed inside a development store's theme. Validate its Liquid with the toolkit's `liquid` topic and `--context app`.

## Hand over

Prove the generated skill once, as create-verification-skill requires: launch, doctor, drive one mapped feature, capture evidence, clean up, and confirm the evidence survived. Then point the user to `/maintain-verification-skill`.

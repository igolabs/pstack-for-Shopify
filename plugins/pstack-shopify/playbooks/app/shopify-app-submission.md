---
extends:
when: Preparing a Shopify app for App Store submission or resubmission, or checking a release against App Store requirements.
---

### Shopify app submission check

A standalone playbook. It prepares the evidence for submission. It never submits the app, and it never deploys without the user's go-ahead.

1. Run `shopify app config validate --json` for each app config file and fix every error.
2. Run `shopify app security check --print-instructions --json` and follow its instructions.
3. Load the Shopify AI Toolkit's `shopify` skill, topic `app-store-review` (older installs: `shopify-app-store-review`), and run its pre-submission check against the codebase. Keep its three statuses as they are; a requirement it marks "needs review" stays open for the user, not a pass.
4. Fix each likely failure as its own unit through the Shopify app bug fix playbook, then re-run step 3 for the requirements it touched.
5. Verify the merchant install path end to end on a fresh development store through the `verify` skill: install, grant scopes, first-run screen, uninstall.
6. Ask the user before `shopify app deploy --json`, naming the app config and what the deploy releases. Deploying publishes a new app version to every merchant who has it installed.

**Reply:** the status of each requirement group, what was fixed, what still needs a human decision, and whether anything was deployed.

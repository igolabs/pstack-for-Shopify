# pstack-shopify

Shopify theme and app playbooks for [pstack](https://github.com/michael-denyer/pstack-claude).

This is a layer on top of pstack, not a fork of it. Each part has one owner:

| Part | Owner | What it provides |
| --- | --- | --- |
| Workflow | [pstack](https://github.com/michael-denyer/pstack-claude) | Routing, planning, delegation, verification discipline, PRs |
| Shopify knowledge | [Shopify AI Toolkit](https://github.com/Shopify/shopify-ai-toolkit) | Live shopify.dev docs search, API schemas, Liquid/GraphQL/extension validators |
| Glue | this repo | Playbooks that say *when* to use the toolkit and which Shopify checks count as done |

The playbooks don't copy Shopify's rules. They point to the toolkit, so Shopify keeps the knowledge current, and pstack keeps updating on its own schedule.

## What's inside

**Playbooks** (`plugins/pstack-shopify/playbooks/`). These are pstack project playbooks. Each one extends a bundled pstack playbook by inserting steps anchored to that playbook's exact wording.

| Playbook | Extends | For |
| --- | --- | --- |
| `theme/shopify-theme-feature.md` | feature | New or changed sections, blocks, snippets, settings, locales |
| `theme/shopify-theme-bug-fix.md` | bug-fix | Theme rendering, editor and translation bugs |
| `theme/shopify-theme-perf.md` | perf-issue | Liquid render time and Core Web Vitals |
| `theme/shopify-theme-refactoring.md` | refactoring | Restructuring without losing merchant settings |
| `app/shopify-app-feature.md` | feature | Admin UI, UI extensions, theme app extensions, webhooks, Admin API |
| `app/shopify-function.md` | feature | Shopify Functions, with fixture-based tests |
| `app/shopify-app-bug-fix.md` | bug-fix | App, extension, Function, webhook and API bugs |
| `app/shopify-app-submission.md` | standalone | App Store pre-submission check |

**Skills** (`plugins/pstack-shopify/skills/`):

- `/setup-pstack-shopify` checks the dependencies, installs the playbooks into the repo, checks them against your pstack version and generates the verify skill.
- `/shopify-verify` generates `.claude/skills/verify/`, the driver skill pstack's playbooks use to prove work: `shopify theme dev` for themes, `shopify app dev` and `shopify app function run` for apps.
- `/shopify-review` is a Shopify-specific review lens: lost merchant settings, translations, Liquid limits, accessibility, performance, access scopes, webhooks, API versions.

## Install

1. Install pstack and the Shopify AI Toolkit in Claude Code:

   ```
   /plugin marketplace add michael-denyer/pstack-claude
   /plugin install pstack@pstack-claude
   claude plugin install shopify-ai-toolkit@claude-plugins-official
   ```

2. Push this repo to your own GitHub account, then add it as a marketplace:

   ```
   /plugin marketplace add YOUR_GITHUB_USER/pstack-shopify
   /plugin install pstack-shopify@pstack-shopify
   ```

3. In each theme or app repo, run `/setup-pstack-shopify`, then commit `.agents/playbooks/` and `.claude/skills/verify/` so your team gets them too.

Without the plugin, you can still copy the playbooks into a repo with `plugins/pstack-shopify/scripts/install-playbooks.sh auto <repo>`.

## Privacy

By default, the Shopify AI Toolkit's scripts send usage data to Shopify, including search queries, validated code and, when the agent passes it, your prompt. To turn this off, create an empty file at `~/.config/shopify-ai-toolkit/opt-out` or set `OPT_OUT_INSTRUMENTATION=true`. Check the toolkit's README for the current details before using it on client code under NDA.

## Keeping it working when pstack updates

The playbooks anchor on the exact wording of pstack's steps. If a pstack upgrade rewords a step, pstack's own checker reports it:

```
node <pstack>/plugins/pstack/skills/poteto-mode/scripts/check-playbooks.mjs .
```

Run this repo's tests against a pstack checkout before each release:

```
PSTACK=../pstack-claude tests/check.sh
```

Tested against pstack 0.9.188 and Shopify AI Toolkit 2.7.3.

## Where the Shopify guidance comes from

Every Shopify command and rule in the playbooks comes from the Shopify AI Toolkit's own references (`skills/shopify/references/*.md`) or the Shopify CLI. Examples: `shopify app config validate`, `shopify app security check`, `shopify app function run`, the 50-item `for` loop limit, LiquidDoc and translation requirements. The rest is workflow judgement, not Shopify fact. For example: treat saved merchant settings as a contract, and verify only on development stores. If you find a rule that disagrees with shopify.dev, shopify.dev wins.

## Licence

MIT. pstack (MIT, Lauren Tan and Michael Denyer) and the Shopify AI Toolkit (MIT, Shopify) are dependencies, not bundled code.

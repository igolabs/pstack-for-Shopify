<div align="center">

# pstack for Shopify

**Rigorous agent workflows for Shopify theme and app development in Claude Code.**

[pstack](https://github.com/michael-denyer/pstack-claude) plans, delegates and verifies.
The [Shopify AI Toolkit](https://github.com/Shopify/shopify-ai-toolkit) knows Shopify.
This plugin connects them, so every change is checked against Shopify's own docs, validators and CLI before it counts as done.

[![Licence: MIT](https://img.shields.io/badge/licence-MIT-blue.svg)](LICENSE)
[![Claude Code plugin](https://img.shields.io/badge/Claude%20Code-plugin-d97757.svg)](https://code.claude.com/docs)
[![pstack](https://img.shields.io/badge/pstack-0.9.188-555.svg)](https://github.com/michael-denyer/pstack-claude)
[![Shopify AI Toolkit](https://img.shields.io/badge/Shopify%20AI%20Toolkit-2.7.3-95bf47.svg)](https://github.com/Shopify/shopify-ai-toolkit)

[Quick start](#quick-start) · [How it works](#how-it-works) · [Playbooks](#playbooks) · [Full guide](docs/USAGE.md)

</div>

---

## Why

AI coding agents write plausible Shopify code that breaks in ways generic review misses. For example, a renamed setting ID wipes merchants' saved settings. A Liquid filter that doesn't exist only fails at render time. A new access scope makes every merchant re-approve the app.

pstack already gives Claude a disciplined workflow: reproduce, plan, delegate, verify, open a PR. **pstack for Shopify** adds the Shopify checks at the steps where they matter:

- 📚 **Shopify's knowledge, not the model's memory.** Agents load Shopify's own toolkit and search live shopify.dev docs before writing code.
- ✅ **Validated before it's done.** Shopify's Liquid, GraphQL and extension validators, plus `shopify theme check` and `shopify app config validate`.
- 🧪 **Verified on a real dev store.** `shopify theme dev`, `shopify app dev` and `shopify app function run`, with screenshots and outputs as evidence.
- 🛡️ **Merchant-safe by default.** Development stores only. Nothing is published or deployed without your yes, and changes that affect saved settings or access scopes are flagged.

## Quick start

**1. Install the three plugins.** In Claude Code:

```text
/plugin marketplace add michael-denyer/pstack-claude
/plugin install pstack@pstack-claude
/plugin marketplace add igolabs/pstack-for-Shopify
/plugin install pstack-shopify@pstack-shopify
```

In a terminal:

```bash
claude plugin install shopify-ai-toolkit@claude-plugins-official
npm install -g @shopify/cli@latest
```

Restart Claude Code.

**2. Set up each theme or app repo.** From the repo root, in Claude Code:

```text
/setup-pstack-shopify
```

Commit the `.agents/playbooks/` and `.claude/skills/verify/` folders it creates, so your team gets them too.

**3. Describe what you want.**

```text
Use poteto-mode to add a testimonials section with a block per quote, star rating and optional photo.
```

> [!TIP]
> Works the same on Windows, macOS and Linux. See the [full usage guide](docs/USAGE.md) for per-system install steps, local installs and troubleshooting.

## How it works

```mermaid
flowchart LR
    You["Your request"] --> PM["pstack<br/>poteto-mode"]
    PM -->|picks| PB["pstack playbook<br/>feature · bug fix · perf · refactor"]
    PB -->|extended by| SP["pstack for Shopify<br/>playbook"]
    SP -->|knowledge + validation| TK["Shopify AI Toolkit"]
    SP -->|checks| CLI["Shopify CLI<br/>theme check · app config validate"]
    SP -->|proof on dev store| V["verify skill<br/>theme dev · app dev · function run"]
    V --> PR["Verified PR"]
```

Each part has one owner, and this plugin copies none of the others:

| Part | Owner | Provides |
| --- | --- | --- |
| Workflow | [pstack](https://github.com/michael-denyer/pstack-claude) | Routing, planning, sub-agents, verification discipline, PRs |
| Shopify knowledge | [Shopify AI Toolkit](https://github.com/Shopify/shopify-ai-toolkit) | Live docs search, API schemas, Liquid / GraphQL / extension validators |
| Glue | **this repo** | Playbooks saying *when* to use the toolkit and *which* Shopify checks must pass |

Because the playbooks point to the toolkit instead of copying it, Shopify keeps the knowledge current and pstack keeps updating on its own schedule.

## Playbooks

Shopify playbooks are [pstack project playbooks](https://github.com/michael-denyer/pstack-claude). Each one adds steps to a built-in pstack playbook, anchored to its exact wording, and pstack applies it automatically when a task matches.

### Themes

| Playbook | Builds on | What it adds |
| --- | --- | --- |
| `shopify-theme-feature` | Feature | Maps saved merchant settings · Shopify validator · `shopify theme check` · dev-store screenshots of presets, empty states, mobile and desktop |
| `shopify-theme-bug-fix` | Bug fix | Reproduce on `shopify theme dev` with matching data · `shopify theme console` · theme-specific causes to rule out |
| `shopify-theme-perf` | Perf issue | `shopify theme profile` + Lighthouse baselines on an unpublished preview · theme-specific suspects |
| `shopify-theme-refactoring` | Refactoring | Pins both the storefront (screenshots) and the editor (setting IDs, block types, presets) |

### Apps

| Playbook | Builds on | What it adds |
| --- | --- | --- |
| `shopify-app-feature` | Feature | Correct toolkit topic and API version · `shopify app config validate` · security check · flags new access scopes |
| `shopify-function` | Feature | Lean input queries · `shopify app function build` / `run` against committed fixtures |
| `shopify-app-bug-fix` | Bug fix | Failing Function input becomes a fixture · API version, scope and token checks |
| `shopify-app-submission` | Standalone | Config and security checks · Shopify's App Store review audit · install test · deploys only on your yes |

## Skills

| Command | What it does |
| --- | --- |
| `/setup-pstack-shopify` | Checks dependencies, installs the right playbooks, checks them against your pstack version and creates the verify skill |
| `/shopify-verify` | Creates `.claude/skills/verify/`, the skill pstack uses to prove changes on your development store |
| `/shopify-review` | A Shopify-specific review: saved settings, translations, Liquid limits, accessibility, performance, scopes, webhooks, API versions |

## Example requests

<details>
<summary><strong>Themes</strong></summary>

```text
Use poteto-mode to fix the variant picker not updating the price on the product page.
Use poteto-mode to speed up the collection page; LCP is over 4 seconds on mobile.
Use poteto-mode to move the hero section's buttons into reusable blocks without changing what merchants see.
```

</details>

<details>
<summary><strong>Apps</strong></summary>

```text
Use poteto-mode to add a checkout UI extension that shows a gift message field.
Use poteto-mode to build a discount Function: 10% off when the cart has 3 or more items from the Sale collection.
Use poteto-mode to fix the orders/create webhook failing for draft orders.
Run the Shopify app submission check before we submit to the App Store.
```

</details>

## Safety

> [!IMPORTANT]
> - Verification runs only on **development stores**, never a merchant's live store or the published theme.
> - **Nothing is published or deployed** (`shopify theme publish`, `shopify app deploy`) without your explicit yes.
> - Renaming or removing a **setting ID, block type or preset** is flagged as a decision, because it deletes merchants' saved configuration.
> - **New access scopes** are flagged, because every merchant has to re-approve the app.
> - When a check needs the Shopify admin, **you sign in yourself**. The agent never handles your credentials.

## Privacy

pstack and this plugin have no telemetry. The **Shopify AI Toolkit** sends usage data to Shopify by default, including search queries, validated code and, when the agent passes it, your prompt. To opt out:

```bash
# macOS / Linux
mkdir -p ~/.config/shopify-ai-toolkit && touch ~/.config/shopify-ai-toolkit/opt-out
```

```powershell
# Windows (PowerShell)
New-Item -Force -ItemType File "$env:APPDATA\shopify-ai-toolkit\opt-out"
```

Check the [toolkit's README](https://github.com/Shopify/shopify-ai-toolkit) for current details before using it on client code under NDA.

## Keeping it up to date

The playbooks anchor on pstack's exact step wording. After a pstack update, re-run `/setup-pstack-shopify`. If pstack reworded a step a playbook depends on, pstack's checker names the playbook and the step.

To test changes to this repo against a pstack checkout:

```bash
PSTACK=../pstack-claude bash tests/check.sh
```

## Repository layout

```text
.claude-plugin/marketplace.json        Marketplace manifest
plugins/pstack-shopify/
├── .claude-plugin/plugin.json         Plugin manifest
├── playbooks/theme/                   4 theme playbooks
├── playbooks/app/                     4 app playbooks
├── skills/                            setup-pstack-shopify · shopify-verify · shopify-review
└── scripts/install-playbooks.sh       Copies playbooks into a repo's .agents/playbooks/
docs/USAGE.md                          Full usage guide
tests/check.sh                         Checks playbooks, installer and manifests
```

## Where the Shopify guidance comes from

Every Shopify command and rule in the playbooks comes from the Shopify AI Toolkit's own references or the Shopify CLI. The rest is workflow judgement, such as treating saved merchant settings as a contract and verifying only on development stores. If anything here disagrees with [shopify.dev](https://shopify.dev), shopify.dev wins, and an issue or PR is welcome.

## Credits

- [pstack](https://github.com/cursor/plugins/tree/main/pstack) by Lauren Tan, ported to Claude Code by [Michael Denyer](https://github.com/michael-denyer/pstack-claude). MIT.
- [Shopify AI Toolkit](https://github.com/Shopify/shopify-ai-toolkit) by Shopify. MIT.

Both are dependencies, not bundled code. This project is not affiliated with Shopify, Cursor or Anthropic.

## Licence

[MIT](LICENSE) © 2026 Sean Porter ([igolabs](https://github.com/igolabs))

# pstack for Shopify: usage guide

Last updated 14 December 2026

## What this is

You describe a task in plain English and pstack picks the right workflow for it. The Shopify layer adds Shopify-specific checks to that workflow, so work is checked against Shopify's own docs and tools before it counts as done.

Three plugins work together, each with one job:

| Part | Job | Made by |
| --- | --- | --- |
| pstack | The workflow: picks a playbook (bug fix, feature, refactor, performance), plans, hands coding to sub-agents, verifies, opens PRs | Lauren Tan, ported by Michael Denyer |
| Shopify AI Toolkit | Shopify knowledge: live shopify.dev search, API schemas, Liquid, GraphQL and extension validators | Shopify |
| pstack-shopify | The glue: playbooks that say when to use the toolkit and which Shopify checks must pass | Sean Porter / igolabs (this repo) |

The playbooks don't copy Shopify's rules. They point to the toolkit, so Shopify keeps that knowledge current. pstack also keeps updating separately from this layer.

## Install (Claude Code on Windows, macOS or Linux)

Install once per computer. You need Claude Code 2.1.292 or later, Node 20 or later, and Git. The commands are the same on every system; only the plugin folder's path changes.

1. **pstack.** Skip this if it's already installed. In Claude Code:

   ```text
   /plugin marketplace add michael-denyer/pstack-claude
   /plugin install pstack@pstack-claude
   ```
2. **Shopify AI Toolkit.** In a terminal:

   ```text
   claude plugin install shopify-ai-toolkit@claude-plugins-official
   ```
3. **Shopify CLI.** In a terminal: `npm install -g @shopify/cli@latest` on any system, or on macOS `brew tap shopify/shopify && brew install shopify-cli`. Then check it with `shopify version`.
4. **pstack-shopify.** In Claude Code, install straight from GitHub:

   ```text
   /plugin marketplace add igolabs/pstack-for-Shopify
   /plugin install pstack-shopify@pstack-shopify
   ```
5. **Restart Claude Code** so the new skills load.

### Installing from a local folder instead

If you want to install from a downloaded copy instead of GitHub, point step 4 at the folder that contains `.claude-plugin/marketplace.json`:

| System | Unzip | Example folder | Command |
| --- | --- | --- | --- |
| Windows | Right-click → **Extract All**. This creates a folder inside a folder with the same name; use the inner one. | `C:\Users\you\code\pstack-shopify` | `/plugin marketplace add C:/Users/you/code/pstack-shopify` |
| macOS | Double-click the zip in Finder. | `~/code/pstack-shopify` | `/plugin marketplace add /Users/you/code/pstack-shopify` |
| Linux | `unzip pstack-shopify.zip -d ~/code` | `~/code/pstack-shopify` | `/plugin marketplace add /home/you/code/pstack-shopify` |

Use the full path; on Windows, use forward slashes. On macOS, dragging the folder into Terminal pastes its path. Keep the folder somewhere permanent, not in Downloads, because Claude Code keeps reading from it.

Or clone it with Git on any system: `git clone https://github.com/igolabs/pstack-for-Shopify.git`.

## Set up each theme or app repo

Run setup once in every Shopify repo. Open a terminal in the repo, start Claude Code with `claude`, then run:

```text
/setup-pstack-shopify
```

It does five things:

1. Checks that pstack, the Shopify AI Toolkit and the Shopify CLI are installed, and tells you what's missing.
2. Detects the repo type. A theme has `config/settings_schema.json` or a `sections/` folder, and an app has a `shopify.app.toml`. Some repos are both.
3. Copies the matching playbooks into `.agents/playbooks/`.
4. Runs pstack's checker to confirm every playbook matches your pstack version.
5. Creates `.claude/skills/verify/`, the skill pstack uses to prove a change works on your development store. It asks you for the dev store's domain.

Then commit `.agents/playbooks/` and `.claude/skills/verify/` so teammates get the same setup. Add `.verify/` to `.gitignore` unless you want test screenshots committed.

**Privacy.** The Shopify toolkit sends usage data to Shopify by default, including search queries, validated code and sometimes your prompt. To turn it off, create an empty `opt-out` file. Do this before using it on client code under NDA.

| System | Command |
| --- | --- |
| macOS, Linux | `mkdir -p ~/.config/shopify-ai-toolkit && touch ~/.config/shopify-ai-toolkit/opt-out` |
| Windows (PowerShell) | `New-Item -Force -ItemType File "$env:APPDATA\shopify-ai-toolkit\opt-out"` |

## Day-to-day use

Describe what you want in plain English. pstack's session hook sends each task to `poteto-mode`, which picks the playbook. The Shopify playbook for that task type is applied on top of it automatically. If routing ever seems off, start the request with "Use poteto-mode to…".

Usage is the same on Windows, macOS and Linux. Open a terminal in the repo (PowerShell, Windows Terminal or Git Bash on Windows; Terminal on macOS; any shell on Linux), run `claude`, and type your request.

**Theme examples**

- Use poteto-mode to add a testimonials section with a block per quote, star rating and optional photo.
- Use poteto-mode to fix the variant picker not updating the price on the product page.
- Use poteto-mode to speed up the collection page; LCP is over 4 seconds on mobile.
- Use poteto-mode to move the hero section's buttons into reusable blocks without changing what merchants see.

**App examples**

- Use poteto-mode to add a checkout UI extension that shows a gift message field.
- Use poteto-mode to build a discount Function: 10% off when the cart has 3 or more items from the Sale collection.
- Use poteto-mode to fix the orders/create webhook failing for draft orders.
- Run the Shopify app submission check before we submit to the App Store.

**What happens on a theme feature, for example:**

1. It maps which templates use the section, its blocks and snippets, and the settings merchants have already saved.
2. It plans the design: what's a block, a section, a snippet or a global setting.
3. A sub-agent writes the code, loading Shopify's `liquid` guidance first and running Shopify's validator.
4. `shopify theme check` must pass.
5. It's verified on your dev store through `shopify theme dev`, with screenshots of each preset, empty state and screen width.
6. A PR is opened that lists check results, screenshots and any setting renames that affect saved merchant data.

You get back what was built, the decisions made, and the evidence. Anything that needs your call is flagged as an open decision, such as a renamed setting or a new access scope.

## Playbooks

Each Shopify playbook adds steps to one of pstack's built-in playbooks. You never pick one by hand; pstack applies it when the task matches.

| Playbook | Builds on | Used for | What it adds |
| --- | --- | --- | --- |
| shopify-theme-feature | Feature | New or changed sections, blocks, snippets, settings, translations | Maps saved merchant settings; Shopify validator; `shopify theme check`; dev-store screenshots of presets, empty states, mobile and desktop |
| shopify-theme-bug-fix | Bug fix | Theme rendering, editor and translation bugs | Reproduce on `shopify theme dev` with matching data; `shopify theme console` to inspect Liquid; common causes to rule out first |
| shopify-theme-perf | Perf issue | Slow pages, Core Web Vitals | Baseline with `shopify theme profile` plus Lighthouse on an unpublished preview; theme-specific suspects |
| shopify-theme-refactoring | Refactoring | Restructuring without visible change | Pins both the storefront (screenshots) and the editor (setting IDs, block types, presets) |
| shopify-app-feature | Feature | Admin UI, UI extensions, theme app extensions, webhooks, Admin API | Correct toolkit topic and API version; `shopify app config validate`; security check; flags new access scopes |
| shopify-function | Feature | Discounts, cart transforms, delivery, payment, validation Functions | Lean input query; `shopify app function build` and `run` against committed test fixtures |
| shopify-app-bug-fix | Bug fix | App, extension, Function, webhook and API bugs | Failing Function input becomes a fixture; API-version, scope and token checks |
| shopify-app-submission | Standalone | App Store pre-submission | Config and security checks, Shopify's `app-store-review` audit, install test; deploys only after you say yes |

They live in `.agents/playbooks/` in each repo. You can edit them to suit your team. Run pstack's checker after editing (see Keeping it up to date).

## Skills you can call directly

Most of the time pstack calls these for you. Type them as slash commands when you want one on its own.

| Command | From | What it does |
| --- | --- | --- |
| `/setup-pstack-shopify` | pstack-shopify | Sets up a repo: playbooks, version check, verify skill |
| `/shopify-verify` | pstack-shopify | Creates or rebuilds the repo's verify skill for the dev store |
| `/shopify-review` | pstack-shopify | Shopify review of a diff: saved settings, translations, Liquid limits, accessibility, performance, scopes, webhooks |
| `/poteto-mode` | pstack | Routes a task to the right playbook |
| `/setup-pstack` | pstack | Turns automatic routing on or off; sets models and reasoning effort per role |
| `/how`, `/why` | pstack | How a piece of code works; why it is the way it is (git history) |
| `/architect` | pstack | Plans a change that crosses function or file boundaries |
| `/interrogate` | pstack | Challenges a design before it ships |
| `/thermo-nuclear-review` | pstack | Strict code review |
| `/unslop` | pstack | Strips filler from writing |
| `/deslop` | pstack | Strips filler from code before commit |
| `/maintain-verification-skill` | pstack | Keeps the verify skill accurate as the theme or app changes |
| `/show-me-your-work` | pstack | Records a local log of the decisions made |

A good habit is to run `/shopify-review` before merging any PR that touches a theme section or an app's access scopes.

## Built-in safety rules

The playbooks keep the agent away from live stores and merchants' data:

- **Development stores only.** Verification runs on `shopify theme dev` or `shopify app dev` against a development store. It never runs on a merchant's live store or the published theme.
- **No publishing or deploying without asking.** For a shareable theme preview, the agent uses `shopify theme push --unpublished`. `shopify app deploy` releases a new version to every merchant with the app installed, so it waits for your yes.
- **Saved settings are protected.** Renaming or removing a setting ID, block type or preset deletes what merchants configured on live stores. This is flagged as a decision for you, never done quietly.
- **New access scopes are flagged.** Each one makes every merchant re-approve the app.
- **You sign in, not the agent.** When a check needs the Shopify admin, the agent asks you to sign in in the browser. It never handles your credentials.
- **Only its own processes.** The verify skill stops only the dev servers it started.

## Keeping it up to date

**Updating pstack.** Run `claude plugin update pstack@pstack-claude`, or turn on auto-update: `/plugin` → **Marketplaces** → `pstack-claude` → **Enable auto-update**. After an update, re-run `/setup-pstack-shopify` in each repo. If pstack reworded a step that a Shopify playbook hooks into, the checker names the playbook and the step. Fix the quoted wording in that playbook, then re-run setup.

**Updating the Shopify toolkit.** It updates itself as a plugin. You don't need to do anything else, because the playbooks only point to it.

**Updating pstack-shopify.** Edit the files in your plugin folder, bump the version in both `.claude-plugin` JSON files, and run `/plugin` to refresh the marketplace. Then re-run `/setup-pstack-shopify` in each repo; the playbooks are copied in, not linked.

**Testing your edits.** From the plugin folder, in Terminal on macOS or Linux, or Git Bash on Windows: `PSTACK=<path to a pstack-claude clone> bash tests/check.sh`. Every line should say `pass`.

## Troubleshooting

| Problem | Fix |
| --- | --- |
| `/plugin marketplace add` fails | Point it at the folder that contains `.claude-plugin\marketplace.json`. After Extract All, that's usually the inner `pstack-shopify` folder. Use forward slashes. |
| `/setup-pstack-shopify` isn't recognised | Restart Claude Code after installing. Check `/plugin` shows pstack-shopify as enabled. |
| Setup says "neither a theme nor an app" | Run it from the repo root, or tell it which you're building: theme, app or both. |
| Checker reports "not in any playbook it extends" | pstack reworded a step. Update the quoted text in the named playbook to match pstack's new wording. |
| The Shopify skill isn't found | Install the toolkit (Install, step 2). Older installs name it `shopify-liquid`, `shopify-admin` and so on; those work too. |
| `shopify` is not recognised | Install the CLI with `npm install -g @shopify/cli@latest` and open a new terminal. |
| Shopify playbooks don't seem to apply | Start the request with "Use poteto-mode to…", and check `.agents/playbooks/` exists in the repo. |

## Sources

- [pstack-claude README](https://github.com/michael-denyer/pstack-claude)
- [Shopify AI Toolkit](https://github.com/Shopify/shopify-ai-toolkit) and [its install docs](https://shopify.dev/docs/apps/build/ai-toolkit)

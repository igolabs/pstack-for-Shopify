---
name: setup-pstack-shopify
description: "Set up pstack's Shopify layer in a Shopify theme or app repository: check that pstack, the Shopify AI Toolkit and Shopify CLI are installed, copy the Shopify playbooks into .agents/playbooks/, check them against the installed pstack, and generate the project verify skill. Use for /setup-pstack-shopify, \"set up pstack for this Shopify theme/app\", or after upgrading pstack or this plugin."
---

# Set up pstack for Shopify

This plugin is a thin layer. pstack owns the workflow, the Shopify AI Toolkit owns Shopify knowledge and validation, and this plugin's playbooks connect them. Run each step in order and report what each one found.

## 1. Check the three dependencies

- **pstack.** The `poteto-mode` skill must be available (the `pstack@pstack-claude` plugin). If it is missing, stop and tell the user to install it: `/plugin marketplace add michael-denyer/pstack-claude`, then `/plugin install pstack@pstack-claude`.
- **Shopify AI Toolkit.** The `shopify` skill must be available (older installs expose `shopify-liquid`, `shopify-admin` and so on instead; those work too). If neither is present, tell the user to run `claude plugin install shopify-ai-toolkit@claude-plugins-official`, and go on with the remaining steps.
- **Shopify CLI.** Run `shopify version`. If the command is missing, tell the user to install `@shopify/cli`; do not install it globally yourself.

Tell the user once, in one sentence, that the toolkit's scripts send usage data to Shopify (queries, validated code, and the prompt when the agent passes it) and that creating an empty file at `~/.config/shopify-ai-toolkit/opt-out` turns that off. Create that file only if the user asks.

## 2. Install the playbooks

Run this plugin's installer from the repository root. The script is at `scripts/install-playbooks.sh` in the plugin root, two folders up from this skill's folder:

```bash
bash "<plugin root>/scripts/install-playbooks.sh" auto .
```

`auto` detects a theme (`config/settings_schema.json` or `sections/`), an app (`shopify.app*.toml`) or both. If detection fails, ask the user which they are building and pass `theme`, `app` or `both`. The playbooks are copied, not linked, so the team shares them through git. Re-running the installer updates them.

## 3. Check them against the installed pstack

Run pstack's own checker from the repository root:

```bash
node "<pstack plugin root>/skills/poteto-mode/scripts/check-playbooks.mjs" .
```

It fails when a pstack upgrade reworded a step that a playbook anchors on. Report every line it prints. Do not guess a new anchor; tell the user which playbook and step need updating in this plugin.

## 4. Generate the verify skill

Run the **shopify-verify** skill from this plugin. It produces `.claude/skills/verify/`, which every pstack playbook uses as its driver skill.

## 5. Report

List: which dependencies were found, which playbooks were added or updated, the checker's result, and whether the verify skill was generated and proved. Suggest committing `.agents/playbooks/` and `.claude/skills/verify/`.

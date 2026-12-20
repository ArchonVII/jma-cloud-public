---
name: cloudflare-ops
description: Use when a project needs Cloudflare DNS, Workers, Pages, R2, D1, KV, Queues, Zero Trust, Access, tunnels, WAF, rulesets, redirects, cache rules, Terraform/OpenTofu, Wrangler, cf-terraforming, Cloudflare MCP, or Cloudflare API work.
---

# Cloudflare Ops

Make Cloudflare agent-operable without handing agents broad production access.
Prefer API/MCP discovery, source-controlled infrastructure, and reviewable
plans over dashboard clicks.

## Default Architecture

- Use Cloudflare MCP/API for discovery, inspection, docs lookup, and narrowly
  scoped non-prod changes.
- Use Terraform/OpenTofu as the source of truth for durable account and zone
  configuration: DNS, Access apps and policies, Zero Trust, tunnels, WAF,
  rulesets, redirects, cache/page rules, reusable groups, and zone settings.
- Use Wrangler for Cloudflare Developer Platform app work: Workers, Pages, R2,
  D1, KV, Queues, bindings, secrets, environments, and deploy config.
- Use `cf-terraforming` only to bootstrap existing dashboard-created resources
  into Terraform/OpenTofu. Do not make it a recurring CI step.
- Use direct Cloudflare API scripts only behind repo-owned wrappers when
  Terraform/OpenTofu or Wrangler is a poor fit.
- Use dashboard browser automation only as a last resort for UI-only gaps, and
  capture the resulting durable state back into source control.

## First Questions To Answer

Before touching config or calling Cloudflare tools, classify the request:

1. Environment: docs/read-only, dev, staging, or production.
2. Resource owner: app repo, dedicated Cloudflare ops repo, or missing source of
   truth.
3. Mutation path: Terraform/OpenTofu, Wrangler, wrapper script, MCP/API, or
   last-resort dashboard.
4. Credential tier: none, read-only, dev write, prod plan-only, or CI prod apply.
5. Rollback: revert PR, `terraform apply` previous config, Wrangler rollback,
   DNS record revert, or documented manual recovery.

If the request is production and the only available path is a local shell token
or dashboard session, stop and produce a PR/plan instead of mutating Cloudflare.

## Workflow

1. Read the project `AGENTS.md` and any repo-local Cloudflare docs.
2. If a dedicated Cloudflare ops repo exists, route durable account config there.
   App repos may still own app code, `wrangler.toml`, Worker source, or Pages
   build config.
3. Use MCP/API/docs to inspect current state and confirm the current Cloudflare
   method. If MCP is unavailable, use official docs plus repo state.
4. Edit source-controlled Terraform/OpenTofu, Wrangler, or wrapper-script files.
   Do not make one-off Cloudflare changes that cannot be reproduced from repo
   state.
5. Run the narrow verification for the lane:
   - Terraform/OpenTofu: `fmt`, `validate`, and `plan`.
   - Wrangler/app work: repo tests plus the relevant `wrangler` dry run,
     preview, or deploy command for the target environment.
   - API wrappers: unit tests or a dry-run/read path, plus command logging.
6. Open a PR with intent, changed resources, environment, token tier, risk,
   rollback, and plan output summary. Use `Closes #<issue>` when an issue
   exists for the work.
7. For production, CI with protected secrets applies after review. Local agents
   may generate plans, but must not apply production changes from their shell.

## Permission Model

| Tier | Agent access | Allowed | Blocked |
| --- | --- | --- | --- |
| Docs only | All agents | Docs, examples, plans | Account data |
| Read-only | Normal sessions | Inspect DNS, Access, Workers, logs, policies | Mutation |
| Dev write | Scoped project lanes | Non-prod zones/apps/tunnels/Workers | Prod, billing, users |
| Prod plan only | Most agents | Terraform/OpenTofu PR and plan | Direct apply |
| Prod apply | Protected CI only | Reviewed apply | Agent shell access |

Token rules:

- Prefer scoped API tokens or OAuth-selected MCP scopes.
- Never use or request the Cloudflare global API key in an agent shell.
- Never store tokens in repo files, prompts, skills, markdown plans, or memory.
- Do not print token values. Refer to environment variable names only.
- Prefer token TTL and client IP restrictions when available.

## MCP Setup Notes

Cloudflare's API MCP server is:

```json
{
  "mcpServers": {
    "cloudflare-api": {
      "url": "https://mcp.cloudflare.com/mcp"
    }
  }
}
```

For Codex, streamable HTTP MCP servers live under
`[mcp_servers.<name>]` in `~/.codex/config.toml` or trusted project
`.codex/config.toml`, and OAuth-capable servers can be logged in with
`codex mcp login <server-name>`.

Do not silently broaden MCP permissions. Start read-only when discovery is
enough; use dev-only write scopes only for explicit dev mutation lanes.

## Project Repo Routing

For app repos such as `C:\jill\hudson-bend`:

- Keep application changes in the app repo.
- Put durable Cloudflare account/zone resources in the Cloudflare ops repo when
  one exists.
- If no Cloudflare ops repo exists yet, produce a bootstrap issue or plan that
  defines the repo layout, import targets, state backend, token tiers, and CI
  apply gates before making production changes.
- For Workers/Pages owned by the app, keep `wrangler.toml`, Worker source, and
  environment config in the app repo, but still gate production deploy tokens.

## Explicitly Forbidden

- Full admin/global API keys in Claude, Codex, Gemini, or subagent shells.
- Production DNS, Access, tunnel, WAF, or ruleset mutations from an interactive
  local agent shell.
- Super Admin dashboard sessions controlled by Playwright/browser automation.
- Dashboard clicks that are not captured into Terraform/OpenTofu, Wrangler
  config, or a reviewed wrapper.
- "Fix it in Cloudflare" without a plan, diff, risk assessment, and rollback.

## Source Links

Use these current references when validating details:

- Cloudflare MCP servers:
  `https://developers.cloudflare.com/agents/model-context-protocol/cloudflare/servers-for-cloudflare/`
- Cloudflare One API/Terraform:
  `https://developers.cloudflare.com/cloudflare-one/api-terraform/`
- Wrangler:
  `https://developers.cloudflare.com/workers/wrangler/`
- Tunnel Terraform guide:
  `https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/deployment-guides/terraform/`
- API token scopes:
  `https://developers.cloudflare.com/fundamentals/api/get-started/create-token/`
- `cf-terraforming`:
  `https://github.com/cloudflare/cf-terraforming`
- Codex MCP:
  `https://developers.openai.com/codex/mcp`

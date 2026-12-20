---
name: browser-backend-check
description: Use when Browser, in-app browser, iab, Chrome browser automation, screenshots, click-through tests, localhost inspection, or local UI verification is needed, especially before relying on browser results or after "Browser is not available".
metadata:
  category: workflow
  triggers: browser, iab, in-app browser, Browser is not available, chrome backend, localhost, screenshots, UI verification
---

# Browser Backend Check

Use this before making browser-dependent claims. Browser plugin installation is
not the same as a live backend registered to the current Codex session.

## Facts

- `browser@openai-bundled` enabled means the plugin and skill are available.
- `iab` or `chrome` available means a live backend is attached to this session.
- `iab` backends are session-scoped. The backend must match the current Codex
  session metadata; stale `codex-browser-use-*` pipes from another session do
  not count.
- Repo onboarding files can require Browser usage, but they cannot provision an
  `iab` backend.

## Preflight

1. If the Browser plugin/skill is available, read and follow it first.
2. In the Node REPL `js` tool, run this check. Replace `<browser-plugin-root>`
   with the current `browser@openai-bundled` plugin root from the skill path or
   plugin list.

```js
const pluginRoot = "<browser-plugin-root>";
const { pathToFileURL } = await import("node:url");
const { setupBrowserRuntime } = await import(
  pathToFileURL(`${pluginRoot}/scripts/browser-client.mjs`).href
);

const report = {
  turn: nodeRepl.requestMeta?.["x-codex-turn-metadata"],
};

try {
  await setupBrowserRuntime({ globals: globalThis });
  report.backends = await agent.browsers.list();
  for (const name of ["iab", "chrome"]) {
    try {
      await agent.browsers.get(name);
      report[name] = "connected";
    } catch (error) {
      report[name] = error?.message || String(error);
    }
  }
} catch (error) {
  report.setupError = error?.message || String(error);
}

nodeRepl.write(JSON.stringify(report, null, 2));
```

## Interpret Results

- `iab` connected: use Browser for local UI verification.
- `chrome` connected: use Chrome only when the task needs user profile,
  cookies, existing tabs, or authenticated browser state.
- `backends: []` or `Browser is not available: iab`: the current session lacks a
  matching backend. Say that plainly and do not blame the repo or config unless
  you have direct evidence.
- `setupError` about trust/native pipe: report Browser setup failure and use a
  fallback. Do not patch plugin cache files as a workaround.

## Fallback Policy

When Browser is unavailable:

- Use repo tests, builds, and typechecks for code validation.
- Use `curl`/HTTP checks for server reachability and basic responses.
- Use standalone Playwright only if it is already installed or installing it is
  appropriate for the repo/task.
- For app-visible work, start the repo-owned dev server and provide the exact
  URL, branch/worktree identity, and what still needs manual visual review.
- In PR bodies or final summaries, write "Browser smoke not run: no connected
  browser backend in this session" when applicable.

## Launcher Guidance

If the work truly requires the in-app browser, restart or open the workspace in
a Codex host that provisions Browser, such as Codex Desktop with:

```bash
codex app <path>
```

Do not assume plain CLI/TUI sessions will always attach `iab`, even when the
Browser plugin and feature flags are enabled.

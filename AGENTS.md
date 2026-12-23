# dsh-file-pop

## Commit messages

Write every commit subject and body in English so the public Git history is accessible to international contributors. Use Conventional Commits: `type(scope): imperative summary` (scope is optional). Keep the subject concise, use an imperative verb, and omit the trailing period. Common types: `feat`, `fix`, `docs`, `refactor`, `test`, `build`, `ci`, and `chore`.

Examples: `fix(tree): preserve expanded folders` or `docs: clarify install steps`.

## Git remotes

Two remotes: `origin` (git@github.com:doubleelec/dsh-file-pop.git, public) and `wechat` (git@git.weixin.qq.com:doubleelec/dsh-file-pop.git, cold backup). Push to both remotes every time: `origin` first, then `git push wechat main`.

## Applying to the live DSH (3080)

Test routing by change kind: **host-affecting changes** (`src/index.ts`, routes/lifecycle) go through the dev profile (3090) first, then ship via `scripts/setup.ps1` (preflight gate mandatory and fail-closed: every declared `@deepseek-ai/*` range must be satisfied by the installed runtime and the web profile root must hold no hoisted `@deepseek-ai/*` copy at a differing version, otherwise it refuses to install — a mismatched hoisted copy shadows the runtime and DSH refuses startup; see global AGENTS.md §9) plus a `dsh web` restart. **Client-only changes may skip 3090** and verify directly on 3080 after `scripts/setup.ps1` + hard-refresh (`Ctrl+Shift+R`) — no `dsh web` restart needed or wanted (it only interrupts live sessions). `-PreflightOnly` runs just the gate. A dev-profile copy that differs from the repo means 3090 tested stale code — re-sync before trusting it. Bundle-installed is never "verified": verification means seen working in the page.

## Publishing to npm

Default dist-tag is `alpha`, not `latest`. Release verification is a four-step gate, in order, none skippable: (1) verified on the dev profile (3090); (2) verified on this machine's web profile (3080); (3) published to `alpha` (`npm publish --tag alpha`); (4) installed and verified in a remote real environment. Only then promote to `latest` (`npm dist-tag add @doubleelec/dsh-file-pop@<version> latest`) on explicit user instruction. A direct-to-`latest` release exposed every user to bugs before verification (e.g. 0.14.0 `duplicate exact route` on reload, fixed in 0.14.1). General release process and test routing: see `DEV.md` “Publishing to npm”.

### Unattended publish (preferred)

A Granular Access Token (scope `@doubleelec`, read+write, 2FA bypass when offered) lives in the user-level `~/.npmrc` as `//registry.npmjs.org/:_authToken=...`; with it the whole release runs inside the sandbox, no terminal window or browser step.

1. **Identity**: run `npm whoami --registry=https://registry.npmjs.org/`; it must print `doubleelec`. Never print, echo or commit the token. On `401`, stop and use the interactive fallback below.
2. **Prepare**: bump `package.json` / `manifest.json` / `dsh.plugin.json` together, finalize `CHANGELOG.md`, then `npm run build`, `npm run typecheck`, `npm test`; all must pass. Also update the version assertion in `test/SettingsView.test.tsx`.
3. **Publish**: set `$env:npm_config_cache = "$PWD/.tmp/npm-cache"` in the same pwsh call, then `npm publish --tag alpha --registry=https://registry.npmjs.org/`. The registry write is the only network step.
4. **Confirm propagation**: poll `npm view @doubleelec/dsh-file-pop versions --json --registry=https://registry.npmjs.org/ --prefer-online` first, then `dist-tags.alpha`. The version list updates before the dist-tag; never re-publish while waiting (a duplicate attempt only errors on conflict).
5. **Record**: commit the release prep, tag `v<version>`, and push the branch and tag to both remotes.

### Interactive fallback (no usable token)

Sandbox `npm publish` cannot complete web auth: the auth URL is redacted (`***`) and the attempt ends in `EOTP`. Write a one-shot script under `.tmp/` (set the cache env var, `cd` to the repo, run `npm whoami`; if `401` run `npm login`; then `npm publish --tag alpha`), launch it with `Start-Process pwsh -NoExit -ExecutionPolicy Bypass -File .tmp/<script>.ps1`, open any printed login/auth URL with `Start-Process '<url>'`, and let the user complete browser authorization (including any human check). Never ask for an OTP or type one. Then poll the registry as in step 4.

## Python / pytest

治理测试统一用 workspace 根的公共 venv 跑:`..\.venv\Scripts\python.exe -m pytest tests/governance -q`(本仓功能测试主力是 Vitest,pytest 只跑 `tests/governance/`)。解释器由调用方选,仓内不写死路径、不建 in-repo venv。原因:机器级 `mkdir-0o700-shim` 只在会话创建时给 workspace 内已存在的 venv 打补丁——裸系统解释器跑 pytest 每次都会留一个删不掉的 `pytest-cache-files-*`(0o700 毒化,沙箱零权限删不动)。本仓需要 pin 第三方包版本时再分家(自建 in-repo venv,插件自动盖住)。

---
name: orbit-wechat-miniapp
description: "Use when implementing or reviewing Orbit WeChat mini program work with Taro and React. Covers personal-subject constraints, AppID/AppSecret handling, Taro build commands, DevTools acceptance, and WeChat-specific evidence."
user-invocable: true
disable-model-invocation: false
---

# Orbit WeChat Mini Program

## Platform constraints

- The account is a **personal-subject** mini program. Do not design around
  phone-number quick verification, enterprise payment, or long-term subscription
  messages.
- AppID is configuration, not a secret. AppSecret is server-only and must never
  appear in miniapp code, `project.config.json`, logs, or git.
- Production request domains need HTTPS and ICP filing. Local DevTools may bypass
  domain checks; that is not production evidence.
- `wx.login` returns a code; the backend exchanges it with `jscode2session` using
  the AppSecret. Never call `jscode2session` from the miniapp.

## Taro conventions

- Framework: React 18 + TypeScript; build target: `weapp`.
- Source in `apps/miniapp/src`; output in `apps/miniapp/dist`.
- Use Taro components (`View`, `Text`, `Button`, ...) and APIs from `@tarojs/taro`.
  No DOM, `window`, `document`, or browser-only libraries.
- `designWidth: 750`; prefer `rpx`-friendly layout values.
- Keep the first screen small; use subpackages before adding large features.
- Do not add a UI framework or global state library without a written reason.

## Commands

```bash
cd apps/miniapp
pnpm install --frozen-lockfile
pnpm build:weapp
pnpm dev:weapp
```

Open in WeChat DevTools:

```bash
make devtools
```

## Evidence

- Build evidence: `create/update frontend-build.log` via `make evidence`.
- Rendering evidence: DevTools screenshot or preview record; a successful build is
  not proof that the page renders correctly.
- Before changing `project.config.json`, confirm whether the change is shared
  configuration or local-only (`project.private.config.json`, gitignored).

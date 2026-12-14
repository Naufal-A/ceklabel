---
name: "CekLabel Design System — Botanical Editorial"
description: "Warm, serene botanical apothecary & editorial wellness design system for CekLabel, pairing unbleached linen paper, deep forest green, soft sage tints, hairline borders, and Fraunces + Plus Jakarta Sans typography."
---

## Overview

CekLabel designed as a calm **Botanical Editorial & Apothecary Wellness** companion: warm linen paper (`#FAF7F2`) with a gentle sage ambient wash, delicate `1px` hairline borders (`#E5DFD5`), soft diffused shadows (`0 4px 20px -2px rgba(27, 67, 50, 0.06)`), deep botanical forest green (`#1B4332`) primary actions, warm terracotta (`#AC462A`) editorial accents, and refined **Fraunces** + **Plus Jakarta Sans** typography. Every ingredient scan, warning badge, and AI insight feels serene, trustworthy, and effortless to read.

## Colors

The palette pairs warm linen (`#FAF7F2`) and crisp white card stock (`#FFFFFF`) with deep botanical charcoal (`#1F2421`) and hairline borders (`#E5DFD5`). Deep forest green (`#1B4332`) anchors primary actions and safe states, soft sage (`#E6F2EB` / `#D8EFE2`) highlights active selections, and terracotta (`#AC462A`) / crimson (`#B91C1C`) provide unmistakable semantic clarity.

```yaml
colors:
  off-white: "#FAF7F2"
  dark-slate: "#1F2421"
  safe-emerald: "#1B4332"
  safe-tint: "#E6F2EB"
  safe-border: "#9AC4AD"
  caution-amber: "#B45309"
  avoid-crimson: "#B91C1C"
  acid-lime: "#D8EFE2"
  acid-ink: "#1B4332"
  cobalt-ink: "#1B4332"
  hairline: "#E5DFD5"
  terracotta: "#AC462A"
  linen-muted: "#F2EDE4"
  light:
    primary: "#1B4332"
    on-primary: "#FFFFFF"
    primary-container: "#E6F2EB"
    on-primary-container: "#133023"
    secondary: "#1B4332"
    on-secondary: "#FFFFFF"
    secondary-container: "#D8EFE2"
    on-secondary-container: "#133023"
    tertiary: "#AC462A"
    on-tertiary: "#FFFFFF"
    tertiary-container: "#FCECE7"
    on-tertiary-container: "#5C1E0E"
    error: "#B91C1C"
    on-error: "#FFFFFF"
    error-container: "#FEE2E2"
    on-error-container: "#450A0A"
    background: "#FAF7F2"
    on-background: "#1F2421"
    surface: "#FAF7F2"
    surface-dim: "#EAE4DA"
    surface-bright: "#FAF7F2"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#F7F3EC"
    surface-container: "#F2EDE4"
    surface-container-high: "#ECE6DC"
    surface-container-highest: "#E5DFD5"
    on-surface: "#1F2421"
    surface-variant: "#F2EDE4"
    on-surface-variant: "#646A66"
    outline: "#E5DFD5"
    outline-variant: "#D6CFC3"
    inverse-surface: "#1F2421"
    inverse-on-surface: "#FAF7F2"
    inverse-primary: "#9AC4AD"
    shadow: "#1B4332"
    scrim: "#1F2421"
    warning: "#B45309"
    on-warning: "#FFFFFF"
    warning-container: "#FEF3C7"
    on-warning-container: "#451A03"
  dark:
    primary: "#9AC4AD"
    on-primary: "#0E241A"
    primary-container: "#1B4332"
    on-primary-container: "#E6F2EB"
    secondary: "#9AC4AD"
    on-secondary: "#0E241A"
    secondary-container: "#1B4332"
    on-secondary-container: "#D8EFE2"
    tertiary: "#F4A28C"
    on-tertiary: "#4A180B"
    tertiary-container: "#7A2D19"
    on-tertiary-container: "#FCECE7"
    error: "#FCA5A5"
    on-error: "#450A0A"
    error-container: "#7F1D1D"
    on-error-container: "#FEE2E2"
    background: "#141815"
    on-background: "#F2EDE4"
    surface: "#141815"
    surface-dim: "#141815"
    surface-bright: "#262D28"
    surface-container-lowest: "#0C0F0D"
    surface-container-low: "#191E1A"
    surface-container: "#1F2520"
    surface-container-high: "#272E28"
    surface-container-highest: "#2F3830"
    on-surface: "#F2EDE4"
    surface-variant: "#272E28"
    on-surface-variant: "#B5BCB7"
    outline: "#3F4741"
    outline-variant: "#2E3530"
    inverse-surface: "#FAF7F2"
    inverse-on-surface: "#1F2421"
    inverse-primary: "#1B4332"
    shadow: "#000000"
    scrim: "#000000"
    warning: "#FCD34D"
    on-warning: "#451A03"
    warning-container: "#78350F"
    on-warning-container: "#FEF3C7"
```

## Typography

CekLabel pairs **Fraunces**—a warm, expressive editorial serif with gentle optical curves—for headlines and section titles with **Plus Jakarta Sans**, a clean humanist sans-serif for effortless body copy and UI controls. **JetBrains Mono** handles step counters, percentages, and tabular metadata.

```yaml
typography:
  headline-lg:
    fontFamily: "Fraunces"
    fontSize: 32px
    fontWeight: 600
    lineHeight: 38px
    letterSpacing: -0.5px
  headline-lg-mobile:
    fontFamily: "Fraunces"
    fontSize: 26px
    fontWeight: 600
    lineHeight: 32px
    letterSpacing: -0.3px
  title-lg:
    fontFamily: "Fraunces"
    fontSize: 20px
    fontWeight: 600
    lineHeight: 26px
    letterSpacing: -0.2px
  title-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: 0px
  body-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 22px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0px
  label-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 13px
    fontWeight: 600
    lineHeight: 18px
    letterSpacing: 0px
  label-sm:
    fontFamily: "JetBrains Mono"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0.2px
```

## Layout & Spacing

Mobile-first single-column editorial layout on a 4px/8px grid with 20px horizontal page margins and a soft sage-to-linen ambient wash backdrop.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 20px
  section: 24px
  page-margin: 20px
```

## Elevation & Depth

Airy apothecary relief: delicate `1px` hairline borders (`#E5DFD5`) paired with soft diffused shadows (`0 4px 20px -2px rgba(27, 67, 50, 0.06)` on cards, `0 2px 8px rgba(27, 67, 50, 0.06)` on pills and compact buttons).

## Shapes

Soft organic geometry: generous `16px` (`md`) and `24px` (`lg`) corners on cards, `12px` (`DEFAULT`) on inputs, `8px` (`sm`) on inner tags, and `9999px` (`full`) on pill chips, tabs, and primary CTAs.

```yaml
rounded:
  sm: 8px
  DEFAULT: 12px
  md: 16px
  lg: 24px
  xl: 28px
  full: 9999px
```

## Motion & Micro-interaction

Snappy, tactile stamp-press interactions: buttons and chips physically depress into their offset shadow (`translate(2px, 2px)`) on active press in 100ms.

```yaml
motion:
  state-change:
    duration: 100ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 200ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
```

## Voice & Content Strategy

Copy stays in clear, friendly, everyday Indonesian—direct and reassuring without medical jargon—while the visual presentation brings bold artistic energy.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html` — `chip-action`, `chip-input`, `chip-with-icon`
- **Tabs** → `@components/tabs.html` — `tabs-horizontal`, `tabs-with-icon`

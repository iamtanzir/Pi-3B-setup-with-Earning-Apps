---
name: Pi-3B Setup with Earning Apps
description: Dark night-lab identity — deep navy field, raspberry-red accent, service chips — for the Pi 3B earning-node project.
colors:
  night-deep: "#0b1220"
  night-mid: "#131c2e"
  night-lift: "#1b2740"
  chip-surface-start: "#1f2c47"
  chip-surface-end: "#24324f"
  raspberry: "#e5484d"
  raspberry-deep: "#b91c2c"
  glow-red: "#ef4444"
  leaf: "#3fb950"
  leaf-deep: "#2ea043"
  seed: "#ffd7d7"
  ink-on-night: "#f8fafc"
  sky-accent: "#7dd3fc"
  chip-pihole: "#fda4af"
  chip-honeygain: "#fcd34d"
  chip-honeygain-stroke: "#f59e0b"
  chip-earnapp: "#6ee7b7"
  chip-earnapp-stroke: "#34d399"
typography:
  display:
    fontFamily: "Segoe UI, Helvetica, Arial, sans-serif"
    fontSize: "62px"
    fontWeight: 800
    lineHeight: "1.06"
  eyebrow:
    fontFamily: "Segoe UI, Helvetica, Arial, sans-serif"
    fontSize: "26px"
    fontWeight: 600
    letterSpacing: "6px"
  label:
    fontFamily: "Segoe UI, Helvetica, Arial, sans-serif"
    fontSize: "19px"
    fontWeight: 600
rounded:
  full: "999px"
spacing:
  grid-cell: "40px"
  page-inset: "70px"
components:
  chip-pihole:
    backgroundColor: "{colors.chip-surface-start}"
    textColor: "{colors.chip-pihole}"
    rounded: "{rounded.full}"
    padding: "9px 24px"
  chip-honeygain:
    backgroundColor: "{colors.chip-surface-start}"
    textColor: "{colors.chip-honeygain}"
    rounded: "{rounded.full}"
    padding: "9px 24px"
  chip-earnapp:
    backgroundColor: "{colors.chip-surface-start}"
    textColor: "{colors.chip-earnapp}"
    rounded: "{rounded.full}"
    padding: "9px 24px"
---

# Design System: Pi-3B Setup with Earning Apps

## Overview

**Creative North Star: "The Night Lab Bench"**

The project lives on a dark electronics bench after hours: a deep navy
work surface, faint graph-paper grid, and one raspberry glowing like a
power LED. Everything else is quiet, mono-spaced-lab inventory — the
services are labeled parts in jars (the chips), not marketing confetti.
The mood is a competent friend's workbench at 1 a.m.: dim, exact, and
honest about what each wire does.

This system is deliberately the opposite of the generic AI-template page:
no cream background, no thin serif with an italic accent word, no
purple-to-blue gradient wash. One strong picture (the berry mark),
one accent color, three labeled service chips.

**Key Characteristics:**
- Near-black blue field with a tonal diagonal lift and a faint 40px grid
- A single saturated accent (raspberry red) rationed to the mark and one terminal period
- Extrabold grotesk headline, widely-tracked sky eyebrow, sentence-case service chips
- Flat surfaces; depth comes from tonal layering and one soft red glow, never drop shadows

## Colors

A night-shift palette: deep blue-black neutrals carrying one hot red,
with the three services told apart by small saturated chip pairs.

### Primary
- **Raspberry** (#e5484d → #b91c2c gradient): the berry mark, the headline's terminal period, and the Pi-hole chip stroke. The brand accent — rationed, never a background fill at large scale.
- **Glow Red** (#ef4444 at 35% opacity): radial halo behind the mark only. Not a text or UI color.

### Secondary
- **Leaf** (#3fb950 / #2ea043): the mark's two leaves only. Never used for chrome, links, or status.

### Neutral
- **Night Deep** (#0b1220), **Night Mid** (#131c2e), **Night Lift** (#1b2740): the background gradient stops, dark → light diagonal.
- **Chip Surface** (#1f2c47 → #24324f): gradient fill inside service chips.
- **Ink on Night** (#f8fafc): headline text on the dark field (contrast ≈ 15:1 on Night Deep).
- **Sky Accent** (#7dd3fc): the eyebrow/kicker line only.

### Service identity (chip text / stroke pairs)
- **Pi-hole:** text #fda4af on stroke Raspberry #e5484d
- **Honeygain:** text #fcd34d on stroke #f59e0b
- **EarnApp:** text #6ee7b7 on stroke #34d399

### Named Rules
**The One Berry Rule.** Raspberry red appears only in the mark, the
headline's final period, and the Pi-hole chip stroke. If red shows up
anywhere else, it is a bug.
**The Chip Pair Rule.** A service is identified by its text+stroke pair
on the shared dark chip surface — never by inventing a new hue family
or background tint per service.

## Typography

**Display / Eyebrow / Label Font:** Segoe UI, Helvetica, Arial, sans-serif
— a system grotesk stack, chosen because the banner must render
identically from SVG on any OS. Character: bold, tight, utilitarian;
no second display family, no italic accent words.

### Hierarchy
- **Display** (800 weight, 62px at banner scale, line-height 1.06): the two-line headline. Ink on Night, with the final period in Raspberry.
- **Eyebrow** (600 weight, 26px, +6px tracking, uppercase): "RASPBERRY PI 3B" in Sky Accent above the headline.
- **Label** (600 weight, 19px): service names inside chips, centered, sentence case.

README body copy inherits GitHub's markdown typography — it is
documentation, not a branded surface, and gets no display tokens.

## Layout

- Banner canvas is 1280×400 (3.2:1). Text block inset 70px from the left; focal mark centered right (cx 1010, cy 175).
- A 40px square grid overlay sits on the field at 4.5% white — texture, not structure. Content never aligns to it mechanically.
- Vertical rhythm on the banner: eyebrow → headline (two lines) → chip row, ~34px gaps.
- Social-preview reuse: the same banner centered on a 1280×640 Night Deep card (`assets/banner-social.png`). Serve PNGs for social cards — GitHub does not accept SVG there, and the GitHub mobile README viewer may skip SVG entirely.

## Elevation & Depth

Flat, with tonal layering instead of shadows. The field is a three-stop
diagonal gradient (#0b1220 → #131c2e → #1b2740); the only glow is a soft
radial Raspberry halo (Glow Red at 35%) behind the mark.

**Shadow Vocabulary:** none — there are no box-shadows in this system.
Do not add drop shadows to chips, cards, or the mark.

## Shapes

- Chips are full-radius pills (`rounded.full`) — the only rounded rectangles in the system.
- The canvas field itself is a sharp rectangle; no rounding on containers.
- The mark is an organic berry silhouette with two leaves and cream seed dots (#ffd7d7 at 90%).
- **No rounded-square icon tiles.** Services are named by word-chips, never by generic icon squares above headings.

## Components

### Service Chip (signature component)
A dark pill that labels one service: chip-surface gradient fill, 1px
service stroke at 60% opacity, 19px semibold centered label in the
service text color, ~9px vertical / ~24px horizontal padding.
Variants differ *only* by their text/stroke pair (Pi-hole pink-on-raspberry,
Honeygain amber-on-amber, EarnApp mint-on-green) — anatomy is identical.
No hover state exists in print/banner contexts; future web chips get a
state treatment (see Do's and Don'ts) without changing the anatomy.

### Hero Lockup
Sky eyebrow, then the extrabold two-line headline in Ink on Night ending
in a single Raspberry period ("Earning Apps."). The period is the logo's
full stop — never add a second accent word or italicize an accent word.

### Raspberry Mark
Stylized berry: Raspberry→Raspberry Deep vertical gradient body, cream
seed ellipses at 90% opacity, two-tone Leaf→Leaf Deep leaves, sitting in
the Glow Red halo. Never recolor, outline, or place it on a light field.

## Do's and Don'ts

**Do**
- Keep the field Night Deep or darker; put Ink on Night text only on it (contrast ≈ 15:1).
- Ration raspberry to the mark, the final period, and the Pi-hole stroke (One Berry Rule).
- Identify services by their chip text/stroke pair (Chip Pair Rule).
- Ship PNG for social previews and anywhere SVG rendering is unreliable (`assets/banner.png`, `assets/banner-social.png`); keep `assets/banner.svg` as the editable source and regenerate PNGs with `scripts/make_banner_png.py`.
- Keep Bengali+English voice in docs; keep banner text in English grotesk.

**Don't**
- Don't introduce purple-to-blue gradients, cream backgrounds, thin serifs with italic accents, or Inter-everything — that is the generic default this identity exists to avoid.
- Don't nest cards in cards, put gray text on colored chips, or place rounded-square icon tiles above headings.
- Don't add drop shadows, second accent hues, or recolor the berry mark.
- Don't set headline type below banner label scale for legibility theater — if it doesn't fit at 19px label / 62px display proportions, redesign the lockup.
- Don't invent earnings claims, counts, or testimonials in visuals (see PRODUCT.md "Evidence on Hand").

# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

## Users

Primary: a home/hobbyist user with a spare Raspberry Pi 3B who wants one
always-on box for network-wide ad blocking (Pi-hole) and passive bandwidth
earning (Honeygain + EarnApp) — typically following the guide
copy-paste from a Windows PC or phone over SSH, in Bangladesh
(Asia/Dhaka) or similar home-lab contexts, often with little or no prior
Linux experience. Secondary: self-hosters evaluating this repo as a
reference setup for Pi 3B-class hardware.

## Product Purpose

One trustworthy, beginner-proof, copy-paste setup for turning a
Raspberry Pi 3B into a headless earning node: USB-boot from an SSD,
Raspberry Pi OS Lite 64-bit, Pi-hole in Docker, Honeygain in Docker
(amd64-emulated), EarnApp as a native systemd service, plus monitoring
and maintenance tooling. Success means a first-time user completes the
setup without bricking USB boot or getting their IP/account flagged,
and every service is still running correctly after an unplanned reboot.

## Positioning

The mechanism a generic Pi-hole/Honeygain tutorial cannot truthfully copy:
Pi 3B-specific correctness that was verified against official docs —
one-time OTP USB-boot programming, *persistent* amd64 emulation that
survives reboot (qemu-user-static + binfmt-support, not a one-off
registration), Pi-hole v6 env configuration for Docker bridge DNS, and
the official Honeygain CLI flags — combined with an explicit
no-bypass, terms-compliant stance on bandwidth-sharing anti-fraud
systems. The differentiator is audited reliability, not feature count.

## Operating Context

Headless Pi (no monitor after first boot), administered over SSH
(`<user>@pi3b-server.local` or router-assigned IP). Router DHCP/DNS
settings point clients at the Pi. Daily interaction is the
`~/check-all-services.sh` health script plus container logs; weekly
apt/docker maintenance and backups per the README. The repo itself is
authored on Windows and deployed to Linux/arm64. Timezone Asia/Dhaka.

## Capabilities and Constraints

- Hardware floor: Raspberry Pi 3B, 1 GB RAM, 5V 2.5A supply, SATA SSD on
  a USB adapter; the Pi 3B's own USB ports are USB 2.0-speed.
- Honeygain ships amd64-only images → QEMU/binfmt emulation must persist
  across reboots; memory limit 512M (raise if OOM-killed).
- EarnApp requires a 64-bit OS (native arm64) and a genuine residential
  connection; VPN/proxy/VPS use and multiple accounts violate its terms.
- Honeygain anti-fraud blocks VPN/proxy/datacenter IPs, duplicate
  `-device` names, and multi-account IPs. This project never ships
  detection-bypass tooling.
- Credentials live only in a gitignored `.env` on the Pi; the repo
  contains placeholders only.
- Open decision: no web dashboard/landing page exists yet. Any future
  web surface is a new design surface governed by DESIGN.md, not
  retrofitted into the guide.

## Brand Commitments

Project name: **Pi-3B Setup with Earning Apps**. Confirmed assets:
`assets/banner.svg` / `assets/banner.png` (README header) and
`assets/banner-social.png` (repo social-preview card) — visual identity
is recorded in DESIGN.md. Voice: plain, say-what-breaks honesty
(including "this cannot be bypassed" and "earnings are cents, not a
salary"); bilingual touches (Bangla) in the README are intentional.
Referral links for Honeygain/EarnApp are disclosed in the README and
are the project's monetization.

## Evidence on Hand

- `README.md` — the audited step-by-step guide (Parts 1–9, troubleshooting)
- `scripts/setup.sh` — one-command deploy (syntax- and YAML-verified)
- `scripts/make_banner_png.py` — banner PNG regeneration from SVG
- `assets/banner.svg`, `assets/banner.png`, `assets/banner-social.png`
- `LICENSE` (MIT, © 2026 A.K.M. Tanzir Ahmed)
- Verified against upstream docs: Honeygain Docker Hub page, EarnApp
  help center (Linux/Raspberry Pi install + command reference), Pi-hole
  v6 Docker/docs configuration

Absences not to fabricate: no earnings figures, testimonials, user
counts, dashboard screenshots, or performance benchmarks exist — future
copy must not invent them.

## Product Principles

1. Copy-paste must work: every command is tested or doc-verified before
   it ships; beginner runs it verbatim.
2. Reboot-proof beats clever: persistence (boot services, binfmt,
   log rotation) is checked for every component.
3. Verify against the official source, not memory: service flags and
   env vars come from Honeygain/Pi-hole/EarnApp docs.
4. Honest terms compliance: no anti-cheat bypasses, no invented
   earnings — credibility is the brand.
5. Low-resource first: every choice (ZRAM, log limits, memory caps)
   respects the Pi 3B's 1 GB RAM and USB 2.0 bus.

## Accessibility & Inclusion

No formal standard is established for the current (markdown/terminal)
surfaces. Constraint for any future web surface: WCAG 2.2 AA —
including the banner palette's contrast pairs in DESIGN.md — and
usable at Pi-dashboard sizes on phones (the user's checking device).

---

_Compiled from repository evidence (README, scripts, banner assets) on
2026-12-23 without a live interview round, per Impeccable init rules
for headless runs. Review with the maintainer and correct any inference
before treating it as confirmed._

# MoveProof — Product Brief

**Project ID:** moveproof-2026-02-24
**Date:** 2026-02-24
**Source:** research-lead (autonomous run, 2026-02-24 batch)
**Quinn scores:** Problem 86/100 · Solution 86/100

---

## What It Does

MoveProof is an iOS app for renters. Photograph any section of your lease → AI flags risky, unusual, or landlord-favorable clauses in plain English and tells you what to push back on before signing.

---

## Problem

Most renters sign leases they don't understand. Legal language is deliberately opaque; a standard lease is 20–30 pages of terms most people skip. Hidden clauses cause real financial harm: surprise move-out fees, automatic renewal traps, liability for pre-existing damage, illegal entry terms. Legal review costs $200–500/hr. No affordable alternative exists. The only current option is "Google this clause" — which requires knowing which clauses to worry about.

---

## Target Users

- Young renters (22–35) signing apartment leases in new cities
- People moving for the first time without parental guidance
- Serial renters who have been burned before by surprise lease terms
- Anyone relocating for a job who's signing a lease remotely and can't tour the place

---

## Core Features (MVP)

- **Clause scanner** — photograph any page of a lease, AI extracts and analyzes visible text
- **Flag system** — each flagged clause gets: plain-English summary, risk level (High / Medium / Low), and "what to ask your landlord"
- **Common clause library** — pre-loaded explanations for the most common risky lease terms (auto-renewal, security deposit limits, subletting bans, early termination fees)
- **Scan history** — save scans per lease/address
- **Free tier** — 5 scans total (typically covers 1 full lease review); paywall for ongoing use

---

## Business Model

Freemium → One-Time Purchase (or subscription)

- **Free:** 5 total scans (enough for one full lease review)
- **Paid:** $9.99 one-time — unlimited scans, save unlimited leases, share report with roommates
- **Alt model:** $3.99/mo — for people who move frequently or manage multiple properties
- **Revenue thesis:** 44M renters in the US. ~10M sign a new lease each year. Even tiny conversion rate = large addressable market. Strong seasonal spike in May–August (peak moving season). Word-of-mouth in friend groups moving to same city.

---

## App Name

**MoveProof** — moveproof.com (verify availability)

Rationale: "Move" = moving/renting. "Proof" = protect yourself, bulletproof your move. Also implies document proof/evidence. Clear, slightly legal-sounding without being cold.

---

## Tech Stack

DEFAULT iOS — see docs/core/platform/ios/tech-stack.md

Architecture note: Similar to LeanPick but with document OCR as input. Edge function needs to handle both:
1. Image → OCR text extraction (Vision framework or ML Kit)
2. Extracted text → clause analysis (LLM)

Consider: two-stage edge function or client-side OCR (Apple Vision framework) → text → edge function for analysis.

---

## Platform & Scope

**Platform:** iOS
**Estimated stories:** 40–50

---

## Notes

- **OCR quality is the hardest engineering problem** — lease photos vary wildly (bad lighting, skewed angle, wrinkled paper). Client-side Apple Vision framework is free and solid; use it to preprocess before sending to edge function.
- **Liability framing:** "This is educational, not legal advice." Must be prominent. Not a lawyer substitute — a comprehension tool.
- **Seasonal timing:** Launch before peak moving season (April–May) for maximum organic traction.
- **Shareability:** A "lease risk report" that can be shared with a roommate or partner is a natural viral loop — one user = two potential installs.
- **Expand to employment contracts** post-launch — same architecture, second user segment.

# Marketing

**Purpose:** help the right people find the app, understand it in seconds, and keep using it.

**Marketing owns** the app's name, tagline, description, brand, audience and films. It recommends direction from research, and later from data. **The product owner** gives final approval. **Design** makes the assets. **Engineering** builds the website and the app.

## Goals

Each goal gets its own spec: purpose, goal, what we know, plan, who does what, and how we know it's done. Specs are written when the work is about to start, not all at once.

| # | Goal | Done when | Depends on | Spec |
|---|---|---|---|---|
| 1 | **Name:** one we can own and people can find | Reserved in App Store Connect, with no conflict found | Nothing | Kept privately |
| 2 | **Positioning:** the right audience, tagline and description | 4 of 5 people in each group say "this is about me" and can explain it back | Nothing. Runs alongside 1 | `Positioning.md` |
| 3 | **Brand:** one consistent look and voice | Design has made the core assets from the brand spec | 1 | `brand-spec.md` |
| 4 | **Website:** somewhere to send people | Home, support and privacy pages are live | 1, 2, 3 | Next |
| 5 | **Short films:** one per long film | Both are exported for each social app after the 1.0 release | 1, 4, release | Kept privately |
| 6 | **Beta:** learn whether people plan better | 20 to 30 testers have used it for two full weeks | A TestFlight build, 4 | To write |
| 7 | **App Store page:** turn visitors into users | Page, screenshots and pre-order are approved | 1, 2, 3, 6 | To write |
| 8 | **Analytics:** decide from evidence | We can answer the five questions below every month | 4, 7 | To write |

**The five questions analytics must answer**

1. Where do people find us? *(website, App Store Connect)*
2. Do they download after seeing the page? *(App Store Connect)*
3. Do they add, start and finish a task on day one? *(beta survey, later the app)*
4. Do they come back in week four? *(App Store Connect)*
5. Do they finish the weeks they plan? *(the app, only with opt-in counts and never task text)*

## Files

- [`brand-spec.md`](brand-spec.md): how we look and sound outside the app
- [`Positioning.md`](Positioning.md): who it's for, and how it differs from other apps
- [`Promo/`](Promo): films and their direction

Other working files are kept outside this repository.

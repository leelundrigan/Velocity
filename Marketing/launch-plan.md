# Velocity launch plan: website, short films and first posts

**Owner:** Marketing · **Status:** Proposal for the product owner · **Updated:** December 28, 2026

## 1. The approach

**The app comes first.** Marketing does only what the release needs, or what helps us learn from real people. A bigger campaign starts when there's something to download.

## 2. Website: yes. Separate waitlist: no

**Three small pages are enough.** Apple requires a support link and a privacy policy link for an App Store release, so two of them are needed anyway.

| Page | Contents |
|---|---|
| **Home** | Headline, one sentence, one button, Dana's film, three app screens with one line each, "Free" |
| **Support** | A contact email and answers to common questions |
| **Privacy** | What the app stores, where it's kept, and anything Apple or iCloud handles |

**Why no waitlist:** it means storing people's email addresses, explaining that in the privacy policy, and writing to them later. Apple's own tools do the same job, and people end up with the app instead of a promise.

**One button that changes over time**

| Stage | Button | Goes to |
|---|---|---|
| Now | None. "Coming soon to iPhone" | Nowhere |
| Beta | **Join the beta** | TestFlight public link |
| App approved, before release | **Pre-order on the App Store** | App Store page |
| Released | **Download free** | App Store page |

**If you want to promote it before the beta,** we should reconsider a waitlist. Otherwise, wait.

## 3. End card for every film

Show the web address instead of a stage: **Velocity · Do great work. Know when you're done. · [web address]**

The website changes as the app moves from beta to release, and **the films never need a new end card.** Change all of them once, after the name and address are settled.

## 4. Interactive demo: not in the first version

A demo is a second version of the app to build, test and keep up to date. A 10-second silent clip of Dana's re-plan does most of the job.

**Later, if the page gets visitors but few downloads,** build one tiny demo: a full week, one new task, one drag. People see what gets bumped and decide what matters. Design's prototypes are a good starting point.

## 5. Short films

One per long film, vertical, cut from the finished footage. **Make them after the 1.0 release,** as separate exports for social and ads (product owner, December 28). Instagram, TikTok and YouTube cover parts of the top, bottom and right side with their own buttons, so check each app's current safe area before laying out captions.

**Dana, about 25 seconds**

| Seconds | Moment | Line |
|---|---|---|
| 0–3 | "She keeps asking if Mom's coming" | (none) |
| 3–6 | Her full week, and Robert's message | My week was already full. |
| 6–12 | The deck lands. She drags the costume back to the top | Ella comes first. |
| 12–14 | "Tell her Mom's coming" | (none) |
| 14–17 | Costume finished. "She won't take it off" | (none) |
| 17–20 | The ring closes and the bar turns green | And I finish my week. |
| 20–22 | "Front row. Saved you a seat" / "Walking in now" | (none) |
| 22–25 | End card | |

**Maya, about 27 seconds**

| Seconds | Moment | Line |
|---|---|---|
| 0–5 | "so, friday?" "like, a date?" Her dots, then silence | (none) |
| 5–7 | Eight assignments | It's Sunday night, and everything is due. |
| 7–11 | Her week, sized and in order | So this is my week. |
| 11–13 | "it's a date" | (none) |
| 13–18 | Pause. "is it friday yet?" Resume. Exam finished | (none) |
| 18–21 | The ring closes and the bar turns green | (none) |
| 21–24 | "i'm outside. sorry, i'm early" / "i'm ready" | (none) |
| 24–27 | End card | |

An App Store preview is a separate job. Apple limits it to 30 seconds and expects footage of the app itself, so record it once the app is ready.

## 6. What Marketing needs

**From the product owner**

- The final name, after App Store and trademark checks
- A web address. A free GitHub Pages address works to start
- A contact email for support
- Whether the GitHub repo is public

**From Design**

- Logo lockups for light and dark, and marketing exports of the icon
- A one-page layout for Home that follows the brand spec, for phone and desktop
- App Store screenshots, from Marketing's outline
- A social preview image

**From Engineering**

- The website, as simple static pages with no tracking or cookies
- A beta build in TestFlight, with a public link
- A demo account or sample data that matches Dana's week, for screenshots
- Facts for the privacy page: what's stored, where, and what syncs

## 7. Order of work

| When | What | Why |
|---|---|---|
| **Now** | Check the name. Show both films to 3 to 5 people like Dana and Maya | Free, and everything else depends on them |
| **Now** | Agree on the brand spec | Stops assets being made twice |
| **Before the beta** | Three web pages, contact email, end card | Gives the beta somewhere to live |
| **Beta** | TestFlight link, first Reddit post, 20 to 30 testers | Real feedback while it can still change the app |
| **Before release** | App Store page, screenshots, pre-order, nomination to Apple at least three weeks ahead | Needed for release |
| **After release** | Short films, paid ads, interactive demo, more films | Only if people stay |

**If time runs short, cut in this order:** social posts, pre-order. **Don't cut** the name check, the beta testers, the support and privacy pages or good App Store screenshots.

## 8. Reddit: r/ProductivityApps

**The rules, as reported by sites that track them:** self-promotion once a month, with at least 10 karma earned in that community. Weak "Feedback Wanted" posts get removed. Read the live rules before posting. r/productivity bans self-promotion completely.

**So start now by joining in.** Comment on other people's posts for a few weeks, with no mention of Velocity. Then post when there's a beta to try, because "try it" gets better feedback than "watch my ad."

**Draft post.** Edit it so it's true and sounds like you:

> **I kept planning 30 things a week and finishing 12, so I built an app that plans around the 12**
>
> I'm a solo developer. Every Sunday I'd plan a perfect week, and by Friday half of it had rolled over.
>
> Velocity looks at how much you actually finished over the last three weeks and shows how much of your list fits this week. When something new comes up, you see right away what gets bumped, and you decide the order. It never rearranges your list.
>
> It's free, for iPhone, and in beta: [link]
>
> I'd love to know:
> 1. After adding five tasks, was it clear why some moved to next week?
> 2. Would you size your tasks, or is that one step too many?
> 3. What would make you stop using it after a week?

- Replace "30" and "12" with your real numbers.
- Attach a 10-second clip of the re-plan, not a full film.
- Say it's yours, and answer every comment on the first day.

## 9. The repo

```
marketing/
  marketing-spec.md
  brand-spec.md
  launch-plan.md
  brand/
    Velocity-Avatar-Ben.svg, .png
    Velocity-Avatar-Sam.svg, .png
  promo/
    Velocity-Video-Direction.md
    long/
      Velocity-Promo-Dana-Final.mp4
      Velocity-Promo-Maya-Final.mp4
    short/
    readme/
      Velocity-Promo-Dana-README.mp4
      Velocity-Promo-Maya-README.mp4
```

- **README video:** GitHub's limit for videos attached on a free plan is 10 MB, and both final films are larger. Use the README copies, about 7.5 MB each. Edit the README on github.com and drag the file in, so it plays on the page.
- **Which film:** Maya (changed from Dana on December 28). People on GitHub want to see how the app works, and hers shows more of it: pasting a list, sizing tasks, due dates, Focus mode and a finished week. Dana is still the lead everywhere else.
- **If the repo is public,** say in the license that the name, logo, films and pictures aren't covered by the code's license.

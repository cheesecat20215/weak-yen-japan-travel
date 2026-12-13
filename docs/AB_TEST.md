**English** | [한국어](AB_TEST.ko.md)

# 🧪 A/B test design: does "run a Japan promotion as soon as the yen is cheap" really lift bookings?

> An experiment design that **tests the pattern found in the analysis (visitors react most in the same month the yen gets cheaper) as an actual marketing action**.
> Numbers come from [`analysis/ab_test_plan.py`](../analysis/ab_test_plan.py); results are in [`data/ab_test_plan.json`](../data/ab_test_plan.json).

💡 **In plain words:** split users at random into two groups, send only one group "the yen is cheap right now + a Japan hotel coupon", and check over two weeks whether Japan bookings really went up.

## 0. At a glance

| Item | Detail |
|---|---|
| Question | During a weak-yen period, does sending a Japan promotion lift Japan bookings versus not sending one? |
| Groups | **A holdout** (business as usual) vs **B weak-yen promotion** (FX card + Japan hotel coupon) |
| Primary metric | **Japan hotel/flight booking conversion within 14 days** of assignment |
| Minimum lift to detect (MDE) | **+10%** relative (e.g. 2.0% → 2.2%) |
| Users needed | **80,638 per group**, **161,276 in total** (assuming a 2% baseline) |
| Duration | **4 weeks** at 50,000 newly eligible users a week, plus 14 days to read the result |
| Can it run now? | **Yes.** The November 2026 rate (844.6 won per 100 yen) is below the cheapest-20%-of-five-years threshold (905.4 won) |

---

## 1. Why this test: analysis → hypothesis

💡 **In plain words:** the analysis can only say things "moved together". Only an experiment can show that "if we act, the outcome changes".

| What the analysis found | What the experiment checks |
|---|---|
| Yen −10% ↔ visitors **+13–16%** (elasticity −1.16 to −1.40) | When the whole market moves, **can our promotion add anything on top?** |
| The response peaks **in the same month** and halves within six months | Does sending **right away** in a weak-yen period matter? |
| Share elasticity −0.68: about half the effect is **demand switching from other destinations** | When Japan bookings rise, **do other destinations fall?** (guardrail) |
| The link is **association, not causation** | Random assignment establishes **causation** |

## 2. Hypotheses

- **Null H0:** the 14-day Japan booking conversion is the same with and without the weak-yen promotion.
- **Alternative H1:** the two conversion rates differ (two-sided, leaving room for the promotion to hurt).
- **Expectation:** B beats A by at least 10% in relative terms.

## 3. Design

💡 **In plain words:** decide who is in the test, how they're split, and what each group sees.

| Item | Design | Why |
|---|---|---|
| Unit | **User** | If one person sees both versions, the comparison gets mixed |
| Eligibility | Users who searched or saved Japan in the last 90 days and opted in to push or email | Sending to uninterested users buries the effect and only raises unsubscribes |
| Assignment | 50:50 at random by hashing `user_id` | The same person always lands in the same group, reproducibly |
| Stratification | Has / hasn't travelled to Japan before | Stops the groups from differing by chance |
| A holdout | Regular marketing only (no weak-yen message or coupon) | The "did nothing" baseline |
| B promotion | An FX card ("100 yen = ___ won now, in the cheapest 20% of five years") + a Japan hotel coupon | The analysis result turned into an action |
| Trigger | The monthly average rate is in **the cheapest 20% of the previous 60 months** | A fixed level ("800 won") loses meaning over time; computed with no look-ahead |

### How often does the trigger fire? (2016-01 to 2026-11, 131 months)

| Measure | Value | Meaning |
|---|---|---|
| Months inside the weak-yen zone | **34 months** (about 26%) | About three months a year when the test can run |
| Times the rate **entered** the zone | **5** (0.46 a year) | 2017-12, 2022-04, 2023-05, 2024-10, 2026-08 |
| Months at least 3% cheaper than the month before | **8 months** (0.73 a year) | Shorter signals are rare too |
| Now (2026-11) | 844.6 won < threshold 905.4 won | **Inside the zone**: the test can start now |

→ The moment a weak-yen period starts comes about once every two years, so waiting for it is too slow. Phase 1 runs **while the weak-yen period lasts**, and timing (immediate vs delayed) moves to phase 2.

## 4. Metrics

💡 **In plain words:** one primary metric decides the winner; guardrail metrics check that winning didn't break something else.

| Type | Metric | Role |
|---|---|---|
| ⭐ Primary | **Japan booking conversion** within 14 days (users who booked ÷ users assigned) | The single number that decides the result |
| Secondary | Alert click-through, Japan booking value per user, coupon redemption | Explain why it won or lost |
| 🛡️ Guardrail | **Total booking conversion** (Japan + other destinations) | If Japan rises only as much as Southeast Asia falls, the company gains nothing (share elasticity −0.68) |
| 🛡️ Guardrail | Alert unsubscribe rate | Make sure alert fatigue doesn't cost long-term customers |
| 🛡️ Guardrail | Booking cancellation rate | Check people aren't booking for the coupon and then cancelling |

## 5. Sample size and duration (power analysis)

💡 **In plain words:** work out in advance how many people are needed so a real effect isn't missed (80% power). Detecting a small effect takes far more people.

Settings: two groups, significance level α 0.05, 80% power, two-sided, comparing two proportions.

![Sample size](img/ab-sample-size-en.png)

**Users needed per group**

| Baseline ＼ minimum lift | +5% | **+10%** | +15% | +20% | +30% |
|---|---|---|---|---|---|
| 1% | 636,916 | 163,004 | 74,105 | 42,607 | 19,744 |
| **2%** | 315,161 | **80,638** | 36,650 | 21,067 | 9,758 |
| 3% | 207,909 | 53,182 | 24,165 | 13,887 | 6,429 |

**Why +10%:** the market-wide effect (yen −10% → +13–16%) happens with or without a promotion. The experiment measures **what the promotion adds on top**, which will be smaller. Lifts below +10% are unlikely to cover the coupon cost, so +10% is the smallest lift worth detecting. Detecting +5% would take 315,000 users per group.

**Duration** (2% baseline, +10%, 161,276 users in total)

| Newly eligible users per week | Time needed |
|---|---|
| 20,000 | 9 weeks |
| 50,000 | 4 weeks |
| 100,000 | 2 weeks (run at least two weeks anyway, because of day-of-week effects) |

The primary metric is final 14 days after the last assignment. The weak-yen period may end before then, so check how far the rate is from the threshold before starting.

⚠️ The 2% baseline and the weekly user counts are **assumptions**. Replace them with the real service's last 90 days of data and recompute: `python analysis/ab_test_plan.py`

## 6. Analysis plan (fixed in advance)

💡 **In plain words:** changing the rules after seeing the result lets you manufacture the answer you wanted. So write down how the analysis will be done **before starting**.

1. **SRM check (sample ratio mismatch):** the split is 50:50; if the actual group sizes are off by more than chance would allow (chi-square test p < 0.001), the assignment has a bug. Find the cause before looking at results.
2. **Primary test:** two-proportion z-test with a 95% confidence interval. Report "B is ___ points, or ___% in relative terms, above A" with its interval.
3. **CUPED (variance reduction):** use each user's bookings in the 90 days before assignment as a covariate, to detect smaller differences with the same number of users. Use it if the sample falls short.
4. **No peeking:** checking the p-value every day and stopping the day it dips below 0.05 sharply inflates false positives. Wait until the planned sample is reached.
5. **Segments are exploratory:** splitting by past Japan travel and so on is only for finding the next hypothesis, never for deciding the result.

## 7. Decision rules

| Result | Decision |
|---|---|
| Primary metric B > A (significant) + all guardrails fine | ✅ **Adopt**: send the promotion automatically in every weak-yen period |
| Primary metric B > A, but total bookings don't rise | ⚠️ Demand only **moved** to Japan while coupon costs rose. Hold off; retest the FX card without a coupon |
| No difference on the primary metric | ❌ Don't adopt. "The market effect is real, but our promotion adds nothing" is a meaningful result too |
| Unsubscribes rise significantly | ❌ Don't adopt. Redesign with lower frequency or a narrower audience |

## 8. Phase 2: timing test (immediately vs four weeks later)

The analysis says the response is strongest in the same month, so it's tempting to compare **sending right away vs four weeks later**. But:
- The rate **enters** the weak-yen zone only 0.46 times a year, and drops 3% or more in a month only 0.73 times a year, so chances to experiment are rare.
- Three groups need more users, and two comparisons mean splitting the significance level (Bonferroni, α 0.025). Under the same assumptions that takes **97,653 per group**, about **290,000** in total.

→ After phase 1 confirms the promotion itself works, run B (immediate) vs C (four-week delay) at the next zone entry (or the next 3%+ drop).

## 9. What about at our current scale? (honestly)

💡 **In plain words:** with no users, an A/B test isn't possible. Knowing that from the numbers in advance is a skill too.

- Splitting 100 landing-page sign-ups into two groups of 50, with a 20% alert click-through, could only detect a difference of **+129%** relative or more. In practice an A/B test is impossible.
- So for now I'll only **measure the funnel** (visit → explore the dashboard → sign up for alerts → click an alert → affiliate booking) to see where people drop off, and use this design **after partnering with a travel app or OTA, or once there are tens of thousands of users**.

## 10. Risks and mitigations

| Risk | Mitigation |
|---|---|
| Novelty effect (people react only at first) | Look at the effect in week 1 and the final week separately |
| Seasonality and holidays | A and B run **over the same period**, so they cancel out; but don't generalize the result to other seasons as is |
| The weak-yen period ends mid-test | Check the distance between the rate and the threshold (bottom 20% of the previous 60 months) before starting; if it ends, analyse up to that point only |
| Coupon cost | Check that the gain in booking value per user exceeds the coupon cost |
| Opportunity cost of the holdout | If the promotion works, group A misses out. So fix the duration in advance and roll out to everyone as soon as it ends |

---

🎤 **Interview line:** "I turned the analysis finding, that people react to a weak yen in the same month, into a holdout A/B test. Detecting a +10% lift on a 2% baseline needed about 80,000 users per group, and I set 'cannibalization' (Japan up, other destinations down) as a guardrail. I also showed with the numbers that it isn't feasible at our current scale, so I'm starting with funnel measurement."

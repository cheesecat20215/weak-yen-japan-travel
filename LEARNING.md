**English** | [한국어](LEARNING.ko.md)

# 📚 Learning notes — concepts used in this project

## 1. Elasticity

💡 **In plain words:** "when A moves 1%, by what % does B move?" Here: **when the exchange rate moves 1%, by what % do Japan visitors move?**

- Elasticity −1.40 = yen 1% pricier → visitors −1.4%; yen 10% cheaper → about +16% (0.9^−1.40 − 1)
- |elasticity| > 1 means "sensitive", < 1 means "insensitive"

🎤 **Interview line:** "Elasticity is %-change over %-change, so it's unit-free — I use it to explain how much an external factor like price or FX moves demand."

## 2. Log-log regression

💡 **In plain words:** take logs of both sides and the slope *is* the elasticity.

- log(visitors) = a + b × log(rate) → b is the elasticity
- Logs treat 1.0M → 1.1M and 100K → 110K as the same 10% change

🎤 **Interview line:** "To compare periods of very different scale I worked in logs, so the slope reads as an elasticity."

## 3. Year-over-year differencing — the key choice here

💡 **In plain words:** comparing "this September vs last September" automatically removes **seasonality** and **level shifts between eras** (LCC boom, post-COVID structure).

- ⚠️ A first model on levels gave **+1.5** — "pricier yen, more trips", which makes no sense.
  - Cause: in 2016–2018 the yen was pricey but **low-cost carriers** made trips surge; the trend masked the FX effect (**confounding**).
- With YoY changes, the post-2024 elasticity became clear: **−1.40 (R² 0.61)**.

🎤 **Interview line:** "My first model had the wrong sign, so I suspected trend confounding and used YoY differences to strip out seasonality and structural shifts."

## 4. Lag analysis

💡 **In plain words:** to see how many months later people react, I re-ran the regression with the rate leading by 0–6 months.

- Result: **strongest in the same month (1.40), down to 0.60 by month 6**
- Why: Japan trips are short and close, so the booking-to-departure window is short

🎤 **Interview line:** "Comparing lags showed the response is immediate, so I recommended launching Japan promotions without delay when the yen weakens."

## 5. Separating the "switching" effect with share

💡 **In plain words:** to tell "more travel overall" from "choosing Japan instead of elsewhere", I also estimated elasticity on **Japan's share of all departures**.

- Visitor elasticity −1.40 vs share elasticity −0.68 → **about half the effect is travelers switching destinations**

🎤 **Interview line:** "Analyzing share as well as volume split the weak-yen effect into new demand versus destination switching."

## 6. Isolating shocks (structural breaks)

💡 **In plain words:** the boycott (from 2019-07), COVID (2020-03 to 2022-09) and the visa-free reopening (2022-10 to 2023-03) swing the numbers regardless of FX, so I excluded them from the elasticity and **reported their size separately**.

- Boycott: −62% YoY on average over 6 months; COVID low: 10 visitors in 2020-06; back to 2018 levels by 2023-07

## 7. Association ≠ causation

- Elasticity means "moved together". Route expansions or social-media trends may have overlapped.
- The dashboard says so, and the simulator is labeled **"based on the past relationship, not a forecast"**.

## 8. Batch vs real-time

💡 **In plain words:** real-time means "watching constantly"; batch means "collecting and processing at set times".

- Bank of Korea reference rates come out once a day → a daily batch is enough, at near-zero cost.
- Match the refresh cadence to **how often the data changes** and **how often decisions are made**; travel decisions take weeks.

🎤 **Interview line:** "The source changes daily and decisions are weekly, so I chose a daily batch over costly real-time."

## 9. Primary/replica (formerly master/slave)

💡 **In plain words:** split the database into one machine for writes and several for reads, so heavy read traffic is shared out when writes are few.

- Writes (INSERT) go only to the primary. Replicas receive copies automatically. App and dashboard reads (SELECT) hit the replicas.
- Caveat: replication lags slightly, so just-written data may not show on a replica immediately.
- AWS RDS and Google Cloud SQL both create read replicas in a few clicks.
- Overkill at this project's scale; adopt it **when reads outgrow one database**.

🎤 **Interview line:** "Reads vastly outnumber writes in this service, so I sketched a primary/replica setup to spread reads — and I can explain the threshold at which it stops being overkill."
## 10. Incremental collection + scheduled GitHub Actions

💡 **In plain words:** instead of re-downloading everything, fetch **only the last few days onward** and append it. GitHub's free runners do this **every weekday at a set time**.

- `fetch_ecos_fx.ps1` re-fetches from 3 days before the CSV's last date, so late corrections are picked up. Existing dates are overwritten, so **running it twice gives the same result** (idempotent).
- `.github/workflows/daily-fx.yml` runs weekdays at 18:00 KST, and rebuilds and commits the dashboard only when there is new data.
- The API key lives in **GitHub Secrets** (`ECOS_API_KEY`), never in the code.

🎤 **Interview line:** "I made collection incremental and idempotent, then scheduled it with GitHub Actions, so the dashboard stays current at zero cost."
## 11. Resilience: Multi-AZ · read replicas · PITR · disaster recovery (RTO/RPO)

💡 **In plain words:** decide in advance, per failure type, **how fast** service comes back (RTO) and **how much data** is lost (RPO).

| Safeguard | What it protects against | Common confusion |
|---|---|---|
| 🛟 Multi-AZ standby | DB server or data-center failure → auto failover in 1–2 min, zero loss | **Can't serve reads** (standby only) |
| 📖 Read replica | Spreading read load | Async, a few seconds behind → **not a backup** |
| 💾 PITR (point-in-time restore) | Accidental deletes | Replicas copy the delete too, so you need this |
| 🗾 Cross-region snapshot | Whole-region outage | Recovery takes hours, up to a day of data lost |
| 🪣 Raw archive in S3 | The DB is corrupted entirely | With raw data, the DB can always be rebuilt |

🎤 **Interview line:** "Replication buys availability and backups buy recovery, so you need both; I set RTO/RPO per failure type and placed Multi-AZ, PITR and cross-region snapshots accordingly."
## 12. Prioritization: impact × effort matrix, difference-in-differences, nowcasting

💡 **In plain words:** when there's a lot to do, start with **high impact, low effort (top-left)**.

- **Impact × effort matrix:** four boxes — ⚡ quick wins / 🏔️ big bets / 🧹 fill-ins / 🤔 later. The roadmap page (`dashboard/roadmap.html`) places all 12 items.
- **Difference-in-differences (DiD):** subtract the change for Taiwan/Hong Kong visitors, who faced the same weak yen, to isolate the Korea-specific effect — a step from "moved together" toward "closer to causal".
- **Nowcasting:** stats arrive 2–3 months late, so estimate **this month** from signals visible now (FX, search volume). Not the same as long-range forecasting.

🎤 **Interview line:** "I ranked improvements by impact × effort to ship quick wins first, and planned to strengthen causal claims with a control-group (DiD) comparison."
## 13. Security basics: defense in depth, least privilege, secrets management

💡 **In plain words:** don't rely on one lock — use **several layers**. Give each part **only the keys it needs**, and keep keys **in a vault outside the code**.

- **Defense in depth:** edge (WAF, HTTPS) → front door (auth, rate limits) → app (IAM) → network (private subnet) → data (encryption). If one layer fails, the next still holds.
- **Least privilege:** the read API uses a read-only DB user, so even if it's breached it can't change data.
- **Secrets management:** API keys and DB passwords live in GitHub Secrets / AWS Secrets Manager and are fetched only at run time — never in code or logs.
- **Data minimization:** store only the channel token and threshold that alerts need, and delete them on unsubscribe.
- See the **Security tab** and the 🔒 marks on the architecture page.

🎤 **Interview line:** "Instead of heavy security tooling, I layered least privilege, secret separation, a private database and encryption to get solid baseline security for about $10 a month."
## 14. Explain tech choices as "purpose → reason → alternatives"

💡 **In plain words:** don't just list tool names. Say **what it's for → why this one → how it compares**. That comparison is the **trade-off**.

- Example: Lambda **bills only for run time**, which suits a collector that works a few minutes a day — but its **15-minute limit** rules out heavy training.
- Example: today the data lives in **CSV files in Git**, not a database. A few hundred rows don't justify a DB; move to MariaDB once there are users.
- The **Tech stack tab** on the architecture page covers 21 tools by purpose, reason, alternatives and cost.

🎤 **Interview line:** "I chose tools to fit the scale and budget, not the trend: $0 today with GitHub Actions and CSV, plus a clear trigger for moving to Lambda and MariaDB once users arrive."
## 15. Competitive analysis and positioning: "Does someone already do this for free?"

💡 **In plain words:** before building, find **services that already solve the same problem**, and check **what they give away free and how big they are**. The **open space** left over is where you can stand.

- **Include substitutes:** a yen alert app competes not only with other alert apps but with **exchange apps like Toss and Travel Wallet**, which bundle alerts and exchange for free.
- **Positioning map:** plot competitors on two axes (covers FX / covers flight and hotel prices) and the **empty quadrant** appears → a "total trip cost index".
- **Unit economics:** work backwards from commission per booking (~₩7,500) × conversion rate to the **user scale** you'd need.
- **A sober verdict is a deliverable too:** deciding **not** to do something, with evidence ("weak business, strong portfolio"), is part of the analyst's job.

🎤 **Interview line:** "Once I counted substitutes, I found yen alerts were already free. So I narrowed to the empty spot on the positioning map, a total trip cost index, and chose to validate demand with a landing page before building an app."

## 16. Correlation and p-values: "Do they really move together?"

💡 **In plain words:** the correlation **r** shows how closely two numbers move together, from **−1 to +1**. The further from 0, the stronger the link; negative means one goes up as the other goes down. The **p-value** is "the chance of seeing this much by luck if there were really no link".

- **In this project:** 30 months from 2024-04 to 2026-09, YoY changes in the rate (KRW per 100 JPY) and in visitors → **r = −0.78, p < 0.001**. The lower KRW per 100 JPY (the cheaper the yen), the higher visitor growth.
- **An easier comparison:** in the 11 months the yen was cheaper than a year earlier, visitors averaged **+27.7%**; in the 19 pricier months, **+9.3%**, about 3×. Anyone gets it without statistics.
- **How it differs from elasticity:** elasticity (slope −1.40) says "**how much**"; correlation says "**how reliably** they move together". In a simple regression, r² = R² (0.61).
- **A control period:** 2016–2019 gives r −0.17, p 0.27 → indistinguishable from chance. Showing that the link can differ by period makes the analysis more credible.
- **Caveat:** correlation ≠ causation. Seasonality is removed (same-month comparisons), but other factors such as fuel surcharges and low-cost seats remain.

🎤 **Interview line:** "I didn't stop at the slope: a correlation of −0.78 and its p-value showed it wasn't chance, and I translated it into a comparison anyone can grasp: cheaper-yen months +28% vs pricier months +9%."
## 17. Reproducing it in SQL + Python (DuckDB · statsmodels)

💡 **In plain words:** **recompute the numbers from scratch with different tools** and check they come out the same. It catches calculation mistakes and shows you can work in the tools the job uses.

- **SQL (DuckDB):** an analytics database that reads raw CSVs with SQL, no server needed. `JOIN`s line up FX, visitors and departures by month, and a **self-join to the same month a year earlier** builds the year-over-year changes. Source: [`analysis/sql/`](analysis/sql/)
- **Python (statsmodels):** computes the regressions (OLS) and correlations (scipy). [`analysis/reproduce.py`](analysis/reproduce.py), with results in the [`analysis/reproduce.ipynb`](analysis/reproduce.ipynb) notebook.
- **Result:** **all 18 metrics** used on the home page and in the talk **match the PowerShell results**. GitHub Actions reruns this check on every push.

🎤 **Interview line:** "I reproduced the original calculation independently in SQL and Python, confirmed all 18 metrics matched, and put that check in CI so I'd know right away if a number broke."

## 18. Robustness: "Does the conclusion survive other windows and a trend?"

💡 **In plain words:** **deliberately change the conditions** and recompute, to make sure the result doesn't depend on one choice you made. It's the answer to "Did you cherry-pick?"

- **Other start months:** for any start from 2023-10 to 2025-03 the elasticity is **always negative**, and **no** 95% interval crosses zero. Starting from July 2024 onward it settles near **−1.16** → a conservative reading is "10% cheaper yen → about **+13%** visitors". The +16% (−1.40) in the talk sits at the upper end.
- **Why starting in late 2023 inflates it to −1.7 to −2.7:** the comparison months fall in the reopening period (2022-10 to 2023-03), which inflates growth rates. That's why the analysis starts in April 2024.
- **Rolling 18-month windows:** they move between −0.8 and −1.5, but all stay clearly below zero.
- **Controlling for the recovery trend:** adding a time trend leaves it at **−1.42**, and the trend isn't significant (p 0.36) → an answer to "isn't this just the COVID recovery?"
- **HAC (Newey-West) standard errors:** neighbouring YoY months share 11 months, so they aren't independent (**autocorrelation**). HAC is a standard error that allows for that overlap. With 30 months and 12 lags it can itself be unstable, so to be conservative I use **the wider** of the OLS and HAC intervals (−1.83 to −0.97).

![Robustness checks](docs/img/robustness-en.png)

🎤 **Interview line:** "Across 18 different start months and every 18-month window the elasticity stayed negative, and with a recovery trend it held at −1.42. So rather than '+16%', I say '**+13–16%**, and the direction is solid'."
## 19. A/B test design: power, MDE, guardrails, SRM, CUPED

💡 **In plain words:** a way to **act on the "they move together" finding and confirm causation**: split users at random, change something for one group only, and compare. Design doc: [docs/AB_TEST.md](docs/AB_TEST.md)

| Concept | Plain explanation | In this project |
|---|---|---|
| **Holdout** | A group that deliberately gets nothing new | A: no weak-yen promotion |
| **MDE (minimum detectable effect)** | The smallest difference the experiment can detect | +10% relative (2.0% → 2.2%) |
| **Power** | The chance of not missing an effect that's really there | 80% |
| **Power analysis** | Working out the users needed from the MDE, power and significance level | 80,638 per group |
| **Guardrail metric** | Checks whether winning broke something else | Total bookings (cannibalization), unsubscribes, cancellations |
| **SRM** | A 50:50 split whose group sizes come out oddly uneven → a sign of an assignment bug | Stop and investigate if chi-square p < 0.001 |
| **CUPED** | Uses pre-assignment behaviour to cut variance, detecting smaller differences with the same users | Bookings in the 90 days before assignment |
| **Peeking** | Checking the p-value daily and stopping when it's significant → more false positives | Wait for the planned sample |

- **Key finding:** the rate *entered* the weak-yen zone only 5 times in 11 years (0.46 a year), so waiting for that moment would make the test take years. Phase 1 therefore runs **while the weak-yen period lasts**, and the timing comparison moves to phase 2.
- **An honest limit:** a 100-person landing page can only detect lifts of +129% or more, so an A/B test is impossible → start with funnel measurement.

🎤 **Interview line:** "I designed the finding as a holdout A/B test, calculated it needs about 80,000 users per group, and set cannibalization of other destinations as a guardrail. I also showed with the numbers that it isn't feasible at our scale."

## 20. Retrospective: learned · fell short · improved · next

💡 **In plain words:** when a project ends, don't only list what went well. Sort it into four boxes: **what you learned, what fell short, what you already fixed, and what you'll do next**. Retro page: [dashboard/retro.html](dashboard/retro.html)

| Box | Plain meaning | This project |
|---|---|---|
| 📚 **Learned** | Habits to keep | The period changes the answer; state a number with its range and limits |
| 😅 **Fell short** | Limits, stated honestly | No user data, only 30 months, few control variables |
| 🔧 **Improved** | Fixes actually made after review | SQL + Python reproduction (18 metrics match), robustness checks, A/B design |
| 🚀 **Next** | Prioritised next actions | 100-person landing-page funnel, total trip cost index, control-group comparison |

- Improvements come from **finding the weaknesses first**. The SQL/Python reproduction and robustness checks here both started from asking "what's weak about this?"

🎤 **Interview line:** "I measured the yen–Japan travel link as a range and automated it, admitted that having no user data is the main limit, and used competition and sample-size math to decide that demand validation comes before an app."

## 21. Growth split: "Did the market grow, or did our share?"

💡 **In plain words:** Japan trips = **all trips abroad (market)** × **Japan's share**. Split the growth into those two pieces to see where it came from. Dashboard chart ②.

| Period | Japan trips | Market (all trips abroad) | Share | Reading |
|---|---|---|---|---|
| 2024 | +26.7% | +26.3% | 30.0% → 30.1% | 🌊 Almost all **market recovery** after COVID |
| 2025 | +7.0% | +3.0% | 30.1% → 31.2% | ⚖️ About half market, half share |
| Jan–Sep 2026 | +22.1% | +2.0% | 30.5% → 36.6% | 🎯 **About 90% of the gain came from share** |

- Because it is a product, **logs** make the pieces add up exactly: ln(trip change) = ln(market change) + ln(share change).
- The same frame in growth work: revenue = users × revenue per user, sign-ups = visits × conversion rate. First ask **"did volume grow, or did the rate?"**
- The KPIs are split by role too: **outcome** (Japan trips) · **growth driver** (share) · **sensitivity** (elasticity with a 95% range) · **leading indicator** (today's rate).

🎤 **Interview line:** "When I split Japan travel into market × share, about 90% of the 2026 gain came from share, so I proposed tracking share as its own KPI."

## 22. Dashboard design: one widget = one question

💡 **In plain words:** a dashboard is a **list of questions**, not a pile of charts. Each widget's title states the question it answers, and no number appears twice.

| Widget | Question | One-line answer |
|---|---|---|
| 📌 Three KPIs | Where are we now? | Outcome (Japan trips) · growth driver (share) · sensitivity (elasticity) |
| ① Correlation chart | How much? | Cheaper-yen months +27.7% vs pricier +9.3% |
| ② Growth split | Where from? | Share gains drove 2026 |
| ③ Lag chart | When? | Peak in the same month; measure within 0–2 months |
| ④ Elasticity by period | Always? | Not distinguishable from 0 before 2019 → period-specific |

- **Overlap check:** write down every number; if one appears twice, keep it in one place. Put questions, not numbers, in titles.
- **The robustness chart (④)** shows first where my conclusion could be wrong. If a 95% range bar crosses 0, I can't claim a relationship for that period.
- I removed the forecasting tool (the what-if slider), because it could look like applying a past relationship straight to the future.

🎤 **Interview line:** "I designed the dashboard around four questions (how much, where from, when, always?) with one answer per widget, and the last widget shows the periods where my conclusion doesn't hold."

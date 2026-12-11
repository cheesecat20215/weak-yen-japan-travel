# Presentation script: when the yen gets cheaper, how much does Japan travel grow?

> Target **8 min 25 s** (allowed 7–9 min, under 8:30) + Q&A
> Timing: the Korean script is about 1,960 spoken syllables ≈ **7 min 15 s** (4.5 syllables/s) + about **1 min 10 s** of screen changes and pauses
> Order: **① Topic & problem → ② Data & method → ③ Key insights → ④ Dashboard demo → ⑤ Retrospective**
> 💡 In plain words: **why → how → what we learned → show it live → look back**.
> 🎤 **Talk screen: [dashboard/talk.html](../dashboard/talk.html)** (🎤 Talk in the menu). Click tabs 01–05 at the top or press →. Tab 04 (dashboard demo) contains the live home and dashboard pages.
> Notation: 🖱️ = on-screen action, ⏱️ = running time, **bold** = stress

| Part | Screen | Time | Length |
|---|---|---|---|
| ① Topic & problem | 🎤 Talk 01 | 0:00–1:15 | 1 min 15 s |
| ② Data & method | 🎤 Talk 02 | 1:15–2:45 | 1 min 30 s |
| ③ Key insights | 🎤 Talk 03 | 2:45–5:00 | 2 min 15 s |
| ④ Dashboard demo | 🎤 Talk 04 (Home → Dashboard) | 5:00–6:50 | 1 min 50 s |
| ⑤ Retrospective | 🎤 Talk 05 (🔍 two Show panels) → ☁️ Travel album | 6:50–8:25 | 1 min 35 s |

---

## ① Topic & problem: why this topic, and whose problem is it (⏱️ 0:00–1:15)

💡 In plain words: start with who gains when "I'm going to Japan because the yen is cheap" becomes a number.

🖱️ Start with tab **01 Topic & problem** of the 🎤 Talk screen

> Hello. Today's topic is **"When the yen gets cheaper, how much does Japan travel grow?"**
> We hear "the yen is cheap, so I'm going to Japan" all the time. From January to September this year, **8.07 million** Koreans visited Japan, **up 22%** on last year.
> But that saying is a **feeling**. Nobody puts a number on how much trips rose, or when.
>
> The people this hurts are **marketers at travel agencies and airlines**. They know to run promotions when the yen is cheap, but without knowing **how big the effect is and when to act**, they can't set a budget.
> It's a problem for travellers too: an exchange rate on its own doesn't tell you **whether now is a cheap time**.
> So I set two questions: **how much did trips rise, and when do people react?**

---

## ② Data & method: what data, and how it was handled (⏱️ 1:15–2:45)

💡 In plain words: two datasets, one line on automation, three analysis steps.

🖱️ Press → for **02 Data & method** (top: data flow, bottom: three analysis steps)

> There are two datasets.
> First, the **won–yen rate from the Bank of Korea API**. GitHub Actions fetches it **automatically every weekday at 6 p.m.**
> Second, **monthly Korean visitor numbers from the Japan National Tourism Organization**. They come out two to three months late, so I update them **by hand**.
> Rows for the same date are overwritten, so a rerun gives the same result, and running it costs **nothing a month**.
>
> The analysis had three steps.
> 1. **Compare with the same month last year.** Travel rises every summer and holiday, so this removes seasonality.
> 2. **Split the period.** During the 2019 boycott and 2020 COVID, travel collapsed regardless of the exchange rate. So I analysed the **30 months from April 2024**, after demand returned to normal.
> 3. Calculate the **elasticity**: by how many percent visitors change when the rate moves 1%.
>
> I first did the calculations in PowerShell. Looking back, I **recomputed them in SQL and Python** and confirmed that all 18 metrics match.

---

## ③ Key insights: what the project revealed (⏱️ 2:45–5:00)

💡 In plain words: read the five cards left to right as "what → so what", then close the competition part in one sentence.

🖱️ Press → for **03 Key insights** (five cards)

> The project taught me five things.

🖱️ Card 1 (+16%)

> First, **when the yen got 10% cheaper, trips to Japan rose by about 16%.** The elasticity is −1.40, and the exchange rate alone explains **61%** of the change in visitors.
> But recomputing with 18 different start months gives **13 to 16%**, so I state it **as a range, not a single number**. And it is **association, not causation**.

🖱️ Card 2 (0 months)

> Second, **the reaction is strongest in the same month and falls below half within six months.**
> So my answer for marketers is: **"act in the month the yen drops."**

🖱️ Card 3 (−0.17)

> Third, this didn't always hold. For **2016 to 2019**, the same method gave a correlation of −0.17, **no different from chance**. Back then, the growth of low-cost carriers mattered more.
> **Which period you study changes the answer**: that was my biggest lesson.

🖱️ Card 4 (31.8%)

> Fourth, the market is already large. Japan's share of Korean trips abroad went from **23.8% to 31.8%**, or **about one in three**.

🖱️ Card 5 (80k) → the yellow "Competition in one line" strip below

> Fifth, could this become a service?
> Looking at competitors, apps like Toss and Travel Wallet already offer FX alerts **for free, with currency exchange included**. The one open space was a **total trip cost index combining FX, flights and hotels**.
> To prove the effect with an A/B test, I'd need **80,000 users per group**, and today there are none.
> So my conclusion is: **"before building an app, gather 100 people on a landing page to validate demand."** Competition only matters once a service launches, which is a long way off, so I'll stop there for today.

---

## ④ Dashboard demo: clicking through a user scenario (⏱️ 5:00–6:50)

💡 In plain words: follow the screens through the eyes of one person thinking about a Japan trip next month.

> Now let's use it. The user is **an office worker thinking about a trip to Japan next month**. They have one question: **"Is now a good time to go?"**

🖱️ Press → for **04 Dashboard demo** → step ① "Check today's yen" on the left (the live home page on the right)

> On the home page, **today's yen** is on the right. Today 100 yen is **819 won**, **12.6% cheaper than the five-year average**.
> The **travel value index** below it is a reference point: "if past patterns hold, visitors could be this much higher." **It is not a forecast.**

🖱️ Click step ② "Is it real? Scatter"

> If they wonder "do people really travel more when it's cheap?", they look at the chart below. Each dot is a month: **the cheaper the yen got, the more Japan trips grew.** The correlation is −0.78.

🖱️ Click step ③ "Dashboard · growth split"

> The dashboard splits this growth to show **where it came from**. Japan trips equal all trips abroad times Japan's share, and **about 90% of this year's gain came from share, not the market**.

🖱️ Click step ④ "Lag chart" (the chart on the right is outlined)

> Their second question is **"when?"** The lag chart shows that **the reaction is strongest in the same month** and fades after that. So to measure an effect, look at **a 0–2 month window**.

🖱️ Click step ⑤ "What-if slider" → slowly move the slider on the right to the left

> Finally, they move the slider. If the yen gets cheaper, the visitor change implied by past patterns **updates instantly, with its 95% range**.
> So in three clicks this user has an answer: **home says "it's cheap now", the chart says "people really do go", and the slider says "this is how much difference it makes".**

---

## ⑤ Retrospective: learned, fell short, improved, next (⏱️ 6:50–8:25)

💡 In plain words: one line per box, but **show** "What I improved" with the two 🔍 Show panels (about 15 s each).

🖱️ Press → for **05 Retrospective**

> Finally, a look back.
> **What I learned:** the period you choose changes the conclusion, and a number is only trustworthy when you state its **range and limits** alongside it.
> **What fell short:** there is **no user data**. With public statistics only, I couldn't see the funnel and retention that growth analysis is built on, and the sample is only 30 months.
> **What I improved** is easier to show than to tell.

🖱️ Click **🔍 Show** on item 1 of "What I improved" → SQL + Python panel

> I took the numbers I first produced in PowerShell, **shaped the data in SQL and recomputed everything in Python** from scratch. As the table in the middle shows, **all 18 metrics match**, and as on the right, **GitHub re-checks it automatically** whenever the code changes.

🖱️ Press **Esc** → click **🔍 Show** on item 3 → A/B test panel (click +5%, then back to +10%)

> I also **designed an A/B test** for "does a promotion during a weak yen raise bookings?" Detecting a move from 2% to 2.2% needs **80,000 people per group**; a smaller +5% would need 310,000. With no users yet, the conclusion is to **measure the funnel before running an A/B test**.

🖱️ Press **Esc**
> **What's next:** measuring **step-by-step conversion from visit to booking** with a 100-person landing page, and building the total trip cost index.

🖱️ Click **Close with the travel album** at the bottom right (last 10 seconds)

> What I wanted to show is not a single number but **the process of asking a question, measuring it with data, and deciding whether to build now**.
> I'll take my next photo in Japan, when the yen is cheap. Thank you.

---

## 🙋 Expected questions

| Question | Answer (under 30 s) |
|---|---|
| Is this causal? | No. It is **association**. Comparing with the same month last year removes seasonality, but fuel surcharges, seat capacity and holidays aren't controlled for. A next step is a control-group comparison with Taiwanese and Hong Kong visitors to Japan. |
| Why start in April 2024? | To isolate the FX effect, I start **after demand returned to normal** following the boycott and COVID. Across 18 different start months the effect stayed between 13 and 16%. |
| Why 819 won in one place and 844.6 won in another? | 819 is **today's daily rate**; 844.6 is the **November monthly average** used in the analysis. Stating the basis more clearly on each screen is still on my list. |
| Is the data really automatic? | Yes. **GitHub Actions calls the Bank of Korea API every weekday at 18:00.** Visitor statistics come out late, so those are manual. |
| So did the project fail? | The result is **confirming with data, before building anything,** that it's still weak as a business. Saving time and money with that call is part of a growth analyst's job. |
| What would you measure next? | Step-by-step conversion on the landing page: **visit → use slider → sign up for alerts → click alert → affiliate booking**, fixing the biggest drop first. |

---

## ✅ Pre-talk checklist

- [ ] Open the **🎤 Talk screen (talk.html)** in **Korean**, browser zoom 100%, full screen (F11)
- [ ] Check the menu shows **🎤 Talk** (if not, press Ctrl + F5)
- [ ] Check that the dashboard charts load (charts need internet)
- [ ] Move the slider once beforehand
- [ ] In 05 Retrospective, open both 🔍 Show panels once beforehand (Esc closes them)
- [ ] Short on time: skip card 4 (market) in ③ and the trend-chart line in ④ (saves about 25 s)
- [ ] Time to spare: show the competitor table in ③ for 10 more seconds

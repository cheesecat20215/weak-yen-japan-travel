# Presentation script: When the yen gets cheaper, how much does Japan travel grow?

> Order: **🏠 Home → 📊 Dashboard → ⚔️ Competition** · about **9 minutes** + Q&A
> 💡 In plain words: **conclusion first → evidence (data) → a sober verdict → next steps**.
> Legend: 🖱️ = on-screen action, ⏱️ = running time, **bold** = stress this
> Same content as the slide speaker notes (source: `docs/script_notes.json`).

---

## 0. Opening (⏱️ 0:00–0:30)

🖱️ Start with the home page on screen

> Hi everyone. My topic today is **"When the yen gets cheaper, how much does Japan travel grow?"**
> We often hear "the yen is cheap, so let's go to Japan." I wanted to measure **how big that effect really is, in numbers.**
> If travel agencies and airlines know **when and how strongly** the exchange rate moves demand, they can **time their marketing**.
> I'll go in this order: **the conclusion on the home page, the evidence on the dashboard, and on the competition page, whether it would work as a service.**

---

## 1. 🏠 Home: the conclusion first (⏱️ 0:30–3:35)

💡 In plain words: one screen shows what I found and that the data pipeline really runs.

🖱️ Point to the big **+16%** on the left

> Let me start with the conclusion. Since April 2024, **when the yen got 10% cheaper, Korean visitors to Japan rose by about 16%.**
> This relationship is called elasticity, and it's **−1.40**: a 1% move in the exchange rate went with a 1.4% move in visitors, in the opposite direction.
> Why 16% and not 1.4 times 10, which is 14%? For a big move like 10%, the effect **compounds one percent at a time**, which gives about 16%. I recomputed it with 18 different start months: the direction never changed, and the size stayed between 13 and 16%.

🖱️ The "Today's yen" card on the right

> On the right is **today's yen**. Today 100 yen costs **819 won**, **12.6% cheaper** than the five-year average of 937 won.
> I don't type this in by hand. It's pulled **automatically from the Bank of Korea API every weekday at 6 p.m.**
> The "travel value index +21%" below **applies the elasticity to today's rate divided by the five-year average**. It's a reference: if the past pattern holds, visitors could be about that much higher. **It is not a forecast.**

🖱️ The KPI row

> Four key numbers:
> - From January to September this year, **8.07 million** Koreans visited Japan, **up 22.1%** on the same period last year.
> - Japan's share of Korean trips abroad rose **from 23.8% to 31.8%**, so roughly **one in three** Koreans travelling abroad goes to Japan.
> - Running all of this costs **$0 a month**.

🖱️ Scroll down to the "Is it real?" scatter

> But is this a real relationship? I plotted each of the 30 months as a dot. **Further right means the yen was cheaper than a year earlier; higher means more people went to Japan.**
> The dots rise to the right. The correlation is **−0.78** and the p-value is **below 0.001**, so it's hard to put down to chance.
> In plain words: in months the yen got cheaper, visitors rose **27.7%** on average; in months it got pricier, **9.3%**, about a **3×** gap.
> For comparison, the same check on **2016 to 2019** gives a correlation of **−0.17** and a p-value of **0.27**, which can't be told apart from chance. Back then, **the growth of low-cost carriers** seems to have mattered more than the exchange rate.

🖱️ Scroll down to "Is the data actually flowing?"

> And to be honest about it: **daily FX is automated; monthly visitor stats are updated by hand.** Japan's statistics come out two to three months late, so automating them adds little.
> The data goes through five steps: **fetch → validate → store → process → publish.** Same dates are overwritten, so **it gives the same result however many times it runs.**
> That's called **idempotency**: if a run fails and is retried, the data doesn't pile up twice.

> Now let's see where these numbers come from, on the dashboard.

---

## 2. 📊 Dashboard: why it happens (⏱️ 3:35–5:35)

💡 In plain words: three charts show not just that things moved together, but when and how strongly.

🖱️ Click **Dashboard** in the top menu

**① The main trend chart**

> Bars are Korean visitors to Japan; the yellow line is won per 100 yen. The dark teal bars are the analysis window. The big trend is on top; below are the scatter, lag chart and value slider.
> You can see **two shocks bigger than the exchange rate**: during the 2019 **"No Japan" boycott**, visitors fell **62%** on average over six months, and under the 2020 **COVID entry ban** they dropped to as few as **10 a month**.
> Analyse the whole period and those shocks drown out the FX effect, so I **split out the period from April 2024 onward**.

**② The scatter plot (bottom left)**

> Each dot is a month. The x-axis is **how much the rate changed versus the same month last year**; the y-axis is **how much visitors changed**.
> Comparing with the same month last year **removes seasonality**.
> The post-2024 dots slope **down to the right**: slope −1.40, R² **0.61**. That means the exchange rate alone explains **about 61% of the change in visitors**.

**③ The lag chart (middle)**

> So **when** do people react? The response is strongest **in the same month**, at 1.40, and by **six months later it's 0.60**, less than half.
> Japan is close, so people may decide quickly when they see the rate, but that is **still a hypothesis**.
> From a marketing point of view: **"when the yen drops, run the promotion right away."**

**④ Value slider (right)**

🖱️ Move the slider a little to the left

> Move the slider on the right and it shows how visitors would have changed under the past pattern.

🖱️ Optionally expand "Sources · method · caveats" at the bottom

> One caveat: this is **association, not proof of causation.** Fuel surcharges and low-cost carrier seats are mixed in too.

> That's the analysis. Next I asked a hard question: **would a service built on this survive the market?**

---

## 3. ⚔️ Competition: would it survive? (⏱️ 5:35–8:15)

💡 In plain words: before building, check whether someone already does it for free, and say so when the answer is no.

🖱️ Click **Competition** in the top menu

**① The bottom line (dark card, top left)**

> The verdict: **"As a business it's still weak; as a portfolio it's strong."**

**② The real competitors table**

> My idea was an app that alerts you when the yen drops below a certain level. But it turns out:
> - **Toss and KakaoBank** offer target-rate alerts, and **Travel Wallet** tops up automatically at a target rate, all **for free, with exchange built in**. **Hana Travelog**, a free-exchange travel card, has over 10 million subscribers.
> - **Google Flights and Skyscanner** already send free flight price alerts.
>
> In other words, **every piece of the idea already exists for free** somewhere. **Because I checked before building**, I avoided rebuilding something that already exists.

**③ The positioning map (right)**

> So I placed competitors on two axes: the vertical asks "does it cover FX?", the horizontal asks "does it cover flight and hotel prices?"
> Banks cover only FX; Google covers only prices. **The quadrant covering both is empty.**
> What travellers want to know isn't the exchange rate alone but **"how much cheaper is a Japan trip overall right now?"** So I narrowed the direction to a **total trip cost index: FX + flights + hotels.**
> In ratings: B2C alerts and affiliate revenue are **low**, B2B is **medium** as a free report, and portfolio value is **high**.

**④ Feasibility and the money math (bottom)**

> What I can ship alone right now is **a web dashboard with email and web-push alerts**. KakaoTalk AlimTalk needs a **business registration**, plus privacy consent, ad disclosure and a "not investment advice" notice.
> I also ran the numbers. One hotel booking earns about **₩7,500**, so earning **₩1 million a month** takes **133 bookings**.
> If **1 to 2% of clicks** turn into bookings, that's **6,700 to 13,300 clicks**. Starting from zero users, that's a tall order.

**⑤ Five fixes**

> So the next steps are five:
> 1. Build the **total trip cost index**
> 2. Replace fixed thresholds like "800 won" with **"the cheapest 20% of the last five years"**, and backtest them
> 3. **Strengthen the model** by controlling for season, fuel surcharges and more
> 4. **Start with channels** that need no business registration
> 5. **Validate demand with a landing page and 100 sign-ups** before building an app
>
> On the landing page I'll track conversion at each step: **visit → use the slider → sign up for alerts → click an alert → affiliate booking**, and fix **the step where most people drop off** first.

---

## 4. Closing (⏱️ 8:15–8:55)

🖱️ Click **Home** in the top menu

> To wrap up:
> 1. **What happened:** when the yen got 10% cheaper, Japan trips rose about 13 to 16%.
> 2. **Why:** the response peaks in the same month and falls below half within six months.
> 3. **So what:** strong free competitors already exist, so I'll start with a total trip cost index and demand validation.
>
> What I wanted to show isn't a single number but the process: **asking a question, measuring it with data, and deciding whether to build at all.**
> And all of this runs automatically every weekday for **$0 a month**. Thank you.

---

## 🙋 Likely questions

| Question | Answer (under 30 seconds) |
|---|---|
| Is this causal? | No, it's **association**. Comparing with the same month last year removes seasonality, but fuel surcharges, seat capacity and holidays aren't controlled for yet. That's the next step. |
| Why start from April 2024? | To measure the FX effect, I need to look **after demand returned to normal**, past the boycott and COVID shocks. The sample is only 30 months, so I re-ran it with 18 start months and checked confidence intervals: the effect stayed between 13 and 16%. |
| Is the data really automated? | Yes. **GitHub Actions calls the Bank of Korea API every weekday at 6 p.m.** and appends daily FX. Monthly visitor stats come out late, so they're refreshed by hand. |
| What would it cost? | **$0 today.** As a service, one database is **$20–30 a month**; with full resilience, **$60–100 a month**. AlimTalk costs ₩6.5–13 per message, so push notifications come first. |
| So did the project fail? | The result is that **the data showed** the business idea is weak. Validating the market before building, to save time and money, is part of a growth analyst's job. |
| What would you measure next? | The funnel conversion on a landing page: **visit → use the slider → sign up for alerts → click an alert → affiliate booking.** |

---

## ✅ Pre-talk checklist

- [ ] Open the home page in **Korean** (`dashboard/index.html`)
- [ ] Browser zoom 100%, full screen (F11)
- [ ] Check the dashboard charts load (Plotly needs internet)
- [ ] Move the slider once beforehand
- [ ] If short on time, trim the 2016–2019 comparison and Competition ④ (saves about 30 seconds)

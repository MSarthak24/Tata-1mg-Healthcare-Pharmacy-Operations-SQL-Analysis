# 🏥 Tata 1mg — Healthcare & Pharmacy Operations SQL Analysis

## 📌 Project Overview
Acting as a Data Analyst at **Tata 1mg**, this project solves 13 real-world business requests across Pharmacy Operations, Express Delivery, Diagnostics, Supply Chain, and Marketing using **MySQL**.

> **Disclaimer:** This analysis uses simulated data created for educational purposes and is not affiliated with Tata 1mg.

---

## 🗄️ Database Schema (`tata1mg_db`)
The database consists of **9 relational tables** spanning three core verticals:
* **Pharmacy:** `orders` (~30k rows), `order_items` (~64.7k rows), `products` (116 rows)
* **Diagnostics:** `lab_bookings` (~11.6k rows), `lab_tests` (20 rows), `phlebotomists` (63 rows)
* **Consults & Shared:** `consultations` (6k rows), `customers` (5k rows), `cities` (15 rows)

*(Tip: Upload your ER Diagram image to `schema/er_diagram.png` and link it here using `![ER Diagram](schema/er_diagram.png)`)*

---

## 🛠️ SQL Techniques Used
* **Joins & Self-Joins:** Multi-table joins across 5 tables; self-referencing `LEFT JOIN` to map branded drugs to generic substitutes.
* **Window Functions:** `DENSE_RANK() OVER (PARTITION BY ...)` for tie-inclusive leaderboards, `LAG()` for Week-over-Week (WoW) outbreak tracking, and `SUM() OVER ()` for city market share.
* **CTEs & Conditional Aggregation:** `WITH` clauses, `CASE WHEN` inside `SUM()`/`AVG()`, and `HAVING` filters.
* **Date & Time Analysis:** `TIMESTAMPDIFF()` for SLA breach tracking and `YEARWEEK()` for epidemiological trend analysis.

---

## 📊 Key Business Findings

### Part 1: Core Stakeholder Requests
1. **October 2026 Performance:** Generated **₹18.97L** in delivered revenue across **1,658** completed orders (AOV: **₹1,144**), with an 8% cancellation/return rate.
2. **Geographic Concentration:** **Delhi (16.74%)**, **Bengaluru (15.00%)**, and **Mumbai (13.10%)** drive ~45% of total order volume.
3. **Express Delivery SLA Breach:** While most cities maintain an ~8% late rate, **Pune breaches the 60-minute promise on 28.22% of express orders** (3.5× higher than any other city).
4. **Regional Flu Spike:** Fever & Cold sales in North India nearly doubled (**+98.5% YoY**), outpacing all other regions.
5. **Dengue Outbreak Tracking:** Fever-panel bookings spiked sequentially across **Delhi (Week 38) → Jaipur (Week 39) → Lucknow (Week 40)**, showing how phlebotomist capacity can be shifted proactively.
6. **Supply Chain Stockouts:** High-demand items (*Hydrolyte ORS*, *Koflin DX Syrup*, *Feverol 650*) suffered recurring stockouts in Delhi and Gurugram during the dengue surge.
7. **Phlebotomist Leaderboard:** Ranked top 3 phlebotomists per city using `DENSE_RANK()` to ensure tied performers (e.g., Rank 2 in Delhi) are recognized for year-end awards.
8. **Generic Substitution Impact:** ~1 in 6 eligible items were switched to generics, saving customers **₹7,77,909** overall—led by **Diabetes (₹2.75L)** and **Digestive (₹1.36L)** categories.

### Part 2: Deep-Dive Follow-Up Analysis
* **Pune Express Bottleneck:** *(Add peak delay hour here)*
* **Channel Performance:** *(Add highest-AOV acquisition channel here)*
* **Lab Collection Friction:** *(Add tests with highest Missed/Rescheduled rates here)*
* **Diabetes Churn Risk:** *(Add count/list of lapsed 3+ time Diabetes buyers here)*
* **Payment Mode Cancellations:** *(Add COD vs. UPI/Card cancellation rate comparison here)*

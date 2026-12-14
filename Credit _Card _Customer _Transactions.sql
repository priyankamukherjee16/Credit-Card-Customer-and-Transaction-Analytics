--Q1.Find the total number of records, average credit limit (rounded to 2 decimal places), and total transaction amount for each Card_Category (Blue, Silver, Gold, Platinum), ordered from highest to lowest record count.
SELECT
    Card_Category,
    COUNT(*) AS total_records,
    ROUND(AVG(Credit_Limit), 2) AS avg_credit_limit,
    SUM(Total_Trans_Amt) AS total_trans_amt
FROM cc_detail
GROUP BY Card_Category
ORDER BY total_records DESC;

--Q2.Which education groups drive the highest total card transaction volume  versus the highest average spend per customer ?
SELECT
    cu.Education_Level,
    COUNT(*) AS client_count,
    SUM(cc.Total_Trans_Amt) AS total_trans_amt,
    ROUND(AVG(cc.Total_Trans_Amt), 2) AS avg_trans_amt
FROM cust_detail cu
JOIN cc_detail cc
    ON cu.Client_Num = cc.Client_Num
GROUP BY cu.Education_Level
ORDER BY total_trans_amt DESC;

--Q3.The credit risk and collections team wants to evaluate bill payment reliability across customer job types  to see which occupational segments pay their credit card bills most consistently on time (Delinquent_Acc = 0) and which have higher late-payment rates.
SELECT
    cu.Customer_Job,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN cc.Delinquent_Acc = '0' THEN 1 ELSE 0 END) AS on_time_payers,
    SUM(CASE WHEN cc.Delinquent_Acc = '1' THEN 1 ELSE 0 END) AS delinquent_payers,
    ROUND(
        AVG(CASE WHEN cc.Delinquent_Acc = '0' THEN 1.0 ELSE 0.0 END) * 100,
        2
    ) AS on_time_payment_rate_pct,
    ROUND(
        AVG(CASE WHEN cc.Delinquent_Acc = '1' THEN 1.0 ELSE 0.0 END) * 100,
        2
    ) AS delinquency_rate_pct
FROM cust_detail cu
JOIN cc_detail cc
    ON cu.Client_Num = cc.Client_Num
GROUP BY cu.Customer_Job
ORDER BY on_time_payment_rate_pct DESC;

--Q4.The marketing and product strategy team wants to identify which age group  make up the largest credit card user segments and generate the highest transaction activity.
SELECT
    CASE
        WHEN CAST(cu.Customer_Age AS INTEGER) BETWEEN 18 AND 29 THEN '18-29'
        WHEN CAST(cu.Customer_Age AS INTEGER) BETWEEN 30 AND 39 THEN '30-39'
        WHEN CAST(cu.Customer_Age AS INTEGER) BETWEEN 40 AND 49 THEN '40-49'
        WHEN CAST(cu.Customer_Age AS INTEGER) BETWEEN 50 AND 59 THEN '50-59'
        ELSE '60+'
    END AS age_group,
    COUNT(*) AS total_users,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS user_share_pct,
    SUM(CAST(cc.Total_Trans_Amt AS NUMERIC)) AS total_trans_amt,
    ROUND(AVG(CAST(cc.Total_Trans_Amt AS NUMERIC)), 2) AS avg_trans_amt,
    SUM(CAST(cc.total_trans_ct AS INTEGER)) AS total_trans_ct
FROM cust_detail cu
JOIN cc_detail cc
    ON cu.Client_Num = cc.Client_Num
GROUP BY age_group
ORDER BY total_users DESC;

--Q5.The marketing and product strategy team wants to identify which gender make up the largest credit card user segments and generate the highest transaction activity.
SELECT
    cu.Gender,
    COUNT(*) AS total_users,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS user_share_pct,
    SUM(CAST(cc.Total_Trans_Amt AS NUMERIC)) AS total_trans_amt,
    ROUND(AVG(CAST(cc.Total_Trans_Amt AS NUMERIC)), 2) AS avg_trans_amt,
    SUM(CAST(cc.total_trans_ct AS INTEGER)) AS total_trans_ct
FROM cust_detail cu
JOIN cc_detail cc
    ON cu.Client_Num = cc.Client_Num
GROUP BY cu.Gender
ORDER BY total_users DESC;

--Q6.The product management and customer experience (CX) team wants to evaluate customer satisfaction across credit card tiers to determine which card types deliver the strongest customer experience and which premium or standard tiers have low satisfaction scores.
SELECT
    cc.Card_Category,
    COUNT(*) AS total_customers,
    ROUND(AVG(CAST(cu.Cust_Satisfaction_Score AS NUMERIC)), 2) AS avg_satisfaction_score,
    SUM(CASE WHEN CAST(cu.Cust_Satisfaction_Score AS INTEGER) >= 4 THEN 1 ELSE 0 END) AS satisfied_customers,
    ROUND(
        AVG(CASE WHEN CAST(cu.Cust_Satisfaction_Score AS INTEGER) >= 4 THEN 1.0 ELSE 0.0 END) * 100,
        2
    ) AS high_satisfaction_rate_pct
FROM cc_detail cc
JOIN cust_detail cu
    ON cc.Client_Num = cu.Client_Num
GROUP BY cc.Card_Category
ORDER BY avg_satisfaction_score DESC;

--Q7.The card product and rewards team wants to understand how customers use each credit card tie across different spending purposes / expense categories (Exp Type in cc_detail—such as Bills, Travel, Food, Fuel, Grocery, and Entertainment). Identifying the primary spending purpose for each card type helps the team design targeted cashback offers, merchant partnerships, and tier-specific reward structures.
SELECT
    cc.card_category,
    cc.exp_type AS expense_purpose,
    COUNT(*) AS total_users,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (PARTITION BY cc.card_category),
        2
    ) AS card_user_share_pct,
    SUM(CAST(cc.total_trans_amt AS NUMERIC)) AS total_trans_amt,
    ROUND(
        SUM(CAST(cc.total_trans_amt AS NUMERIC)) * 100.0
        / SUM(SUM(CAST(cc.total_trans_amt AS NUMERIC))) OVER (PARTITION BY cc.card_category),
        2
    ) AS card_spend_share_pct,
    ROUND(AVG(CAST(cc.total_trans_amt AS NUMERIC)), 2) AS avg_trans_amt
FROM cc_detail cc
GROUP BY
    cc.card_category,
    cc.exp_type
ORDER BY total_trans_amt DESC;

--Q8.The finance and product revenue team wants to identify which credit card tier generates the highest net revenue from interest earned and annual fees, after accounting for customer acquisition cost, to evaluate which card tiers deliver the strongest profit margin per customer.
SELECT
    cc.card_category,
    COUNT(*) AS total_customers,
    SUM(CAST(cc.annual_fees AS NUMERIC)) AS total_annual_fees,
    SUM(CAST(cc.interest_earned AS NUMERIC)) AS total_interest_earned,
    SUM(CAST(cc.customer_acq_cost AS NUMERIC)) AS total_acq_cost,
    SUM(
        CAST(cc.annual_fees AS NUMERIC)
        + CAST(cc.interest_earned AS NUMERIC)
        - CAST(cc.customer_acq_cost AS NUMERIC)
    ) AS net_revenue,
    ROUND(
        AVG(
            CAST(cc.annual_fees AS NUMERIC)
            + CAST(cc.interest_earned AS NUMERIC)
            - CAST(cc.customer_acq_cost AS NUMERIC)
        ),
        2
    ) AS avg_net_revenue_per_user
FROM cc_detail cc
GROUP BY cc.card_category
ORDER BY net_revenue DESC;

--Q9.The credit risk team suspects that customers who max out their credit lines are far more likely to miss payments (delinquent_acc = '1') than demographics alone suggest. By grouping customers by occupation alongside credit utilization tiers, the team wants to see whether high card usage and unpaid balances lead to more late payments in certain job types than others, so risk alerts and credit limit checks can be targeted accurately.
SELECT
    cu.customer_job,
    CASE
        WHEN CAST(cc.avg_utilization_ratio AS NUMERIC) < 0.30 THEN 'Low (< 0.30)'
        WHEN CAST(cc.avg_utilization_ratio AS NUMERIC) BETWEEN 0.30 AND 0.69 THEN 'Moderate (0.30 - 0.69)'
        ELSE 'High (>= 0.70)'
    END AS utilization_tier,
    COUNT(*) AS total_customers,
    ROUND(AVG(CAST(cc.total_revolving_bal AS NUMERIC)), 2) AS avg_revolving_bal,
    SUM(CASE WHEN TRIM(cc.delinquent_acc) = '1' THEN 1 ELSE 0 END) AS delinquent_payers,
    ROUND(
        AVG(CASE WHEN TRIM(cc.delinquent_acc) = '1' THEN 1.0 ELSE 0.0 END) * 100,
        2
    ) AS delinquency_rate_pct
FROM cc_detail cc
JOIN cust_detail cu
    ON cc.client_num = cu.client_num
GROUP BY
    cu.customer_job,
    utilization_tier
ORDER BY
    cu.customer_job,
    delinquency_rate_pct DESC;

--Q10.The onboarding and growth team wants to check how quickly new cardholders start using their cards after issuance (activation_30_days) across card tiers (card_category) and payment methods (use_chip). Early activation is a key sign that customers adopt the card into daily habits rather than leaving it unused, while low activation signals friction in onboarding or welcome offers.
SELECT
    cc.card_category,
    cc.use_chip,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN TRIM(CAST(cc.activation_30_days AS TEXT)) = '1' THEN 1 ELSE 0 END) AS activated_30_days_count,
    ROUND(
        AVG(CASE WHEN TRIM(CAST(cc.activation_30_days AS TEXT)) = '1' THEN 1.0 ELSE 0.0 END) * 100,
        2
    ) AS activation_rate_pct,
    ROUND(AVG(CAST(cc.total_trans_amt AS NUMERIC)), 2) AS avg_trans_amt
FROM cc_detail cc
GROUP BY
    cc.card_category,
    cc.use_chip
ORDER BY activation_rate_pct DESC;
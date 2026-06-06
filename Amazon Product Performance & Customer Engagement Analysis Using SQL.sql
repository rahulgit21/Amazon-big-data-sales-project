/*
Copyright (c) 2026 Rahul

All Rights Reserved.
Unauthorized use prohibited.
*/


CREATE DATABASE amazon_product_analysis;

USE amazon_product_analysis;
-- Hidden Gems: High customer satisfaction but low visibility

SELECT
    product_name,
    category,
    price_usd,
    rating,
    review_count
FROM amazon_products
WHERE rating >= 4.5
AND review_count <
(
    SELECT AVG(review_count)
    FROM amazon_products
)
ORDER BY rating DESC;

-- High visibility but low customer satisfaction

SELECT
    product_name,
    category,
    rating,
    review_count
FROM amazon_products
WHERE review_count >
(
    SELECT AVG(review_count)
    FROM amazon_products
)
AND rating < 4
ORDER BY review_count DESC;

  -- Which category gives the best customer experience?

SELECT
    category,
    ROUND(AVG(rating),2) avg_rating,
    SUM(review_count) total_reviews
FROM amazon_products
GROUP BY category
ORDER BY avg_rating DESC;

    -- do higher price lead to better ratings? 
SELECT
CASE
    WHEN price_usd < 100 THEN 'Budget'
    WHEN price_usd BETWEEN 100 AND 500 THEN 'Mid Range'
    ELSE 'Premium'
END AS price_segment,

ROUND(AVG(rating),2) avg_rating,
COUNT(*) total_products

FROM amazon_products
GROUP BY price_segment;

  -- category that has the strongest customer engagement?

SELECT
    category,
    SUM(review_count) total_reviews,
    ROUND(SUM(review_count)/COUNT(*),0) avg_reviews_per_product
FROM amazon_products
GROUP BY category
ORDER BY total_reviews DESC;  

  -- category leaders

WITH ranked_products AS
(
SELECT
    product_name,
    category,
    rating,
    review_count,
    ROW_NUMBER() OVER
    (
        PARTITION BY category
        ORDER BY rating DESC, review_count DESC
    ) rn
FROM amazon_products
)

SELECT *
FROM ranked_products
WHERE rn = 1;

  -- Product Opportunity Score
  SELECT
    product_name,
    category,
    rating,
    review_count,

    ROUND(
        (rating * 20) +
        LOG(review_count + 1),
        2
    ) AS opportunity_score

FROM amazon_products
ORDER BY opportunity_score DESC;

 -- Which products outperform their category average?
 
 SELECT
    product_name,
    category,
    rating

FROM amazon_products p

WHERE rating >
(
    SELECT AVG(rating)
    FROM amazon_products
    WHERE category = p.category
)

ORDER BY category;

-- Product Portfolio Matrix

SELECT
    product_name,

CASE
    WHEN rating >= 4.5
         AND review_count >= 1000
    THEN 'Star Product'

    WHEN rating >= 4.5
         AND review_count < 1000
    THEN 'Emerging Product'

    WHEN rating < 4
         AND review_count >= 1000
    THEN 'Risk Product'

    ELSE 'Average Product'
END AS product_status

FROM amazon_products;

-- best investment products

SELECT
    category,

    ROUND(AVG(rating),2) avg_rating,

    SUM(review_count) total_reviews,

    ROUND(
        AVG(rating) * LOG(SUM(review_count)+1),
        2
    ) investment_score

FROM amazon_products

GROUP BY category

ORDER BY investment_score DESC;

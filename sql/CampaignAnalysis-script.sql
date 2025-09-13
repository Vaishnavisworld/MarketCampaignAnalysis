-- Create a Database Marketing DB which contain the table market campaign schemas
Create DATABASE marketing_db;
use marketing_db;
select * from campigian_dataset;
SET SQL_SAFE_UPDATES = 0;

-- Trim whitespace-----------------------------------------------------------------------
update marketing_campaign_dataset
set Campaign_ID = trim(Campaign_ID),
	Company = trim(Company),
    Campaign_Type = trim(Campaign_Type),
    Channel_Used = trim( Channel_Used),
    Location = trim(Location),
    Language = trim(Language),
    Customer_Segment = trim(Customer_Segment);
    
-- Standardize case -----------------------------------------------------------------------
    UPDATE marketing_campaign_dataset
SET company = CONCAT(UPPER(LEFT(company,1)), LOWER(SUBSTRING(company,2)));

-- Standardize case for categorical fields (all uppercase for consistency)-----------------
UPDATE marketing_campaign_dataset
SET campaign_type = UPPER(campaign_type),
    channel_used = UPPER(channel_used),
    location = UPPER(location),
    language = UPPER(language),
    customer_segment = UPPER(customer_segment);
    
-- Missing value audit---------------------------------------------------------------------
    SELECT
  COUNT(*) AS total_rows,
  SUM(CASE WHEN campaign_id IS NULL OR campaign_id = '' THEN 1 ELSE 0 END) AS campaign_id_nulls,
  SUM(CASE WHEN roi IS NULL OR roi = '' THEN 1 ELSE 0 END) AS roi_nulls,
  SUM(CASE WHEN acquisition_cost IS NULL OR acquisition_cost = '' THEN 1 ELSE 0 END) AS acq_cost_nulls,
  SUM(CASE WHEN clicks IS NULL THEN 1 ELSE 0 END) AS clicks_nulls,
  SUM(CASE WHEN impressions IS NULL THEN 1 ELSE 0 END) AS impressions_nulls,
  SUM(CASE WHEN engagement_score IS NULL THEN 1 ELSE 0 END) AS engagement_score_nulls
FROM  marketing_campaign_dataset;

-- Convert type and format ---------------------------------------------------------
UPDATE marketing_campaign_dataset
SET date = STR_TO_DATE(date, '%m/%d/%Y')
WHERE date IS NOT NULL;
 ALTER TABLE marketing_campaign_dataset 
ADD COLUMN acquisition_cost_clean DECIMAL(12,2);
UPDATE marketing_campaign_dataset
SET acquisition_cost_clean = CAST(
        REPLACE(REPLACE(acquisition_cost, '$', ''), ',', '') AS DECIMAL(12,2)
    )
WHERE acquisition_cost IS NOT NULL;
ALTER TABLE marketing_campaign_dataset DROP COLUMN acquisition_cost;
ALTER TABLE marketing_campaign_dataset RENAME COLUMN acquisition_cost_clean TO acquisition_cost;
alter table  marketing_campaign_dataset
add column conversion int;
update marketing_campaign_dataset
set conversion = round (clicks *conversion_rate);


-- If ROI is in decimals (e.g., 6.29) and then convert into percent format for better visulaization
ALTER TABLE marketing_campaign_dataset ADD COLUMN roi_pct DECIMAL(10,2);
UPDATE marketing_campaign_dataset
SET roi_pct = roi * 100;
SELECT * FROM marketing_campaign_dataset LIMIT 10;

-- Add the new column called campaign_date---------------------------------------------
ALTER TABLE marketing_campaign_dataset 
ADD COLUMN campaign_date DATE;

 -- convert the campaign date foramt and type and then drop the previous date column--------
UPDATE marketing_campaign_dataset
SET campaign_date = STR_TO_DATE(date, '%Y-%m-%d')
WHERE date IS NOT NULL;
ALTER TABLE marketing_campaign_dataset 
DROP COLUMN date;

-- add and  Calculate the metrices -------------------------------------------------------
ALTER TABLE marketing_campaign_dataset
ADD COLUMN ctr DECIMAL(8,6),
ADD COLUMN cpc DECIMAL(10,4),
ADD COLUMN cpa DECIMAL(10,4),
ADD COLUMN roas DECIMAL(10,4),
ADD COLUMN roi_calc DECIMAL(10,4);
 -- Calculate the cost per click and click through rate -----------------------
UPDATE marketing_campaign_dataset
SET
 ctr = CASE WHEN impressions > 0 THEN clicks / impressions ELSE NULL END;

UPDATE marketing_campaign_dataset
SET cpc = CASE 
            WHEN clicks > 0 THEN acquisition_cost / clicks
            ELSE NULL
          END;
          
 -- calculate the estimated cost per acquistion------------------------------  
ALTER TABLE marketing_campaign_dataset ADD COLUMN estimated_cpa DECIMAL(10,4);
UPDATE marketing_campaign_dataset
SET estimated_cpa = CASE WHEN (clicks * conversion_rate) > 0
                         THEN acquisition_cost / (clicks * conversion_rate)
                         ELSE NULL END;

update marketing_campaign_dataset
set cpa = case when (conversion) > 0 then acquisition_cost / conversion else null end;
show warnings;

-- Anlomilies detection---------------------------------------------------------------
-- Spend with zero clicks-------------------------------------------------------------
SELECT * FROM marketing_campaign_dataset
WHERE acquisition_cost > 0 AND (clicks = 0 OR clicks IS NULL);

-- 2) Spend > 0 but clicks = 0 (wasted spend)---------------------------------------------
SELECT * FROM marketing_campaign_dataset
WHERE COALESCE(acquisition_cost_clean, acquisition_cost) > 0
  AND (clicks = 0 OR clicks IS NULL);

SELECT COUNT(*) AS cnt, 
       SUM(clicks IS NULL) AS clicks_nulls,
       SUM(impressions IS NULL) AS impressions_nulls,
       SUM(COALESCE(acquisition_cost) IS NULL) AS acq_cost_nulls
FROM marketing_campaign_dataset;

-- High CPC outliers (z-score > 2)---------------------------------------

SELECT m.*,
       (
         (m.acquisition_cost / m.clicks) - s.avg_cpc
       ) / NULLIF(s.sd_cpc,0) AS z_cpc
FROM marketing_campaign_dataset m
JOIN (
  SELECT channel_used,
         AVG(acquisition_cost/clicks) AS avg_cpc,
         STDDEV_POP(acquisition_cost/clicks) AS sd_cpc
  FROM marketing_campaign_dataset
  WHERE clicks > 0
  GROUP BY channel_used
) s ON m.channel_used = s.channel_used
WHERE m.clicks > 0;
-- flag outlier
SELECT * 
FROM (
  SELECT m.*,
         (
           (m.acquisition_cost / m.clicks) - s.avg_cpc
         ) / NULLIF(s.sd_cpc,0) AS z_cpc
  FROM marketing_campaign_dataset m
  JOIN (
    SELECT channel_used,
           AVG(acquisition_cost/clicks) AS avg_cpc,
           STDDEV_POP(acquisition_cost/clicks) AS sd_cpc
    FROM marketing_campaign_dataset
    WHERE clicks > 0
    GROUP BY channel_used
  ) s ON m.channel_used = s.channel_used
  WHERE m.clicks > 0
) t
WHERE z_cpc > 2.5;  -- or < -2.5 for cheap outliers



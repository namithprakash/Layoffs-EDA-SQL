-- Exploratory Data Analysis using SQL:	

	-- Viewing the entire table:
    SELECT * 
    FROM layoffs_staging2;
    
    -- Viewing the maximum number of 'total_laid_off' and 'percentage_laid_off':
    SELECT MAX(total_laid_off), MAX(percentage_laid_off)
    FROM layoffs_staging2;
    
    -- Viewing details of companies where everyone were laid off:
    SELECT *
    FROM layoffs_staging2
    WHERE percentage_laid_off = 1
    ORDER BY funds_raised_millions DESC;
    
    -- Viewing the sum of people laid off from all the companies:
    SELECT company, SUM(total_laid_off)
    FROM layoffs_staging2
    GROUP BY company
    ORDER BY 2 DESC;
    
    -- Viewing the dates the layoffs begun and ended from the data:
    SELECT MIN(`date`), MAX(`date`)
    FROM layoffs_staging2;
    
    -- Viewing to see which industry had the most layoffs:
    SELECT industry, SUM(total_laid_off)
    FROM layoffs_staging2
    GROUP BY industry
    ORDER BY 2 DESC;
    
    -- Viewing to see which country had the most layoffs:
    SELECT country, SUM(total_laid_off)
    FROM layoffs_staging2
    GROUP BY country
    ORDER BY 2 DESC;
    
    -- Viewing to see which year had the most layoffs (from the data):
    SELECT YEAR(`date`), SUM(total_laid_off)
    FROM layoffs_staging2
    GROUP BY YEAR(`date`)
    ORDER BY 1 DESC;
    
    -- Viewing to see the stage at which the company was during the most layoffs (from the data):
    SELECT stage, SUM(total_laid_off)
    FROM layoffs_staging2
    GROUP BY stage
    ORDER BY 1 DESC;
    
    /* Using 'total_laid_off' instead of 'percentage_laid_off' is better to understand,
	   Because the percentage seems to be irrelevant since we have the data of total number people laid off */
    
    -- Viewing the rolling total of the total number people laid off by Months:
    WITH rolling_total AS
    (
		SELECT SUBSTRING(`date`,1,7) AS `MONTH`, SUM(total_laid_off) AS total_loff
		FROM layoffs_staging2
		WHERE SUBSTRING(`date`,1,7) IS NOT NULL
		GROUP BY `MONTH`
		ORDER BY 1 ASC
	)
	SELECT `MONTH`, total_loff,
    SUM(total_loff) OVER(ORDER BY `MONTH`) AS rolling_total
    FROM rolling_total;
    
    -- Viewing and ranking data with 'company', 'years', and 'total_laid_off' (excluding the nulls):
    WITH company_year (company, years, total_laid_off) AS
    (
		SELECT company, YEAR(`date`), SUM(total_laid_off)
		FROM layoffs_staging2
		GROUP BY company, YEAR(`date`)
	), rank_company_year AS
	(
		SELECT *, 
		DENSE_RANK() 
		OVER (PARTITION BY years ORDER BY total_laid_off DESC) ranking
		FROM company_year
		WHERE years IS NOT NULL
		ORDER BY ranking ASC
	)
	SELECT *
    FROM rank_company_year
    WHERE ranking <= 5;
Netflix Movies & TV Shows Data Analysis (PostgreSQL)

An end-to-end SQL data analytics project exploring the Netflix catalog dataset (8,800+ titles across movies and TV shows) to solve 15 real-world business problems covering content distribution, regional production trends, genre concentration, talent frequency, and content maturity classification using PostgreSQL.

📌 Project Overview & Business Objective

Streaming platforms rely on data-driven content acquisition and catalog optimization to retain subscribers across global markets. This project transforms raw Netflix metadata (netflix_titles.csv) into actionable content strategy insights by answering key business questions around:
• Catalog Composition: Balancing Movies vs. TV Shows and identifying dominant maturity ratings (TV-MA, TV-14, PG-13).
• Global Content Footprint: Ranking top content-producing countries and analyzing year-over-year release velocity in key growth markets like India.
• Genre & Format Depth: Evaluating multi-genre tagging, long-running multi-season TV series (> 5 seasons), and feature-length runtime extremes.
• Creator & Talent Analytics: Tracking top-performing actors and prolific directors (e.g., Rajiv Chilaka, Salman Khan).
• Content Risk & Theme Classification: Categorizing catalog descriptions using keyword pattern matching (kill, violence) to assess mature vs. general-audience themes.

🛠️ Tech Stack & PostgreSQL Techniques

• Database: PostgreSQL
• Schema Design & DDL: Table creation (CREATE TABLE netflix), explicit data typing (VARCHAR, INT), and schema validation.
• Advanced SQL Querying:
	• String Parsing & Array Expansion: STRING_TO_ARRAY() paired with UNNEST() and TRIM() to normalize multi-valued comma-separated fields (country, listed_in, casts, director).
	• Window Functions & CTEs: WITH Common Table Expressions, RANK() OVER (PARTITION BY ...), and SUM() OVER () for category-level ranking and percentage share calculations.
	• Date & Interval Manipulation: TO_DATE(), EXTRACT(YEAR FROM ...), and CURRENT_DATE - INTERVAL for rolling multi-year release and addition windows.
	• Conditional Aggregation & Pattern Matching: CASE WHEN text classification with case-insensitive ILIKE filtering and SPLIT_PART() numeric casting (::INT) for duration sorting.

📋 15 Business Problems Solved

#	Business Question	Key SQL Techniques Used
1
	Count the total number of Movies vs. TV Shows	GROUP BY, COUNT()
2
	Find the most common maturity rating for Movies and TV Shows	CTE (WITH), RANK() OVER (PARTITION BY type ORDER BY COUNT(*) DESC)
3
	List all Movies released in a specific year (e.g., 2020)	Multi-condition WHERE filtering (type, release_year)
4
	Find the top 5 countries with the most content on Netflix	UNNEST(STRING_TO_ARRAY(country, ',')), TRIM(), LIMIT 5
5
	Identify the longest Movie by runtime	SPLIT_PART(duration, ' ', 1)::INT, ORDER BY ... DESC
6
	Find content added in the last 5 years	TO_DATE(TRIM(date_added), 'Month DD, YYYY'), INTERVAL
7
	Find all Movies/TV Shows directed by 	 & UNNEST()
8
	List all TV Shows with more than 5 seasons	SPLIT_PART(duration, ' ', 1)::INT > 5
9
	Count the number of content items in

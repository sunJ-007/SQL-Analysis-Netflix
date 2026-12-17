DROP TABLE if exists netflix;

CREATE TABLE netflix(
	show_id	VARCHAR(6),
	type	VARCHAR(10),
	title	VARCHAR(150),
	director	VARCHAR(210),
	casts	VARCHAR(1000),
	country	VARCHAR(150),
	date_added	VARCHAR(50),
	release_year	INT,
	rating VARCHAR(10),
	duration VARCHAR(15),
	listed_in	VARCHAR(150),
	description VARCHAR(250)
)

select * from netflix;
-- Count the number of Movies vs TV Shows
select type, count(show_id) as total_count from netflix
group by type

--Find the most common rating for movies and TV shows
WITH rating_table as 
(Select type, rating, count(rating),
rank() over(partition by type order by count(rating) DESC) as rnk
from netflix
group by type, rating)

select * from rating_table
where rnk = 1;

--List all movies released in a specific year (e.g., 2020)

select title from netflix
where type = 'Movie' and release_year = 2020

--Find the top 5 countries with the most content on Netflix

select count(*), country_list from
(select unnest(string_to_array(country, ',')) as country_list
from netflix) as T1
group by country_list
order by count(*) DESC limit 5

--Identify the longest movie
Select title, duration from netflix
where type = 'Movie' and duration is not null
order by split_part(duration, ' ', 1)::INT DESC
Limit 1

--Find content added in the last 5 years

SELECT *
FROM (
    SELECT 
        *, 
        EXTRACT(YEAR FROM TO_DATE(TRIM(date_added), 'Month DD, YYYY')) AS year_added 
    FROM netflix
) AS t1
WHERE EXTRACT(YEAR FROM CURRENT_DATE) - year_added <= 5;

--Alternate for last 5 years

SELECT 
    *
FROM netflix
WHERE TO_DATE(TRIM(date_added), 'Month DD, YYYY') >= CURRENT_DATE - INTERVAL '8 years';

--Find all the movies/TV shows by director 'Rajiv Chilaka'!

select type, director from netflix
where director ILIKE('%Rajiv Chilaka%')

--List all TV shows with more than 5 seasons

Select * from netflix
where type = 'TV Show' and split_part(duration, ' ', 1)::INT >5

--Count the number of content items in each genre

Select unnest(string_to_array(listed_in, ' '))as genre, count(show_id)
from netflix
group by unnest(string_to_array(listed_in, ' '))

--Find each year and the average numbers of content released(added) in India on netflix.

With yearly_avg AS(
Select count(*) as total, split_part(date_added, ',', 2)::INT as added_year
from netflix
where country = 'India'
group by added_year)

select added_year,round((total::numeric/sum(total) over()*100),2) as average_added
from yearly_avg
order by average_added DESC limit 5

--Alternate

WITH yearly_avg AS (
    SELECT 
        COUNT(*) AS total, 
        SPLIT_PART(date_added, ',', 2)::INT AS added_year
    FROM netflix
    WHERE country = 'India'
    GROUP BY added_year
)
SELECT 
    added_year, 
    total,
    ROUND((total::numeric / (SELECT SUM(total) FROM yearly_avg)) * 100, 2) AS pct_share
FROM yearly_avg
ORDER BY pct_share DESC
LIMIT 5;

--Alternate

SELECT 
    COUNT(*) AS yearly_content,
    EXTRACT(YEAR FROM TO_DATE(TRIM(date_added), 'Month DD, YYYY')) AS year_added,
    ROUND(
        COUNT(*)::numeric / SUM(COUNT(*)) OVER() * 100, 
        2
    ) AS avg_content_pct
FROM netflix
WHERE country = 'India'
GROUP BY year_added
ORDER BY avg_content_pct DESC
LIMIT 5;

--List all movies that are documentaries

select type, genre, title from 
	(Select *, Trim(unnest(string_to_array(listed_in, ','))) as genre
	from netflix
	) as movie_type

where type = 'Movie' and genre = 'Documentaries'

--Alternate

select type, title, listed_in
from netflix
where listed_in Ilike('%Documentaries%') and type = 'Movie'

--Find all content without a director

select * from netflix
where director is null

--Find how many movies actor 'Salman Khan' appeared in last 10 years!

select * from netflix
where casts ILIKE('%Salman Khan%')
and release_year > EXTRACT(Year from Current_date) - 12


--Find the top 10 actors who have appeared in the most number of movies produced in India.

select TRIM(unnest(string_to_array(casts, ','))) as cast_name, count(*) as total_movies
from netflix
where type = 'Movie' and country ilike('%india%')
group by 1
order by 2 DESC limit 10;

-- Categorize the content based on the presence of the keywords 'kill' and 'violence' in 
--the description field. Label content containing these keywords as 'Bad' and all other 
--content as 'Good'. Count how many items fall into each category.

Select * from netflix
where description ilike('%kill%') or description ilike('%violence%')

select *, 
Case
	when description ilike('%kill%') or description ilike('%violence%') then 'Bad_content'
	Else 'Good_content'
	END  As Category
from netflix

With category_table as (
select *, 
Case
	when description ilike('%kill%') or description ilike('%violence%') then 'Bad_content'
	Else 'Good_content'
	END  As Category
from netflix
)

select Category, count(*) from category_table
group by Category

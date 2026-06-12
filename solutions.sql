-- netflix sql project

CREATE TABLE netflix (
    show_id VARCHAR(6),
    type VARCHAR(7),
    title VARCHAR(110),
    director VARCHAR(210),
    casts VARCHAR(1000),
    country VARCHAR(150),
    date_added VARCHAR(50),
    release_year INT,
    rating VARCHAR(10),
    duration VARCHAR(15),
    listed_in VARCHAR(255),
    description VARCHAR(250)
);

-- DATA

select * from netflix;

-- 15 Business problems

-- 1. count how many number of tv shows and movies are there.

select type,count(*) as total from netflix 
group by type;

-- 2. Most common rating for tv shows and movies
select type , rating 
from(
select type , rating ,count(*) ,
rank() over( partition by type order by count(*) desc) as ranking
from netflix
group by 1,  2) as t1
where ranking = 1

-- List all the movies relesed in specific year(eg:2015)

select title , release_year  from netflix 
where type = 'Movie'
       and 
       release_year = 2015;

-- TOP 5 Countries with most content on netflix
select 
      unnest(string_to_array(country,',')) as new_country,
      count(show_id) as total_content
from netflix
group by 1
order by 2 desc 
limit(5);

-- Identify longest movie
select title , duration from netflix
where 
       type = 'Movie'
       and 
       duration = (select max(duration) from netflix);

-- Find the content that added in the 10 years
select * from netflix 
where to_date(date_added , 'month dd, yyyy') >= current_date- interval '10 years';

--find all the tv shows/ movies directed by rajiv chilaka

SELECT *
FROM netflix
WHERE director = 'Rajiv Chilaka';

-- List all the movies wiselect title , duration  from netflix

select * from netflix 
where type = 'TV Show'
      and 
      split_part(duration , ' ', 1) :: numeric > 5;

--Count the number of items in each genre

 select unnest(string_to_array(listed_in,',')) as genre  , count(show_id) as total_content from netflix 
 group by 1;
 
 ---- 10. Find each year and the average numbers of content release by India on netflix. 
-- return top 5 year with highest avg content release !


SELECT 
	country,
	release_year,
	COUNT(show_id) as total_release,
	ROUND(
		COUNT(show_id)::numeric/
								(SELECT COUNT(show_id) FROM netflix WHERE country = 'India')::numeric * 100 
		,2
		)
		as avg_release
FROM netflix
WHERE country = 'India' 
GROUP BY country, 2
ORDER BY avg_release DESC 
LIMIT 5


-- 11. List all movies that are documentaries
SELECT * FROM netflix
WHERE listed_in LIKE '%Documentaries'



-- 12. Find all content without a director
SELECT * FROM netflix
WHERE director is null


-- 13. Find how many movies actor 'Salman Khan' appeared in last 10 years!

SELECT * FROM netflix
WHERE 
	casts LIKE '%Salman Khan%'
	AND 
	release_year > EXTRACT(YEAR FROM CURRENT_DATE) - 10


-- 14. Find the top 10 actors who have appeared in the highest number of movies produced in India.



SELECT 
	UNNEST(STRING_TO_ARRAY(casts, ',')) as actor,
	COUNT(*)
FROM netflix
WHERE country = 'India'
GROUP BY 1
ORDER BY 2 DESC
LIMIT 10

/*
Question 15:
Categorize the content based on the presence of the keywords 'kill' and 'violence' in 
the description field. Label content containing these keywords as 'Bad' and all other 
content as 'Good'. Count how many items fall into each category.
*/


SELECT 
    category,
	TYPE,
    COUNT(*) AS content_count
FROM (
    SELECT 
		*,
        CASE 
            WHEN description ILIKE '%kill%' OR description ILIKE '%violence%' THEN 'Bad'
            ELSE 'Good'
        END AS category
    FROM netflix
) AS categorized_content
GROUP BY 1,2
ORDER BY 2




-- End of reports
 s
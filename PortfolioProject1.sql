Select Location,date, total_cases, new_cases, total_deaths , population
From CovidDeaths
Where Continent is not null 
order by 1,2

--Total Cases vs Total Deaths
Select Location,date, total_cases, total_deaths , (total_deaths/total_cases)*100 as DeathPercentage
From CovidDeaths
Where Location = 'India' and
Continent is not null
order by 1,2

--Looking at Total Cases vs Population
Select Location,date, total_cases, total_deaths , (total_cases/Population)*100 as InfectedPopulationInfected
From CovidDeaths
Where Location = 'India'
And Continent is not null
order by 1,2

-- countries with highest infection rate compared to Population
Select Location,Population, MAX(total_cases) AS Highest_infectionCount, MAX((total_cases/Population))*100 as Highest_Percent_PopulationInfected
From CovidDeaths
Where Continent is not null 
Group by Location , Population
order by 4 desc

--counties with highest deathCount 

Select Location, MAX(cast(total_deaths as int)) as Total_Death_Count
From CovidDeaths
Where Continent is not null 
Group by Location 
order by Total_Death_Count desc 

----continents with highest deathCount per population

Select continent, MAX(cast(total_deaths as int)) as Total_Death_Count
From CovidDeaths
Where Continent is not null 
Group by continent
order by Total_Death_Count desc 

-- Global numbers
Select   SUM(new_cases) as total_newcases , SUM(cast(new_deaths as int)) as total_newdeaths, (SUM(cast(new_deaths as int))/SUM(new_cases))*100 DeathPercentage
From CovidDeaths
Where  Continent is not null
--group by date
order by 1,2


select cd.continent , cd.location ,cd.date, cd.population, cv.new_vaccinations,
sum(cast(cv.new_vaccinations as int)) over (partition by cd.Location order by cd.location,cd.date) as Rollingtotal_vaccinations
--(sum(cast(cv.new_vaccinations as int)) over (partition by cd.Location order by cd.location,cd.date)/cd.population)*100 vaccinated_population
from CovidDeaths cd
join CovidVaccinations cv
on cd.location=cv.location   
and cd.date=cv.date
where cd.continent is not null
order by 2,3

--use CTE
WITH PopvsVac (continent, location, date, population,new_vaccinations ,rollingtotal_vaccinations)
as
(
select cd.continent , cd.location ,cd.date, cd.population, cv.new_vaccinations,
sum(cast(cv.new_vaccinations as int)) over (partition by cd.Location order by cd.location,cd.date) as Rollingtotal_vaccinations
--(sum(cast(cv.new_vaccinations as int)) over (partition by cd.Location order by cd.location,cd.date)/cd.population)*100 vaccinated_population
from CovidDeaths cd
join CovidVaccinations cv
on cd.location=cv.location   
and cd.date=cv.date
--where cd.continent is not null
--order by 2,3
)
select*,(rollingtotal_Vaccinations/population)*100 rollingtotal_per_population
from PopvsVac


--Temp table
Drop table if exists #PercentPopulationVaccinated
Create Table #PercentPopulationVaccinated
( continent varchar(255),
location varchar(255),
date datetime,
population numeric,
new_vaccinations numeric,
rollingtotal_vaccinations numeric)

insert into #PercentPopulationVaccinated
select cd.continent , cd.location ,cd.date, cd.population, cv.new_vaccinations,
sum(cast(cv.new_vaccinations as int)) over (partition by cd.Location order by cd.location,cd.date) as Rollingtotal_vaccinations
--(sum(cast(cv.new_vaccinations as int)) over (partition by cd.Location order by cd.location,cd.date)/cd.population)*100 vaccinated_population
from CovidDeaths cd
join CovidVaccinations cv
on cd.location=cv.location   
and cd.date=cv.date
where cd.continent is not null
--order by 2,3
select*,(rollingtotal_Vaccinations/population)*100 rollingtotal_per_population
from #PercentPopulationVaccinated

--creating view
create view VIEW_PERCENTPOPULATIONVACCINATED AS
(select cd.continent , cd.location ,cd.date, cd.population, cv.new_vaccinations,
sum(cast(cv.new_vaccinations as int)) over (partition by cd.Location order by cd.location,cd.date) as Rollingtotal_vaccinations
--(sum(cast(cv.new_vaccinations as int)) over (partition by cd.Location order by cd.location,cd.date)/cd.population)*100 vaccinated_population
from CovidDeaths cd
join CovidVaccinations cv
on cd.location=cv.location   
and cd.date=cv.date
where cd.continent is not null
--order by 2,3)


SELECT*
FROM VIEW_PERCENTPOPULATIONVACCINATED
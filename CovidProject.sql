SELECT *
FROM COVID_PROJECT..CovidDeaths
ORDER BY 3,4

--SELECT *
--FROM COVID_PROJECT..CovidVaccinations
--ORDER BY 3,4

-- START USING OUR TABLES
SELECT location, date, total_cases, new_cases, total_deaths, population
FROM COVID_PROJECT..CovidDeaths
ORDER BY 1,2

-- Looking at Total Cases vs Total Deaths
/*
	IN Indonesia, in 30 April 2021,
	Total cases reach 1.668.368.
	Where death is 45.521
	If you caught COVID in Indonesia back then and were a confirmed case, 
	the average chance of dying was 2.7%
*/
SELECT location, date, total_cases, total_deaths, (total_deaths/total_cases * 100) AS DeathPercentages
FROM COVID_PROJECT..CovidDeaths
WHERE location LIKE '%indonesia%'
ORDER BY 1,2

-- Looking at Total Cases vs Population
/*
	IN Indonesia, in 30 April 2021,
	Where populatin is 273.523.621
	Total cases reach 1.668.368
	Meaning, its about 0.6% of population got infected
*/
SELECT location, date, population, total_cases, (total_cases/population)*100 AS PopulationPercentages
FROM COVID_PROJECT..CovidDeaths
WHERE location LIKE '%indonesia%'
ORDER BY 1,2

-- Looking at countries with Highest Infection compared to Population
/*
	In Andorra, the HIGHEST total covid cases (cumulative) is 13232. 
	and its where the population is reach 77265.
	Which makes it about 17% of total population.
	The highest country based on Highest Population Percentages
*/
SELECT location, population, MAX(total_cases) as MaximumTotalCases, MAX((total_cases/population))*100 AS PopulationMaxPercentages
FROM COVID_PROJECT..CovidDeaths
GROUP BY location, population
ORDER BY PopulationMaxPercentages DESC

-- Showing countries with Highest Deaths per Population
/*
	United States is the highest with 576.232

	Error: In the table, some continent is NULL
		   which make the location fill as the continent, like 'Asia'
		   In here, we don't want to count 'Asia' as country
*/
SELECT location, MAX(cast(total_deaths as int)) as TotalDeathsCount
FROM COVID_PROJECT..CovidDeaths
WHERE continent is NOT NULL
GROUP BY location
ORDER BY TotalDeathsCount DESC


-- Showing continents with Highest Deaths per Population

SELECT continent, MAX(cast(total_deaths as int)) as TotalDeathsCount
FROM COVID_PROJECT..CovidDeaths
WHERE continent is NOT NULL
GROUP BY continent
ORDER BY TotalDeathsCount DESC


-- Global numbers
/*
	If we SUM the new cases, we'll add new cases from very top to the end, to get total
	Same thing with new deaths. That will be the sum total of around the world where continent is not null
*/
SELECT SUM(new_cases) as TotalCases, SUM(cast(new_deaths as int)) as TotalDeaths, 
SUM(cast(new_deaths as int))/SUM(new_cases)*100 as DeathPercentages
FROM COVID_PROJECT..CovidDeaths
WHERE continent is NOT NULL
ORDER BY 1



-- Work wit CovidVaccinations Table

SELECT *
FROM COVID_PROJECT..CovidVaccinations

/*
	new_vaccinations → doses given on that specific day.
	TotalPeopleVaccinated → running sum of new_vaccinations across all previous days in each Country.
	EX: 2021-03-23  Zimbabwe    14862927  1623   43883
		2021-03-24  Zimbabwe    14862927  6696   50579
	On 24 March, Zimbabwe got 6696 new_vaccinations
	TotalPeopleVaccinated from previous day is 43883 + 6696 = 50579
	So this is tracking is people in zimbabwe daily vaccination rate (is it speeding up or slowing down)
	and track overall progress (how many people has been vaccinated 
*/
SELECT dea.continent, dea.location, dea.population, vac.new_vaccinations,
	SUM(CONVERT(int, vac.new_vaccinations)) OVER 
	(PARTITION BY dea.location ORDER BY dea.location, dea.date) AS TotalPeopleVaccinated
FROM COVID_PROJECT..CovidDeaths AS dea
JOIN COVID_PROJECT..CovidVaccinations AS vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent is NOT NULL
ORDER BY 2, 3

/*	We can't use this column we creadted to do operation SUM(CONVERT(int, vac.new_vaccinations)) OVER 
	(PARTITION BY dea.location ORDER BY dea.location, dea.date) AS TotalPeopleVaccinated

	So we need CTE or Temp Table
*/

-- Create CTE
WITH PopulationVsVaccinated (continet, location, population, new_cases, total_cases, TotalCasesInPopulationPercentage, new_vaccinations, TotalPeopleVaccinated)
AS
(
	SELECT dea.continent, dea.location, dea.population, dea.new_cases, dea.total_cases, 
	(dea.total_cases/dea.population)*100 AS TotalCasesInPopulationPercentage,
	vac.new_vaccinations,
	SUM(CONVERT(int, vac.new_vaccinations)) OVER 
	(PARTITION BY dea.location ORDER BY dea.location, dea.date) AS TotalPeopleVaccinated
	FROM COVID_PROJECT..CovidDeaths AS dea
	JOIN COVID_PROJECT..CovidVaccinations AS vac
		ON dea.location = vac.location
		AND dea.date = vac.date
	WHERE dea.continent is NOT NULL
)
/*
	Africa	Zimbabwe	14862927	32	36749	0.247252778675425	6696	50579	0.340303091039874
	So in Zimbabwe there are 50579 people got vaccinated, which around 0.34% of its population
	While the Total Cases is 36749, about 0.24% of its population
*/
SELECT *, (TotalPeopleVaccinated/population)*100 AS PeopleVaccinatedInPopulationPercentage 
FROM PopulationVsVaccinated

-- Using Temp Table

DROP TABLE IF exists #Temp_PopulationVaccinated
CREATE TABLE #Temp_PopulationVaccinated
(
continent nvarchar(255),
location nvarchar(255),
date datetime,
population numeric,
new_cases numeric,
total_cases numeric,
TotalCasesInPopulationPercentage numeric,
new_vaccinations numeric,
TotalPeopleVaccinated numeric
)

INSERT INTO #Temp_PopulationVaccinated
SELECT dea.continent, dea.location, dea.date, dea.population, dea.new_cases, dea.total_cases, 
(dea.total_cases/dea.population)*100 AS TotalCasesInPopulationPercentage,
CONVERT(int, vac.new_vaccinations) AS new_vaccinations, SUM(CONVERT(int, vac.new_vaccinations)) OVER 
(PARTITION BY dea.location ORDER BY dea.location, dea.date) AS TotalPeopleVaccinated
FROM COVID_PROJECT..CovidDeaths AS dea
JOIN COVID_PROJECT..CovidVaccinations AS vac
	ON dea.location = vac.location
	AND dea.date = vac.date
/*
	North America	United States	2021-04-30 00:00:00.000	331002647	57922	32346971	10	2799184	227590819  68.7580057328061186
	In US, at the end of record,
	There are about 68% of population that got vaccinated (227590819  68.7580057328061186)
*/
SELECT *, (TotalPeopleVaccinated/population)*100 AS PeopleVaccinatedInPopulationPercentage 
FROM #Temp_PopulationVaccinated
WHERE location LIKE '%states%'
ORDER BY 2,3 


-- Create view for visualization

CREATE VIEW PopulationVaccinated
AS
SELECT dea.continent, dea.location, dea.date, dea.population, dea.new_cases, dea.total_cases, 
(dea.total_cases/dea.population)*100 AS TotalCasesInPopulationPercentage,
CONVERT(int, vac.new_vaccinations) AS new_vaccinations, SUM(CONVERT(int, vac.new_vaccinations)) OVER 
(PARTITION BY dea.location ORDER BY dea.location, dea.date) AS TotalPeopleVaccinated
FROM COVID_PROJECT..CovidDeaths AS dea
JOIN COVID_PROJECT..CovidVaccinations AS vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent is NOT NULL

SELECT *
FROM PopulationVaccinated
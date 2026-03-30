/*
Covid 19 Data Exploration 

Skills used: Joins, CTE's, Temp Tables, Windows Functions, Aggregate Functions, Creating Views, Converting Data Types
*/

-- 1. DATA SETUP & CLEANING
-- ==========================================================
-- We imported as nvarchar(max), so we must fix the types first to do math.

SET DATEFORMAT dmy;

ALTER TABLE CovidDeaths ALTER COLUMN date date;
ALTER TABLE CovidDeaths ALTER COLUMN population float;
ALTER TABLE CovidDeaths ALTER COLUMN total_cases float;
ALTER TABLE CovidDeaths ALTER COLUMN new_cases float;
ALTER TABLE CovidDeaths ALTER COLUMN total_deaths float;
ALTER TABLE CovidDeaths ALTER COLUMN new_deaths float;

ALTER TABLE CovidVaccinations ALTER COLUMN date date;
ALTER TABLE CovidVaccinations ALTER COLUMN new_vaccinations float;

-- ==========================================================
-- 2. BASIC EXPLORATION
-- ==========================================================

-- Select Data that we are going to be starting with

SELECT location, date, total_cases, new_cases, total_deaths, population
FROM CovidDeaths
WHERE continent IS NOT NULL 
ORDER BY 1,2


-- Total Cases vs Total Deaths
-- Shows likelihood of dying if you contract covid in your country

SELECT location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
FROM CovidDeaths
WHERE location LIKE '%states%'
  AND continent IS NOT NULL 
ORDER BY 1,2


-- Total Cases vs Population
-- Shows what percentage of population infected with Covid

SELECT location, date, population, total_cases, (total_cases/population)*100 as PercentPopulationInfected
FROM CovidDeaths
ORDER BY 1,2


-- Countries with Highest Infection Rate compared to Population

SELECT location, population, MAX(total_cases) as HighestInfectionCount,  Max((total_cases/population))*100 as PercentPopulationInfected
FROM CovidDeaths
GROUP BY location, population
ORDER BY PercentPopulationInfected DESC


-- Countries with Highest Death Count per Population

SELECT location, MAX(total_deaths) as TotalDeathCount
FROM CovidDeaths
WHERE continent IS NOT NULL 
GROUP BY location
ORDER BY TotalDeathCount DESC


-- ==========================================================
-- 3. CONTINENTAL SUMMARIES
-- ==========================================================

-- Showing continents with the highest death count per population

SELECT continent, MAX(total_deaths) as TotalDeathCount
FROM CovidDeaths
WHERE continent IS NOT NULL 
GROUP BY continent
ORDER BY TotalDeathCount DESC


-- ==========================================================
-- 4. ADVANCED ANALYSIS (JOINING TABLES & ROLLING TOTALS)
-- ==========================================================

-- Using CTE to perform Calculation on Partition By in previous query

WITH PopVsVac(date,location,RollingPeopleVaccinated,population)
as
(
SELECT dea.date,dea.location,
SUM(vacc.new_vaccinations)
OVER (Partition by dea.location Order by dea.location, dea.date) as RollingPeopleVaccinationted,
dea.population
FROM CovidDeaths dea
JOIN CovidVaccinations vacc
ON dea.location=vacc.location
and 
dea.date=vacc.date
WHERE dea.continent IS NOT NULL)

SELECT * ,(RollingPeopleVaccinated/Population)*100 as PercentageofRolling
FROM PopVsVac


--TEMP TABLE
-- Using Temp Table to perform Calculation on Partition By in previous query


DROP TABLE IF EXISTS #PercentPopulationVaccinated
CREATE TABLE #PercentPopulationVaccinated
(Date datetime,
Location nvarchar(255),
RollingPeopleVaccinationted float,
population float,
)
INSERT INTO #PercentPopulationVaccinated
SELECT dea.date,dea.location,
SUM(vacc.new_vaccinations)
OVER (Partition by dea.location Order by dea.location, dea.date) as RollingPeopleVaccinationted,
dea.population
FROM CovidDeaths dea
JOIN CovidVaccinations vacc
ON dea.location=vacc.location
and 
dea.date=vacc.date
WHERE dea.continent IS NOT NULL

SELECT *,(RollingPeopleVaccinationted/population)*100 as PercentVaccinated
FROM #PercentPopulationVaccinated


-- ==========================================================
-- 5. CREATING VIEWS FOR VISUALIZATION
-- ==========================================================


GO
CREATE VIEW PercentPopulationVaccinated as
SELECT dea.date,dea.location,
SUM(vacc.new_vaccinations)
OVER (Partition by dea.location Order by dea.location, dea.date) as RollingPeopleVaccinationted,
dea.population
FROM CovidDeaths dea
JOIN CovidVaccinations vacc
ON dea.location=vacc.location
and 
dea.date=vacc.date
WHERE dea.continent IS NOT NULL


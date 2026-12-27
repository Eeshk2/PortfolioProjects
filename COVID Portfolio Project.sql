SELECT * FROM PortfolioProject.CovidDeaths
Where continent is not null
ORDER BY 3 , 4;

SET SQL_SAFE_UPDATES = 0;
UPDATE PortfolioProject.CovidVaccinations
SET `date` = STR_TO_DATE(`date`, '%c/%e/%y');
ALTER TABLE PortfolioProject.CovidVaccinations
MODIFY `date` DATE;
SET SQL_SAFE_UPDATES = 1;

#SELECT * FROM PortfolioProject.CovidVaccinations order by 3,4;

Select location, date, total_cases, new_cases, total_deaths, population 
From PortfolioProject.CovidDeaths
order by location,date DESC

-- Looking at Total Cases vs Total Deaths 
-- Shows likelihood of dying if you contract covid in your country
Select location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage 
From PortfolioProject.CovidDeaths
Where location like '%states%'
order by location,date DESC;

-- Looking at countries with the Highest Infection Rate compared to Population 
Select location, population, MAX(total_cases) as HighestInfectionCount,MAX((total_cases/population))*100 as PercentPopulationInfected 
From PortfolioProject.CovidDeaths
-- Where location like '%states%'
GROUP BY location, population
order by PercentPopulationInfected DESC;

-- Breaking it down by continent 

-- Showing continents with the Highest death count per population
Select continent, MAX(cast(total_deaths as signed)) as TotalDeathCount 
From PortfolioProject.CovidDeaths
-- Where location like '%states%'
WHERE continent is not null
GROUP BY continent
order by TotalDeathCount desc;

-- Global Numbers 

Select STR_TO_DATE(date, '%c/%e/%y') AS date, SUM(new_cases) as total_cases, SUM(cast(new_deaths as signed)) as total_deaths, SUM(cast(new_deaths as signed))/SUM(new_cases)*100 as DeathPercentage
From PortfolioProject.CovidDeaths
where continent is not null
GROUP BY date
order by 1,2

-- Global total cases vs deaths percentage 
Select SUM(new_cases) as total_cases, SUM(cast(new_deaths as signed)) as total_deaths, SUM(cast(new_deaths as signed))/SUM(new_cases)*100 as DeathPercentage
From PortfolioProject.CovidDeaths
where continent is not null
-- GROUP BY date
order by 1,2



-- Joining two tables

Select *
From PortfolioProject.CovidDeaths dea
Join  PortfolioProject.CovidVaccinations vac
	On dea.location = vac.location
order by 2,3

-- Looking at Total population vs Vaccinations 

Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(CONVERT(NULLIF(vac.new_vaccinations, ''), SIGNED)) OVER (Partition by dea.location Order by dea.location, dea.date) as RollingPeopleVaccinated, -- (RollingPeopleVaccinated/population)*100
From PortfolioProject.CovidDeaths dea
Join  PortfolioProject.CovidVaccinations vac
	On dea.location = vac.location
    and dea.date = vac.date
WHERE dea.continent IS NOT NULL AND dea.continent <> ''
order by 2,3


-- USE CTE

With PopvsVac (Continent, Location, Date, Population, New_Vaccinations, RollingPeopleVaccinated)
as 
(
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(CONVERT(NULLIF(vac.new_vaccinations, ''), SIGNED)) OVER (Partition by dea.location Order by dea.location, dea.date) as RollingPeopleVaccinated -- (RollingPeopleVaccinated/population)*100
From PortfolioProject.CovidDeaths dea
Join  PortfolioProject.CovidVaccinations vac
	On dea.location = vac.location
    and dea.date = vac.date
WHERE dea.continent IS NOT NULL AND dea.continent <> ''
)
Select *, (RollingPeopleVaccinated/Population)*100
From PopvsVac

-- Error Code: 1064. You have an error in your SQL syntax; check the manual that corresponds to your MySQL server version for the right syntax to use near 'From PortfolioProject.CovidDeaths dea Join  PortfolioProject.CovidVaccinations v' at line 5


-- Creating View to store data for later visualizations 

Create View PortfolioProject.PercentPopulationVaccinated as 
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(CONVERT(NULLIF(vac.new_vaccinations, ''), SIGNED)) OVER (Partition by dea.location Order by dea.location, dea.date) as RollingPeopleVaccinated
From PortfolioProject.CovidDeaths dea
Join  PortfolioProject.CovidVaccinations vac
	On dea.location = vac.location
    and dea.date = vac.date
WHERE dea.continent IS NOT NULL AND dea.continent <> ''

Select * 
FROM PercentPopulationVaccinated
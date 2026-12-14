select *
from DataProject..covidDeaths
where continent is not null
order by 3,4

--Select *
--From DataProject..covidVaccines
--order by 3,4

Select country, date, total_cases,new_cases, total_deaths, population
From DataProject..covidDeaths
where continent is not null
order by 1,2

--total cases vs total deaths(can show how likely death is when contracting covid in your country)

Select country, date, total_cases, total_deaths, (total_deaths/NULLIF(total_cases, 0))*100 as death_percentage
From DataProject..covidDeaths
where country like '%states%' and continent is not null
order by 1,2

--total cases vs population

Select country, date, population, total_cases, (total_cases/NULLIF(population, 0))*100 as covidpop_percentage
From DataProject..covidDeaths
Where country like '%states%' and continent is not null
order by 1,2

--countries with highest infection rate v population

Select country, population, MAX(total_cases) as highest_infection_cases, (MAX(total_cases)/NULLIF(population, 0))*100 as infection_percentage_pop
From DataProject..covidDeaths
where continent is not null
Group by country, population
order by infection_percentage_pop desc

--countries highest death count per population

Select country, MAX(total_deaths) as total_death_count
From DataProject..covidDeaths
where continent is not null
Group by country
order by total_death_count desc

--death count by continent

Select country, MAX(total_deaths) as total_death_count
From DataProject..covidDeaths
where continent is null
Group by country
order by total_death_count desc

--continents by highest death count per population

Select continent, MAX(total_deaths) as total_death_count
From DataProject..covidDeaths
where continent is not null
Group by continent
order by total_death_count desc

--global numbers

Select SUM(new_cases), SUM(new_deaths), (SUM(new_deaths)/NULLIF(SUM(new_cases), 0))*100 as death_percentage
From DataProject..covidDeaths
where continent is not null
--group by date
order by 1,2

--total population v vaccinations

select dea.continent, dea.country, dea.date, dea.population, vac.new_vaccinations
, SUM(vac.new_vaccinations) OVER (partition by dea.country order by dea.country, dea.date rows unbounded preceding) as people_vaccinated_rolling
, (people_vaccinated_rolling/population)*100
from DataProject..covidDeaths dea
join DataProject..covidVaccines vac
	on dea.country = vac.country
	and dea.date = vac.date
where dea.continent is not null
order by 2,3

--using CTE

with popvsvac (continent, country, date, population, new_vaccinations, people_vaccinated_rolling)
as
(
select dea.continent, dea.country, dea.date, dea.population, vac.new_vaccinations
, SUM(vac.new_vaccinations) OVER (partition by dea.country order by dea.country, dea.date rows unbounded preceding) as people_vaccinated_rolling
from DataProject..covidDeaths dea
join DataProject..covidVaccines vac
	on dea.country = vac.country
	and dea.date = vac.date
where dea.continent is not null
)
select*, (people_vaccinated_rolling/population)*100
from popvsvac

--temp table

DROP table if exists #PopulationVaccinePercentage
create table #PopulationVaccinePercentage
(
continent nvarchar(255),
country nvarchar(255),
date datetime,
population numeric,
new_vaccinations numeric,
people_vaccinated_rolling numeric
)

insert into #PopulationVaccinePercentage
select dea.continent, dea.country, dea.date, dea.population, vac.new_vaccinations
, SUM(vac.new_vaccinations) OVER (partition by dea.country order by dea.country, dea.date rows unbounded preceding) as people_vaccinated_rolling
from DataProject..covidDeaths dea
join DataProject..covidVaccines vac
	on dea.country = vac.country
	and dea.date = vac.date
--where dea.continent is not null

select*, (people_vaccinated_rolling/population)*100
from #PopulationVaccinePercentage

--create a view to store data for visualizations

create view PopulationVaccinePercentage as
select dea.continent, dea.country, dea.date, dea.population, vac.new_vaccinations
, SUM(vac.new_vaccinations) OVER (partition by dea.country order by dea.country, dea.date rows unbounded preceding) as people_vaccinated_rolling
from DataProject..covidDeaths dea
join DataProject..covidVaccines vac
	on dea.country = vac.country
	and dea.date = vac.date
where dea.continent is not null

# Webshop Java DB

Detta är ett backend-projekt för en grundläggande webshop-applikation byggd i Java med
MySQL. Projektet demonstrerar databasdesign, SQL-frågor och integration
mellan Java och en relationsdatabas. Databasen körs via Docker Compose (MySQL i container). 
Anslutning kan ske via valfri SQL-klient eller direkt i containern.

## Tekniker

- Java
- Maven (build & dependency management)
- MySQL
- JDBC (mysql-connector-j)
- Docker (docker-compose)

## Innehåll

- Skapande av tabeller och testdata (SQL)
- Färdiga queries
- Stored procedure för att lägga till produkter i varukorg
- ER-diagram och relationsmodell
- Java-applikation som ansluter till databasen

## Konfiguration

Känsliga uppgifter (t.ex. databaslösenord) hanteras via lokala miljövariabler (.env) och är
inte inkluderade i repositoryt.

> En mall för lokala inställningar finns i filen `.env.example`.

<h2 align="center">Databasstruktur och relationsmodell</h2>

<p align="center">
  <img src="docs/ER_diagram_webshop.png" alt="ER-diagram för webshop-databasen">
  <br>
  <em>ER-diagram som visar relationer mellan kunder, ordrar, produkter, kategorier och varumärken i webshop-systemet.</em>
</p>

<h2 align="center">Exekvering av SQL-frågor och lagrad procedur</h2>

<p align="center">
  <img src="docs/mysql_workbench_queries.png" alt="SQL-frågor och lagrad procedur i webshop-databasen">
  <br>
  <em>Exempel på queries och stored procedure som körs mot webshop-databasen.</em>
</p>


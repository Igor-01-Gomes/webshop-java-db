# Webshop Java DB

## Overview

Webshop Java DB is a backend project that demonstrates the development of a simple webshop using Java and MySQL. The project focuses on relational database design, SQL queries, stored procedures, and Java database integration through JDBC.

The database runs inside a Docker container using Docker Compose, allowing connections through any SQL client or directly from the container.

---

## Features

- Relational database design
- Java integration with MySQL using JDBC
- Docker Compose environment
- SQL scripts for schema creation and sample data
- Stored procedure for adding products to a shopping cart
- Entity Relationship (ER) diagram
- Relational database model
- Environment variable configuration

---

## Tech Stack

- Java
- Maven
- MySQL
- JDBC (mysql-connector-j)
- Docker
- Docker Compose

---

## Architecture

```text
Java Application
        │
        ▼
JDBC
        │
        ▼
MySQL Database
        │
        ▼
Docker Container
```

---

## Project Structure

```text
src
├── main
│   ├── java
│   └── resources
├── database
│   ├── schema
│   ├── queries
│   └── procedures
└── docs
```

---

## Database Features

The project includes:

- Database schema creation
- Sample data for testing
- SQL queries
- Stored procedure for adding products to a shopping cart
- ER diagram
- Relational database model
- Java application connected through JDBC

---

## Environment Variables

Create a `.env` file in the project root (or configure the variables directly in your operating system).

```env
DB_HOST=localhost
DB_PORT=3306
DB_NAME=webshop
DB_USERNAME=root
DB_PASSWORD=your_password
```

Sensitive information such as database credentials is stored outside the source code using environment variables.

A template is available in the `.env.example` file.

---

## Getting Started

### Requirements

- Java
- Maven
- Docker
- Docker Compose

### Configuration

1. Create a `.env` file using `.env.example`.
2. Start the MySQL container with Docker Compose.
3. Execute the SQL scripts to create the database schema and sample data.
4. Run the Java application.

### Run

```bash
docker compose up -d

mvn clean package

mvn exec:java
```

---

## Learning Objectives

This project was created to practice:

- Relational database design
- SQL queries
- Stored procedures
- JDBC
- Java database integration
- Docker Compose
- Environment variable management
- Backend application development

---

## Database Structure

<p align="center">
  <img src="docs/ER_diagram_webshop.png" alt="Webshop Database ER Diagram">
  <br>
  <em>Entity Relationship diagram illustrating the relationships between customers, orders, products, categories and brands.</em>
</p>

---

## SQL Queries and Stored Procedure

<p align="center">
  <img src="docs/mysql_workbench_queries.png" alt="SQL Queries and Stored Procedure">
  <br>
  <em>Example of SQL queries and the stored procedure executed against the webshop database.</em>
</p>

---

## Contact

**Igor Gomes**  
DevOps Engineer | Java Developer

**Email:** [igor.gomes.u@gmail.com](mailto:igor.gomes.u@gmail.com)  
**LinkedIn:** [Igor Gomes](https://www.linkedin.com/in/igor-gomes-5b6184290)
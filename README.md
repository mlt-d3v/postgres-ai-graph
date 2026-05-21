# PostgreSQL AI-Graph Database Stack

[![CI/CD Build Status](https://github.com/mlt-d3v/postgres-ai-graph/actions/workflows/ci.yml/badge.svg)](https://github.com/mlt-d3v/postgres-ai-graph/actions)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-15-blue.svg)](https://www.postgresql.org/)
[![pgvector](https://img.shields.io/badge/pgvector-0.8.0-red.svg)](https://github.com/pgvector/pgvector)
[![Apache AGE](https://img.shields.io/badge/Apache_AGE-PG15-orange.svg)](https://age.apache.org/)
[![PostgresML](https://img.shields.io/badge/PostgresML-2.10.0-green.svg)](https://postgresml.org/)

An advanced, containerized database stack that combines **Vector Similarity Search (pgvector)**, **Graph Database traversal (Apache AGE)**, and **In-Database Machine Learning (PostgresML)** inside a single PostgreSQL engine. This setup is optimized for Agentic memory, GraphRAG, and local AI reasoning.

---

## 🏗️ Architecture

Instead of orchestrating three separate database platforms (vector DB, graph DB, and relational DB) along with an external inference API, this stack unifies them inside the PostgreSQL engine:

```
                  ┌─────────────────────────────────────────┐
                  │            PostgreSQL Server            │
                  │                                         │
                  │  ┌────────────┐   ┌──────────────────┐  │
  User / App ────┼─►│ pgvector   │◄──►│ PostgresML (pgml)│  │
                  │  │ (Embeddings│   │ (Local Models,   │  │
                  │  │  & ANN)    │   │  Inference)      │  │
                  │  └────────────┘   └──────────────────┘  │
                  │         ▲                               │
                  │         │                               │
                  │  ┌──────▼─────┐                         │
                  │  │ Apache AGE │                         │
                  │  │ (Cypher    │                         │
                  │  │  Graphs)   │                         │
                  │  └────────────┘                         │
                  └─────────────────────────────────────────┘
```

---

## ⚡ Quick Start

### 1. Prerequisites
Ensure you have the following installed:
* [Docker & Docker Compose](https://www.docker.com/)
* [Git](https://git-scm.com/)

### 2. Clone and Start the Database
Clone the repository and spin up the database container:
```bash
git clone https://github.com/mlt-d3v/postgres-ai-graph.git
cd postgres-ai-graph
docker-compose up -d
```

On first startup, the custom `Dockerfile` will compile `pgvector 0.8.0` and `Apache AGE` on top of the PostgresML image. The database will initialize using `init.sql`.

---

## 🔧 Database Schema & Initialization

The database automatically configures the extensions and sets up test records using `init.sql`:
* **pgvector:** Enabled with `CREATE EXTENSION vector;`.
* **PostgresML:** Enabled with `CREATE EXTENSION pgml;`.
* **Apache AGE:** Enabled with `CREATE EXTENSION age;` and loaded into the active runtime.

### Embedding & Vector Storage:
Embeddings are generated directly inside the database using Hugging Face models:
```sql
INSERT INTO documentation_nodes (title, content, embedding) VALUES
(
    'Introduction to pgvector',
    'pgvector is an open-source extension for PostgreSQL...',
    pgml.embed('intfloat/e5-small-v2', 'pgvector is an open-source extension for PostgreSQL...')
);
```

### Graph Database Creation:
Nodes and relationships are created inside a graph namespace using openCypher syntax:
```sql
SELECT create_graph('documentation_graph');
SELECT * FROM cypher('documentation_graph', $$
    CREATE (v1:Topic {name: "pgvector", type: "Vector Storage"})
    CREATE (v2:Topic {name: "Apache AGE", type: "Graph Engine"})
    CREATE (v4:Topic {name: "GraphRAG", type: "Architecture Pattern"})
    CREATE (v4)-[:USES]->(v1)
    CREATE (v4)-[:USES]->(v2)
$$) as (result agtype);
```

---

## 💻 Connecting Your Applications

### Python Example
Run the python app to perform semantic search and query the graph:
```bash
pip install psycopg2-binary
python app_example.py
```

### Node.js Example
Run the Node.js script:
```bash
npm install pg
node app_example.js
```

---

## 🛠️ Configuration & Customization

To spawn a new database folder using this template, you can run the provided scaffolding script:
```bash
chmod +x create-postgres-ai.sh
./create-postgres-ai.sh <target-directory> [database-name]
```

### Key Postgres Configuration Settings
If you run this stack in a custom environment, you must include the following settings in your `postgresql.conf`:
```ini
# Preload the memory structures for both extensions
shared_preload_libraries = 'pgml, age'

# Add the AGE catalog namespace to your query search path
search_path = '$user, public, ag_catalog'
```

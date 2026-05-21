-- ==========================================
-- 1. Enable Database Extensions
-- ==========================================

-- Enable pgvector (v0.8.0) for vector search
CREATE EXTENSION IF NOT EXISTS vector;

-- Enable PostgresML for in-database Machine Learning
CREATE EXTENSION IF NOT EXISTS pgml;

-- Enable Apache AGE for graph database structures
CREATE EXTENSION IF NOT EXISTS age;

-- Load Apache AGE into the runtime and search path
LOAD 'age';
SET search_path = public, ag_catalog;

-- ==========================================
-- 2. Setup Vector Search & Machine Learning
-- ==========================================

-- Create a table to store documentation sections with their vector embeddings
CREATE TABLE IF NOT EXISTS documentation_nodes (
    id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    -- 384 dimensions matches the output of the 'intfloat/e5-small-v2' model
    embedding VECTOR(384)
);

-- Insert dummy documentation content and generate embeddings using PostgresML in SQL
-- Note: 'pgml.embed' downloads and caches the model from Hugging Face on its first run.
INSERT INTO documentation_nodes (title, content, embedding) VALUES
(
    'Introduction to pgvector',
    'pgvector is an open-source extension for PostgreSQL that enables storing and searching vector embeddings. It supports exact and approximate nearest neighbor search, L2 distance, inner product, and cosine distance.',
    pgml.embed('intfloat/e5-small-v2', 'pgvector is an open-source extension for PostgreSQL that enables storing and searching vector embeddings. It supports exact and approximate nearest neighbor search, L2 distance, inner product, and cosine distance.')
),
(
    'What is Apache AGE?',
    'Apache AGE is a PostgreSQL extension that provides graph database functionality. It is inspired by Cypher, Neo4j''s graph query language, allowing users to query graph structures using Cypher queries embedded inside SQL.',
    pgml.embed('intfloat/e5-small-v2', 'What is Apache AGE? Apache AGE is a PostgreSQL extension that provides graph database functionality. It is inspired by Cypher, Neo4j''s graph query language, allowing users to query graph structures using Cypher queries embedded inside SQL.')
),
(
    'Understanding PostgresML',
    'PostgresML is a machine learning extension for PostgreSQL. It allows you to train models, generate embeddings, and run inference using SQL. You can leverage models from Hugging Face directly within your database queries.',
    pgml.embed('intfloat/e5-small-v2', 'Understanding PostgresML. PostgresML is a machine learning extension for PostgreSQL. It allows you to train models, generate embeddings, and run inference using SQL. You can leverage models from Hugging Face directly within your database queries.')
);

-- ==========================================
-- 3. Setup Apache AGE Graph structures
-- ==========================================

-- Create the graph namespace
SELECT create_graph('documentation_graph');

-- Initialize vertices (nodes) and edges (relations) within the graph
-- This maps connections between different documentation topics
SELECT * FROM cypher('documentation_graph', $$
    CREATE (v1:Topic {name: "pgvector", type: "Vector Storage"})
    CREATE (v2:Topic {name: "Apache AGE", type: "Graph Engine"})
    CREATE (v3:Topic {name: "PostgresML", type: "Machine Learning"})
    CREATE (v4:Topic {name: "GraphRAG", type: "Architecture Pattern"})
    
    -- Create relationships
    CREATE (v4)-[:USES]->(v1)
    CREATE (v4)-[:USES]->(v2)
    CREATE (v3)-[:INTEGRATES_WITH]->(v1)
$$) as (result agtype);

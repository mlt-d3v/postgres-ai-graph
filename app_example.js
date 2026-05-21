#!/usr/bin/env node
const { Client } = require('pg');

const client = new Client({
  connectionString: 'postgresql://postgres:postgrespassword@localhost:5432/postgres_ai'
});

async function run() {
  console.log('Connecting to PostgreSQL database...');
  try {
    await client.connect();
  } catch (err) {
    console.error('Connection error:', err.message);
    console.log('Make sure your docker container is running (docker-compose up -d)');
    process.exit(1);
  }

  try {
    // 1. Check extension versions
    console.log('\n--- Checking Installed Extensions ---');
    const extRes = await client.query(`
      SELECT extname, extversion 
      FROM pg_extension 
      WHERE extname IN ('vector', 'pgml', 'age');
    `);
    extRes.rows.forEach(row => {
      console.log(`Extension: ${row.extname} (Version: ${row.extversion})`);
    });

    // 2. Vector Search (using pgvector + PostgresML)
    console.log('\n--- Running AI Embedding & Vector Search (pgvector + pgML) ---');
    const searchQuery = 'How can I store embeddings and do similarity search in Postgres?';
    console.log(`Searching for: "${searchQuery}"`);

    const vectorRes = await client.query(`
      SELECT title, content, 1 - (embedding <=> pgml.embed('intfloat/e5-small-v2', $1)) AS similarity
      FROM documentation_nodes
      ORDER BY embedding <=> pgml.embed('intfloat/e5-small-v2', $1)
      LIMIT 1;
    `, [searchQuery]);

    if (vectorRes.rows.length > 0) {
      const bestMatch = vectorRes.rows[0];
      console.log(`Best Match (Similarity: ${parseFloat(bestMatch.similarity).toFixed(4)}):`);
      console.log(`Title: ${bestMatch.title}`);
      console.log(`Content: ${bestMatch.content}`);
    }

    // 3. Graph Database Search (using Apache AGE)
    console.log('\n--- Running Graph Traversals (Apache AGE) ---');
    
    // Load age and set search path
    await client.query("LOAD 'age';");
    await client.query("SET search_path = public, ag_catalog;");

    console.log("Querying graph: 'What does GraphRAG use?'");
    const graphRes = await client.query(`
      SELECT * FROM cypher('documentation_graph', $$
        MATCH (a:Topic {name: "GraphRAG"})-[:USES]->(dependency)
        RETURN dependency.name, dependency.type
      $$) as (dep_name agtype, dep_type agtype);
    `);

    console.log('GraphRAG uses:');
    graphRes.rows.forEach(row => {
      // Clean Apache AGE output representation (stripped of ::type annotations)
      const name = row.dep_name.replace(/"/g, '');
      const type = row.dep_type.replace(/"/g, '');
      console.log(` - ${name} (${type})`);
    });

  } catch (err) {
    console.error('Query execution error:', err);
  } finally {
    await client.end();
    console.log('\nExample run complete.');
  }
}

run();

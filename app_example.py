#!/usr/bin/env python3
import psycopg2
import json

# Connection parameters
CONN_STRING = "host=localhost port=5432 dbname=postgres_ai user=postgres password=postgrespassword"

def run_example():
    print("Connecting to PostgreSQL database...")
    try:
        conn = psycopg2.connect(CONN_STRING)
        conn.autocommit = True
        cursor = conn.cursor()
    except Exception as e:
        print(f"Error connecting to database: {e}")
        print("Make sure your docker container is running (docker-compose up -d)")
        return

    # 1. Check extension versions
    print("\n--- Checking Installed Extensions ---")
    cursor.execute("""
        SELECT extname, extversion 
        FROM pg_extension 
        WHERE extname IN ('vector', 'pgml', 'age');
    """)
    for name, version in cursor.fetchall():
        print(f"Extension: {name} (Version: {version})")

    # 2. Vector Search (using pgvector + PostgresML)
    print("\n--- Running AI Embedding & Vector Search (pgvector + pgML) ---")
    search_query = "How can I store embeddings and do similarity search in Postgres?"
    print(f"Searching for: '{search_query}'")
    
    # We generate an embedding on the fly using PostgresML and search using the <=> operator (cosine distance)
    cursor.execute("""
        SELECT title, content, 1 - (embedding <=> pgml.embed('intfloat/e5-small-v2', %s)) AS similarity
        FROM documentation_nodes
        ORDER BY embedding <=> pgml.embed('intfloat/e5-small-v2', %s)
        LIMIT 1;
    """, (search_query, search_query))
    
    row = cursor.fetchone()
    if row:
        title, content, similarity = row
        print(f"Best Match (Similarity: {similarity:.4f}):")
        print(f"Title: {title}")
        print(f"Content: {content}")

    # 3. Graph Database Search (using Apache AGE Cypher queries)
    print("\n--- Running Graph Traversals (Apache AGE) ---")
    
    # Enable Apache AGE search path and session settings
    cursor.execute("LOAD 'age';")
    cursor.execute("SET search_path = public, ag_catalog;")
    
    # Query: What topics does GraphRAG use?
    # Cypher syntax inside SQL returning agtype results
    print("Querying graph: 'What does GraphRAG use?'")
    cursor.execute("""
        SELECT * FROM cypher('documentation_graph', $$
            MATCH (a:Topic {name: "GraphRAG"})-[:USES]->(dependency)
            RETURN dependency.name, dependency.type
        $$) as (dep_name agtype, dep_type agtype);
    """)
    
    results = cursor.fetchall()
    print("GraphRAG uses:")
    for dep_name, dep_type in results:
        # Apache AGE returns data in agtype format (which resembles JSON)
        # We clean quotes for readability
        name = json.loads(dep_name)
        typ = json.loads(dep_type)
        print(f" - {name} ({typ})")

    cursor.close()
    conn.close()
    print("\nExample run complete.")

if __name__ == "__main__":
    run_example()

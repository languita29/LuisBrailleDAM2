# Graph Report - Gasolinera-JDBC  (2026-11-20)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 115 nodes · 226 edges · 11 communities (1 shown, 10 thin omitted)
- Extraction: 88% EXTRACTED · 12% INFERRED · 0% AMBIGUOUS · INFERRED: 27 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `a0f10789`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Community 0
- Community 1
- Community 2
- Community 3
- Community 5
- Community 6
- Community 7
- Community 9

## God Nodes (most connected - your core abstractions)
1. `Clientes` - 29 edges
2. `PagosRepostaje` - 27 edges
3. `GestionFicherosJSON` - 12 edges
4. `GestionFicherosCSV` - 9 edges
5. `InterfazFicheros` - 9 edges
6. `GestionPagos` - 6 edges
7. `GestionClientes` - 5 edges
8. `MigrarCSVToJson` - 3 edges
9. `Menu` - 3 edges
10. `Main` - 2 edges

## Surprising Connections (you probably didn't know these)
- `GestionFicherosJSON` --implements--> `InterfazFicheros`  [EXTRACTED]
  src/GestionFicherosJSON.java → src/InterfazFicheros.java
- `GestionFicherosCSV` --implements--> `InterfazFicheros`  [EXTRACTED]
  src/GestionFicherosCSV.java → src/InterfazFicheros.java

## Import Cycles
- None detected.

## Communities (11 total, 10 thin omitted)

### Community 3 - "Community 3"
Cohesion: 0.27
Nodes (3): GestionClientes, Main, Menu

## Knowledge Gaps
- **10 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Clientes` connect `Community 1` to `Community 0`, `Community 2`, `Community 3`, `Community 6`, `Community 7`?**
  _High betweenness centrality (0.263) - this node is a cross-community bridge._
- **Why does `PagosRepostaje` connect `Community 0` to `Community 2`, `Community 4`, `Community 6`, `Community 7`?**
  _High betweenness centrality (0.261) - this node is a cross-community bridge._
- **Why does `GestionFicherosJSON` connect `Community 2` to `Community 8`, `Community 1`, `Community 0`, `Community 7`?**
  _High betweenness centrality (0.203) - this node is a cross-community bridge._
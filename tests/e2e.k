import std;
import db_neo4j from "..";

fn main() {
    var g = db_neo4j::GraphDb { n: 4, .. };
    assert(db_neo4j::add_rel(g, 0, 1, 1));
    assert(db_neo4j::add_rel(g, 1, 2, 1));
    assert(db_neo4j::add_rel(g, 2, 3, 2));

    let r1 = db_neo4j::run_cypher(g, 10, 0, 1, 2);
    assert(r1.ok && r1.matched_nodes == 2);
    let r2 = db_neo4j::run_cypher(g, 11, 0, 1, 1);
    assert(r2.ok && r2.matched_nodes == 1);

    let bad = db_neo4j::run_cypher(g, 12, 0, 1, 9);
    assert(!bad.ok && bad.rc == 2 && bad.req_id == 12);
    assert(db_neo4j::neo4j_diagnostic(bad.rc) == "hop depth out of supported bounds");
    // edge coverage
    let inv = db_neo4j::run_cypher(g, 0, 0, 1, 2);
    assert(!inv.ok && inv.rc == 1 && db_neo4j::neo4j_diagnostic(inv.rc) == "invalid request id or start node");
    print("E2E OK");
}

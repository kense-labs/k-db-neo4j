namespace db_neo4j;

import std;
import .internal.db_neo4j_core;

struct GraphDb {
    n:       i64     = 0,
    adj_rel: i64[64] = [0; 64],
}

struct CypherResult {
    ok:            bool = false,
    rc:            i64  = 0,
    req_id:        i64  = 0,
    matched_nodes: i64  = 0,
}

inline fn neo4j_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid request id or start node"; }
    return "hop depth out of supported bounds";
}

inline fn add_rel(g: GraphDb&, u: i64, v: i64, label: i64) -> bool {
    if g.n <= 0 || g.n > 8 || u < 0 || u >= g.n || v < 0 || v >= g.n || label <= 0 { return false; }
    g.adj_rel[u * 8 + v] = label;
    return true;
}

inline fn run_cypher(g: GraphDb&, req_id: i64, start: i64, rel_label: i64, max_hops: i64) -> CypherResult {
    if req_id <= 0 || start < 0 || start >= g.n || rel_label <= 0 {
        return CypherResult { ok: false, rc: 1, req_id: req_id, matched_nodes: 0 };
    }
    if max_hops <= 0 || max_hops > 4 {
        return CypherResult { ok: false, rc: 2, req_id: req_id, matched_nodes: 0 };
    }
    let m = db_neo4j_core::bfs_labeled(start, g.n, rel_label, max_hops, g.adj_rel[..]);
    return CypherResult { ok: true, rc: 0, req_id: req_id, matched_nodes: m };
}

namespace db_neo4j_core;

import std;

inline fn bfs_labeled(src: i64, n: i64, rel: i64, max_hops: i64, adj_rel: const i64[:]) -> i64 {
    var dist: i64[8] = [-1; 8];
    var q:    i64[8] = [0; 8];
    var head: i64    = 0;
    var tail: i64    = 0;
    dist[src] = 0;
    q[tail] = src;
    tail += 1;
    var found: i64 = 0;
    while head < tail {
        let u = q[(head) & 7];
        head += 1;
        if dist[(u) & 7] >= max_hops { continue; }
        for v in 0..n {
            if adj_rel[(u * 8 + v) & 63] == rel && dist[(v) & 7] == -1 {
                dist[(v) & 7] = dist[(u) & 7] + 1;
                found += 1;
                q[(tail) & 7] = v;
                tail += 1;
            }
        }
    }
    return found;
}

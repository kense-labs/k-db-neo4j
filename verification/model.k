import std;
import db_neo4j from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var g = db_neo4j::GraphDb { n: 5, .. };
    db_neo4j::add_rel(g, 0, 1, 1);
    db_neo4j::add_rel(g, 1, 2, 1);
    db_neo4j::add_rel(g, 2, 3, 1);
    db_neo4j::add_rel(g, 3, 4, 1);
    var idx: i64 = 0;
    for start in 0..3 {
        for hops in 0..6 {
            for rel in 0..2 {
                let exp = rel > 0 && hops >= 1 && hops <= 4;
                let max_reach = 4 - start;
                let want = if hops < max_reach { hops } else { max_reach };
                let r = db_neo4j::run_cypher(g, 1, start, rel, hops);
                let post = if exp { r.rc == 0 && r.matched_nodes == want } else { r.rc > 0 && r.matched_nodes == 0 };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}

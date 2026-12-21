import std;
import template_cache from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for cap in 1..3 {
        for insert_cnt in 1..4 {
            for query_a in 2 {
                for src_match in 2 {
                    var c = template_cache::TemplateCache { capacity: cap, .. };
                    if insert_cnt >= 1 { assert(template_cache::put_template(c, "t1", "s1", "c1")); }
                    if insert_cnt >= 2 { assert(template_cache::put_template(c, "t2", "s2", "c2")); }
                    if insert_cnt >= 3 { assert(template_cache::put_template(c, "t3", "s3", "c3")); }
                    let qname = if query_a == 1 { "t1" } else { "t2" };
                    let qsrc = if query_a == 1 {
                        if src_match == 1 { "s1" } else { "s1_mod" }
                    } else {
                        if src_match == 1 { "s2" } else { "s2_mod" }
                    };
                    // t1 survives iff insert_cnt <= cap; t2 survives iff insert_cnt >= 2 && (insert_cnt - 1) <= cap
                    let present = if query_a == 1 { insert_cnt <= cap } else { insert_cnt >= 2 && (insert_cnt - 1) <= cap };
                    let expected = present && src_match == 1;
                    var got: u8[..63] = "";
                    let rc = template_cache::lookup_template(c, qname, qsrc, got);
                    let actual = rc == 0;
                    let want = if query_a == 1 { "c1" } else { "c2" };
                    let post = if expected {
                        got[..] == want && c.hits == 1 && c.misses == 0
                    } else {
                        got[..] == "" && c.hits == 0 && c.misses == 1
                    };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }

    // Exercise has_template, cached_count, invalidate, clear_cache
    var c2 = template_cache::TemplateCache { capacity: 2, .. };
    assert(template_cache::put_template(c2, "k1", "v1", "o1"));
    assert(template_cache::put_template(c2, "k2", "v2", "o2"));
    law(idx, true, template_cache::cached_count(c2) == 2 && template_cache::has_template(c2, "k1"), true);
    idx += 1;

    let inv = template_cache::invalidate(c2, "k1");
    law(idx, true, inv && template_cache::cached_count(c2) == 1, !template_cache::has_template(c2, "k1"));
    idx += 1;

    template_cache::clear_cache(c2);
    law(idx, true, template_cache::cached_count(c2) == 0, true);
}

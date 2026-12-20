import std;
import template_cache from "..";

fn main() {
    var cache = template_cache::TemplateCache { capacity: 2, .. };
    assert(template_cache::put_template(cache, "a", "srcA", "cmpA"));
    assert(template_cache::put_template(cache, "b", "srcB", "cmpB"));

    var got: u8[..63] = "";
    assert(template_cache::lookup_template(cache, "a", "srcA", got) == 0 && got[..] == "cmpA");

    // Source change invalidates cache entry
    let rc_s = template_cache::lookup_template(cache, "a", "srcA_v2", got);
    assert(rc_s == 1 && got[..] == "" && template_cache::cache_diagnostic(rc_s) == "miss");

    // Evicts oldest ("a") when inserting 3rd into cap=2
    assert(template_cache::put_template(cache, "c", "srcC", "cmpC"));
    assert(template_cache::lookup_template(cache, "a", "srcA", got) == 1);
    assert(template_cache::lookup_template(cache, "c", "srcC", got) == 0 && got[..] == "cmpC");
    print("E2E OK");
}

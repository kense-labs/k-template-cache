import std;
import template_cache from "..";

fn main() {
    var cache = template_cache::TemplateCache { capacity: 2, .. };
    assert(template_cache::put_template(cache, "a", "srcA", "cmpA"));
    assert(template_cache::put_template(cache, "b", "srcB", "cmpB"));
    assert(template_cache::cached_count(cache) == 2);
    assert(template_cache::has_template(cache, "a"));

    var got: u8[..63] = "";
    assert(template_cache::lookup_template(cache, "a", "srcA", got) == 0 && got[..] == "cmpA");

    // Source change invalidates cache entry
    let rc_s = template_cache::lookup_template(cache, "a", "srcA_v2", got);
    assert(rc_s == 1 && got[..] == "" && template_cache::cache_diagnostic(rc_s) == "miss");

    // Evicts oldest ("a") when inserting 3rd into cap=2
    assert(template_cache::put_template(cache, "c", "srcC", "cmpC"));
    assert(template_cache::lookup_template(cache, "a", "srcA", got) == 1);
    assert(template_cache::lookup_template(cache, "c", "srcC", got) == 0 && got[..] == "cmpC");

    // Invalidate & clear_cache
    assert(template_cache::invalidate(cache, "b"));
    assert(!template_cache::has_template(cache, "b"));
    assert(template_cache::cached_count(cache) == 1);
    template_cache::clear_cache(cache);
    assert(template_cache::cached_count(cache) == 0 && cache.hits == 0 && cache.misses == 0);

    // Invalid key, in-place update & diagnostic
    assert(!template_cache::put_template(cache, "", "s", "c"));
    assert(template_cache::put_template(cache, "c", "srcC2", "cmpC2"));
    assert(template_cache::lookup_template(cache, "c", "srcC2", got) == 0 && got[..] == "cmpC2");
    let rc_k = template_cache::lookup_template(cache, "", "s", got);
    assert(rc_k == 2 && template_cache::cache_diagnostic(rc_k) == "invalid_key");
    print("E2E OK");
}

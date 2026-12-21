namespace template_cache;

import std;
import .internal.template_cache_core;

struct CacheSlot {
    name:     u8[..23] = "",
    digest:   u64      = 0,
    compiled: u8[..63] = "",
    gen:      i64      = 0,
    used:     bool     = false,
}

struct TemplateCache {
    slots:    CacheSlot[4] = [CacheSlot { .. }; 4],
    capacity: i64          = 4,
    clock:    i64          = 0,
    hits:     i64          = 0,
    misses:   i64          = 0,
}

inline fn cache_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "hit"; }
    if rc == 1 { return "miss"; }
    return "invalid_key";
}

inline fn has_template(c: TemplateCache&, name: const u8[:]) -> bool {
    for i in c.capacity {
        if c.slots[i & 3].used && c.slots[i & 3].name[..] == name {
            return true;
        }
    }
    return false;
}

inline fn cached_count(c: TemplateCache&) -> i64 {
    var n: i64 = 0;
    for i in c.capacity {
        if c.slots[i & 3].used {
            n += 1;
        }
    }
    return n;
}

inline fn invalidate(c: TemplateCache&, name: const u8[:]) -> bool {
    for i in c.capacity {
        if c.slots[i & 3].used && c.slots[i & 3].name[..] == name {
            c.slots[i & 3].used = false;
            return true;
        }
    }
    return false;
}

inline fn clear_cache(c: TemplateCache&) {
    for i in 4 {
        c.slots[i].used = false;
    }
    c.clock = 0;
    c.hits = 0;
    c.misses = 0;
}

fn put_template(c: TemplateCache&, name: const u8[:], src: const u8[:], compiled: const u8[:]) -> bool {
    if name.len == 0 || name.len > 23 || compiled.len > 63 || c.capacity <= 0 || c.capacity > 4 {
        return false;
    }
    let dig = template_cache_core::source_digest(src);
    c.clock += 1;
    var target:     i64 = -1;
    var oldest_gen: i64 = 999999999;
    var oldest_idx: i64 = 0;
    for i in c.capacity {
        let idx = i & 3;
        if c.slots[idx].used {
            if c.slots[idx].name[..] == name {
                target = idx;
                break;
            }
            if c.slots[idx].gen < oldest_gen {
                oldest_gen = c.slots[idx].gen;
                oldest_idx = idx;
            }
        } else if target < 0 {
            target = idx;
        }
    }
    if target < 0 {
        target = oldest_idx;
    }
    c.slots[target & 3] = CacheSlot { name: name, digest: dig, compiled: compiled, gen: c.clock, used: true };
    return true;
}

fn lookup_template(c: TemplateCache&, name: const u8[:], src: const u8[:], out_compiled: u8[..63]&) -> i64 {
    out_compiled = "";
    if name.len == 0 {
        return 2;
    }
    let digest = template_cache_core::source_digest(src);
    for i in c.capacity {
        let idx = i & 3;
        if c.slots[idx].used && c.slots[idx].name[..] == name {
            if c.slots[idx].digest == digest {
                c.hits += 1;
                out_compiled = c.slots[idx].compiled[..];
                return 0;
            }
        }
    }
    c.misses += 1;
    return 1;
}

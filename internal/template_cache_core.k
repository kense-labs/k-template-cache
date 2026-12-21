namespace template_cache_core;

import std;

inline fn source_digest(src: const u8[:]) -> u64 {
    var h: u64 = 14695981039346656037;
    for i in src.len {
        h ^= src[i];
        h *= 1099511628211;
    }
    return if h == 0 { 1 } else { h };
}

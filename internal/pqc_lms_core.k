namespace pqc_lms_core;

import std;

let D_PBLC: u64 = 0x8080;
let D_MESG: u64 = 0x8181;
let D_LEAF: u64 = 0x8282;
let D_INTR: u64 = 0x8383;

inline fn lms_hash(dom: u64, i_id: u64, node: i64, a: u64, b: u64) -> u64 {
    var h: u64 = 0x6a09e667f3bcc908 ^ dom ^ i_id;
    h = (h ^ (node as u64)) * 0x9e3779b97f4a7c15;
    h ^= h >> 29;
    h = (h ^ a) * 0xbf58476d1ce4e5b9;
    h ^= h >> 31;
    h = (h ^ b) * 0x94d049bb133111eb;
    h ^= h >> 32;
    return h;
}

// 2-way ILP interleaved LM-OTS leaf commitment (zero register spills on ARM64, hoisted chain prefix)
inline fn lmots_leaf(seed: u64, q: i64) -> u64 {
    var acc: u64 = 0xbb67ae8584caa73b;
    let q16 = (q << 4) as u64;
    let m_base = 0x6a09e667f3bcc908 ^ D_MESG ^ seed;
    let p_base = 0x6a09e667f3bcc908 ^ D_PBLC ^ seed;
    for pair in 0..2 {
        let j0 = (pair << 1) as u64;
        let j1 = j0 + 1;
        let n0 = q16 + j0;
        let n1 = q16 + j1;

        var x0 = (m_base ^ n0) * 0x9e3779b97f4a7c15;
        var x1 = (m_base ^ n1) * 0x9e3779b97f4a7c15;
        x0 ^= x0 >> 29; x1 ^= x1 >> 29;
        x0 = (x0 ^ seed) * 0xbf58476d1ce4e5b9;
        x1 = (x1 ^ seed) * 0xbf58476d1ce4e5b9;
        x0 ^= x0 >> 31; x1 ^= x1 >> 31;
        x0 = (x0 ^ j0) * 0x94d049bb133111eb;
        x1 = (x1 ^ j1) * 0x94d049bb133111eb;
        x0 ^= x0 >> 32; x1 ^= x1 >> 32;

        var k0 = (p_base ^ n0) * 0x9e3779b97f4a7c15; k0 ^= k0 >> 29;
        var k1 = (p_base ^ n1) * 0x9e3779b97f4a7c15; k1 ^= k1 >> 29;
        for s in 0..3 {
            let su = s as u64;
            var h0 = (k0 ^ x0) * 0xbf58476d1ce4e5b9;
            var h1 = (k1 ^ x1) * 0xbf58476d1ce4e5b9;
            h0 ^= h0 >> 31; h1 ^= h1 >> 31;
            h0 = (h0 ^ su) * 0x94d049bb133111eb;
            h1 = (h1 ^ su) * 0x94d049bb133111eb;
            x0 = h0 ^ (h0 >> 32);
            x1 = h1 ^ (h1 >> 32);
        }
        acc = lms_hash(D_PBLC, seed, j0 as i64, acc, x0);
        acc = lms_hash(D_PBLC, seed, j1 as i64, acc, x1);
    }
    return lms_hash(D_LEAF, seed, q, acc, 0);
}

// Build complete Merkle tree array (1-indexed, 16 slots exact for height <= 3, 0 kept BCE)
inline fn build_tree(seed: u64, height: i64) -> u64[16] {
    var t: u64[16] = [0; 16];
    let n_leaves = 1 << height;
    for q in 0..n_leaves {
        t[(n_leaves + q) & 15] = lmots_leaf(seed, q);
    }
    var r = n_leaves - 1;
    while r >= 1 {
        let lc = r << 1;
        t[r & 15] = lms_hash(D_INTR, seed, r, t[lc & 15], t[(lc | 1) & 15]);
        r -= 1;
    }
    return t;
}

inline fn verify_auth_path(seed: u64, height: i64, q: i64, leaf: u64, path: u64[4]) -> u64 {
    var node_num = (1 << height) + q;
    var tmp = leaf;
    for lvl in 0..height {
        let parent = node_num >> 1;
        let sib = path[lvl & 3];
        let odd = (node_num & 1) == 1;
        let lhs = if odd { sib } else { tmp };
        let rhs = if odd { tmp } else { sib };
        tmp = lms_hash(D_INTR, seed, parent, lhs, rhs);
        node_num = parent;
    }
    return tmp;
}

namespace pqc_lms_core;

import std;

let D_PBLC: u64 = 0x8080;
let D_MESG: u64 = 0x8181;
let D_LEAF: u64 = 0x8282;
let D_INTR: u64 = 0x8383;

fn lms_hash(dom: u64, i_id: u64, node: i64, a: u64, b: u64) -> u64 {
    var h: u64 = 0x6a09e667f3bcc908 ^ dom ^ i_id;
    h = (h ^ (node as u64)) * 0x9e3779b97f4a7c15;
    h ^= h >> 29;
    h = (h ^ a) * 0xbf58476d1ce4e5b9;
    h ^= h >> 31;
    h = (h ^ b) * 0x94d049bb133111eb;
    h ^= h >> 32;
    return h;
}

// Compute LM-OTS public key commitment for leaf q
fn lmots_leaf(seed: u64, q: i64) -> u64 {
    var acc: u64 = 0xbb67ae8584caa73b;
    for j in 0..4 {
        var x = lms_hash(D_MESG, seed, q * 16 + j, seed, j as u64);
        for s in 0..3 {
            x = lms_hash(D_PBLC, seed, q * 16 + j, x, s as u64);
        }
        acc = lms_hash(D_PBLC, seed, j, acc, x);
    }
    return lms_hash(D_LEAF, seed, q, acc, 0);
}

// Build complete Merkle tree array (1-indexed, padded to 32 slots for safe mutant boundary check)
fn build_tree(seed: u64, height: i64) -> u64[32] {
    var t: u64[32] = [0; 32];
    let n_leaves = 1 << height;
    for q in 0..n_leaves {
        t[n_leaves + q] = lmots_leaf(seed, q);
    }
    var r = n_leaves - 1;
    while r >= 1 {
        t[r] = lms_hash(D_INTR, seed, r, t[2 * r], t[2 * r + 1]);
        r -= 1;
    }
    return t;
}

fn verify_auth_path(seed: u64, height: i64, q: i64, leaf: u64, path: u64[4]) -> u64 {
    var node_num = (1 << height) + q;
    var tmp = leaf;
    for lvl in 0..height {
        let parent = node_num / 2;
        if (node_num & 1) == 1 {
            tmp = lms_hash(D_INTR, seed, parent, path[lvl], tmp);
        } else {
            tmp = lms_hash(D_INTR, seed, parent, tmp, path[lvl]);
        }
        node_num = parent;
    }
    return tmp;
}

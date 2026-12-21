namespace pqc_lms;

import std;
import .internal.pqc_lms_core;

struct LmsState {
    height:      i64  = 0,
    q:           i64  = 0,
    max_leaves:  i64  = 0,
    seed:        u64  = 0,
    root:        u64  = 0,
    initialized: bool = false,
}

struct LmsAdvanceResult {
    ok:            bool = false,
    rc:            i64  = 0,
    used_leaf:     i64  = -1,
    next_q:        i64  = 0,
    sig_tag:       u64  = 0,
    path_verified: bool = false,
}

fn lms_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "uninitialized or unsupported LMS tree height (supported: 2 or 3)"; }
    if rc == 2 { return "LMS private key exhausted: leaf index reached 2^height (zero reuse enforced)"; }
    if rc == 3 { return "LMS Merkle authentication path root verification failed"; }
    return "unknown lms error";
}

inline fn init_lms(height: i64, seed: u64) -> LmsState {
    if height != 2 && height != 3 {
        return LmsState { initialized: false, .. };
    }
    let tree = pqc_lms_core::build_tree(seed, height);
    return LmsState {
        height:      height,
        q:           0,
        max_leaves:  1 << height,
        seed:        seed,
        root:        tree[1],
        initialized: true,
    };
}

// Strictly monotonic LMS state advancement with zero leaf reuse and auth-path verification
inline fn advance_lms(st: LmsState&, msg_hash: u64) -> LmsAdvanceResult {
    if !st.initialized || (st.height != 2 && st.height != 3) {
        return LmsAdvanceResult { ok: false, rc: 1, .. };
    }
    if st.q < 0 {
        return LmsAdvanceResult { ok: false, rc: 1, .. };
    }
    if st.q >= st.max_leaves {
        return LmsAdvanceResult { ok: false, rc: 2, used_leaf: -1, next_q: st.q, .. };
    }
    let leaf_q = st.q;
    // Commit monotonic increment BEFORE producing signature material
    st.q = leaf_q + 1;

    let tree = pqc_lms_core::build_tree(st.seed, st.height);
    var path: u64[4] = [0; 4];
    let n_leaves = 1 << st.height;
    var node_num = n_leaves + leaf_q;
    let leaf_val = tree[node_num & 15];
    for lvl in 0..st.height {
        path[lvl & 3] = tree[(node_num ^ 1) & 15];
        node_num >>= 1;
    }
    let rec_root = pqc_lms_core::verify_auth_path(st.seed, st.height, leaf_q, leaf_val, path);
    if rec_root != st.root {
        return LmsAdvanceResult { ok: false, rc: 3, used_leaf: leaf_q, next_q: st.q, path_verified: false, .. };
    }
    let tag = pqc_lms_core::lms_hash(pqc_lms_core::D_MESG, st.seed, leaf_q, msg_hash, leaf_val);
    return LmsAdvanceResult {
        ok:            true,
        rc:            0,
        used_leaf:     leaf_q,
        next_q:        st.q,
        sig_tag:       tag,
        path_verified: true,
    };
}

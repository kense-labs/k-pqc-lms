import std;
import pqc_lms from "..";

fn main() {
    // 01. Height-2 LMS key (4 one-time leaves) advances strictly 0,1,2,3 with verified Merkle paths
    var st = pqc_lms::init_lms(2, 0xCAFEBABE);
    assert(st.initialized && st.max_leaves == 4 && st.root != 0);
    for i in 0..4 {
        let r = pqc_lms::advance_lms(st, 0x1000 + (i as u64));
        assert(r.ok && r.rc == 0 && r.used_leaf == i && r.next_q == i + 1 && r.path_verified);
    }

    // 02. 5th signature MUST fail due to leaf exhaustion (zero reuse!)
    let exh = pqc_lms::advance_lms(st, 0x9999);
    assert(!exh.ok && exh.rc == 2 && st.q == 4);
    assert(pqc_lms::lms_diagnostic(exh.rc) == "LMS private key exhausted: leaf index reached 2^height (zero reuse enforced)");

    // 03. Invalid height rejected; independent state instance isolated
    var bad = pqc_lms::init_lms(5, 1);
    let rb = pqc_lms::advance_lms(bad, 1);
    assert(!rb.ok && rb.rc == 1);
    var st2 = pqc_lms::init_lms(2, 0xCAFEBABE);
    let r0 = pqc_lms::advance_lms(st2, 0x1000);
    assert(r0.ok && r0.used_leaf == 0 && st.q == 4);

    st2.q = -1;
    let rneg = pqc_lms::advance_lms(st2, 0x1001);
    assert(!rneg.ok && rneg.rc == 1);
    st2.q = 1;
    st2.root ^= 1;
    let rbadroot = pqc_lms::advance_lms(st2, 0x1002);
    assert(!rbadroot.ok && rbadroot.rc == 3 && !rbadroot.path_verified);
    assert(pqc_lms::lms_diagnostic(3) == "LMS Merkle authentication path root verification failed");
    assert(pqc_lms::lms_diagnostic(99) == "unknown lms error");
    print("E2E OK");
}

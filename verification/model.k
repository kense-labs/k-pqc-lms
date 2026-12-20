import std;
import pqc_lms from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for h in 1..5 {
        let valid_h = h == 2 || h == 3;
        let cap = if h == 2 { 4 } else if h == 3 { 8 } else { 0 };
        for start_q in 0..10 {
            var st = pqc_lms::init_lms(h, 0x7700 + (idx as u64));
            if valid_h { st.q = start_q; }
            let res = pqc_lms::advance_lms(st, 0x5500 + (idx as u64));
            let exp = valid_h && start_q < cap;
            let post = if exp {
                res.rc == 0 && res.used_leaf == start_q && res.next_q == start_q + 1 && st.q == start_q + 1 && res.path_verified
            } else if !valid_h {
                res.rc == 1
            } else {
                res.rc == 2 && st.q == start_q && res.used_leaf == -1
            };
            law(idx, exp, res.ok, post);
            idx += 1;
        }
    }
}

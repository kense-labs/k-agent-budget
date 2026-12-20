import std;
import agent_budget from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for used_t in 0..4 {
        for used_c in 0..3 {
            for req in 1..4 {
                var b = agent_budget::TokenBudget { max_tokens: 4, used_tokens: used_t, max_calls: 2, used_calls: used_c };
                let res = agent_budget::reserve_tokens(b, req);
                let expected = (used_t + req) <= 4 && used_c < 2;
                let post = if expected {
                    res.rc == 0 && b.used_tokens == used_t + req && b.used_calls == used_c + 1 && res.remaining_tokens >= 0
                } else {
                    res.rc == 2 && b.used_tokens == used_t && b.used_calls == used_c
                };
                law(idx, expected, res.ok, post);
                idx += 1;
            }
        }
    }
}

import std;
import agent_budget from "..";

fn main() {
    var b = agent_budget::TokenBudget { max_tokens: 100, used_tokens: 0, max_calls: 2, used_calls: 0 };
    let r1 = agent_budget::reserve_tokens(b, 60);
    let r2 = agent_budget::reserve_tokens(b, 40);
    let r3 = agent_budget::reserve_tokens(b, 1);
    assert(r1.ok && r2.ok && r2.remaining_tokens == 0 && r2.remaining_calls == 0 && !r3.ok && r3.rc == 2);
    assert(agent_budget::budget_diagnostic(r3.rc) == "budget exhausted: subsequent request stopped");

    let b1 = agent_budget::reserve_tokens(b, 0);
    assert(!b1.ok && b1.rc == 1);
    assert(agent_budget::budget_diagnostic(0) == "ok");
    assert(agent_budget::budget_diagnostic(1) == "invalid request token amount or budget config");
    print("E2E OK");
}

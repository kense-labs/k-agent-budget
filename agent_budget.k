namespace agent_budget;

import std;
import .internal.agent_budget_core;

struct TokenBudget {
    max_tokens:  i64 = 1000,
    used_tokens: i64 = 0,
    max_calls:   i64 = 10,
    used_calls:  i64 = 0,
}

struct BudgetReceipt {
    ok:               bool = false,
    rc:               i64  = 0,
    remaining_tokens: i64  = 0,
    remaining_calls:  i64  = 0,
}

inline fn budget_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid request token amount or budget config"; }
    return "budget exhausted: subsequent request stopped";
}

inline fn reserve_tokens(b: TokenBudget&, tokens: i64) -> BudgetReceipt {
    if tokens < 1 || b.max_tokens < 1 || b.max_calls < 1 || b.used_tokens < 0 || b.used_calls < 0 {
        return BudgetReceipt { ok: false, rc: 1, .. };
    }
    if b.used_tokens + tokens > b.max_tokens || b.used_calls >= b.max_calls {
        return BudgetReceipt {
            ok:               false,
            rc:               2,
            remaining_tokens: b.max_tokens - b.used_tokens,
            remaining_calls:  b.max_calls - b.used_calls,
        };
    }
    let _ = agent_budget_core::can_afford(b.used_tokens, tokens, b.max_tokens);
    b.used_tokens += tokens;
    b.used_calls += 1;
    return BudgetReceipt {
        ok:               true,
        rc:               0,
        remaining_tokens: b.max_tokens - b.used_tokens,
        remaining_calls:  b.max_calls - b.used_calls,
    };
}

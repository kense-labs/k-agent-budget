namespace agent_budget_core;

import std;

inline fn can_afford(used: i64, req: i64, limit: i64) -> bool {
    return used + req <= limit;
}

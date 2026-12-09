"""A finite-state counterpart to Depot.tla, with an independent rank check."""
from collections import deque
from typing import NamedTuple

LIMIT, CAP = 3, 2

class State(NamedTuple):
    issued: int
    waiting: int
    packed: int
    delivered: int

def next_states(s, bad=False):
    i, w, p, d = s
    if i < LIMIT and w+p < CAP + int(bad):
        yield "issue", State(i+1, w+1, p, d)
    if w:
        yield "pack", State(i, w-1, p+1, d)
    if p:
        yield "deliver", State(i, w, p-1, d+1)

def valid(s):
    i, w, p, d = s
    return 0 <= i <= LIMIT and min(w, p, d) >= 0 and w+p <= CAP and i == w+p+d

def rank(s):
    return s.issued + s.packed + 2*s.delivered

def explore(bad=False):
    start = State(0, 0, 0, 0)
    frontier = deque([(start, ())])
    seen = {start}
    while frontier:
        state, trace = frontier.popleft()
        if not valid(state):
            return seen, trace
        forks = list(next_states(state, bad))
        assert bool(forks) == (state.delivered != LIMIT)
        for action, nxt in forks:
            assert rank(nxt) == rank(state) + 1
            if nxt not in seen:
                seen.add(nxt)
                frontier.append((nxt, (*trace, action)))
    return seen, None

if __name__ == "__main__":
    seen, trace = explore()
    assert trace is None and len(seen) == 16 and State(3, 0, 0, 3) in seen
    _, bad = explore(bad=True)
    assert bad == ("issue",)*3
    print("16 safe states; rank increases on each real step; bad guard fails after three issues")

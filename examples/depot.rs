//! Small-state BFS plus a rank check; TLC separately checks temporal properties.
use std::collections::{HashSet, VecDeque};

const LIMIT: u8 = 3;
const CAP: u8 = 2;

#[derive(Clone, Copy, Debug, Eq, Hash, PartialEq)]
struct State { issued: u8, waiting: u8, packed: u8, delivered: u8 }

impl State {
    fn valid(self) -> bool {
        self.issued <= LIMIT && self.waiting + self.packed <= CAP
            && self.issued == self.waiting + self.packed + self.delivered
    }

    fn rank(self) -> u8 { self.issued + self.packed + 2*self.delivered }

    fn next(self, bad: bool) -> Vec<(&'static str, Self)> {
        let mut result = Vec::new();
        if self.issued < LIMIT && self.waiting + self.packed < CAP + u8::from(bad) {
            result.push(("issue", Self { issued:self.issued+1, waiting:self.waiting+1, ..self }));
        }
        if self.waiting > 0 {
            result.push(("pack", Self { waiting:self.waiting-1, packed:self.packed+1, ..self }));
        }
        if self.packed > 0 {
            result.push(("deliver", Self { packed:self.packed-1, delivered:self.delivered+1, ..self }));
        }
        result
    }
}

fn explore(bad: bool) -> (HashSet<State>, Option<Vec<&'static str>>) {
    let start = State { issued:0, waiting:0, packed:0, delivered:0 };
    let mut seen = HashSet::from([start]);
    let mut todo = VecDeque::from([(start, Vec::new())]);
    while let Some((state, trace)) = todo.pop_front() {
        if !state.valid() { return (seen, Some(trace)); }
        let successors = state.next(bad);
        assert_eq!(successors.is_empty(), state.delivered == LIMIT);
        for (action, nxt) in successors {
            assert_eq!(nxt.rank(), state.rank()+1);
            if seen.insert(nxt) {
                let mut path = trace.clone();
                path.push(action);
                todo.push_back((nxt, path));
            }
        }
    }
    (seen, None)
}

fn main() {
    let (seen, trace) = explore(false);
    assert_eq!(trace, None);
    assert_eq!(seen.len(), 16);
    assert!(seen.contains(&State { issued:3, waiting:0, packed:0, delivered:3 }));
    assert_eq!(explore(true).1, Some(vec!["issue"; 3]));
    println!("16 safe states; rank increases on each real step; bad guard fails after three issues");
}

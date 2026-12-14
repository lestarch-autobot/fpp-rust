//! The syntax events of a parse, which goes back and parses again.
//!
//! A parser that goes back forgets the events after a mark, and often
//! records the same ones again: the element of a sequence is parsed once
//! and replayed in the next alternative. Copying the events of an element
//! at every replay, or to keep them for one, is quadratic in the nesting of
//! elements. So going back moves the end only; the events after it stay
//! until one that differs is recorded there, and those that are then
//! dropped are kept aside for the replays that still name them.

use super::SyntaxEvent;
use std::ops::Range;

#[derive(Default)]
pub(super) struct SyntaxLog {
    /// The events; those from `len` on were forgotten
    events: Vec<SyntaxEvent>,
    len: usize,
    /// The forgotten events that were dropped, in the order they were:
    /// the index of the first and the events from there on
    dropped: Vec<(usize, Vec<SyntaxEvent>)>,
}

/// Events of a log as they were at one time
#[derive(Clone)]
pub(super) struct Recorded {
    range: Range<usize>,
    /// How many times events had been dropped
    drops: usize,
}

impl SyntaxLog {
    pub(super) fn len(&self) -> usize {
        self.len
    }

    pub(super) fn push(&mut self, event: SyntaxEvent) {
        if self.events.get(self.len) != Some(&event) {
            self.drop_forgotten();
            self.events.push(event);
        }
        self.len += 1;
    }

    fn drop_forgotten(&mut self) {
        if self.len < self.events.len() {
            let tail = self.events.split_off(self.len);
            self.dropped.push((self.len, tail));
        }
    }

    /// Forget the events from `mark` on
    pub(super) fn reset(&mut self, mark: usize) {
        self.len = self.len.min(mark);
    }

    /// The events from `mark` on, to record them again later
    pub(super) fn recorded(&self, mark: usize) -> Recorded {
        Recorded {
            range: mark..self.len,
            drops: self.dropped.len(),
        }
    }

    /// Record `recorded` again at the end
    pub(super) fn replay(&mut self, recorded: &Recorded) {
        let Range { start, end } = recorded.range.clone();
        let kept = self.dropped.len() == recorded.drops
            || self.dropped[recorded.drops..]
                .iter()
                .all(|(first, _)| *first >= end);
        if kept && start == self.len && end <= self.events.len() {
            // They are where they were
            self.len = end;
            return;
        }
        for event in self.events_of(recorded) {
            self.push(event);
        }
    }

    /// The events of `recorded`, wherever they are now
    fn events_of(&self, recorded: &Recorded) -> Vec<SyntaxEvent> {
        // From the last part to the first: what a drop took is in it, and
        // what it left may have been taken by a later one
        let Range { start, mut end } = recorded.range.clone();
        let mut parts = Vec::new();
        for (first, tail) in &self.dropped[recorded.drops..] {
            if *first < end && start < end {
                let from = start.max(*first);
                parts.push(&tail[from - first..end - first]);
                end = from;
            }
        }
        parts.push(&self.events[start..end]);
        parts.reverse();
        parts.concat()
    }

    pub(super) fn into_events(mut self) -> Vec<SyntaxEvent> {
        self.events.truncate(self.len);
        self.events
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn event(n: u32) -> SyntaxEvent {
        SyntaxEvent::Close(n)
    }

    fn log_of(events: &[u32]) -> SyntaxLog {
        let mut log = SyntaxLog::default();
        events.iter().for_each(|n| log.push(event(*n)));
        log
    }

    fn events(log: SyntaxLog) -> Vec<SyntaxEvent> {
        log.into_events()
    }

    #[test]
    fn a_replay_in_place_copies_nothing() {
        let mut log = log_of(&[1, 2, 3, 4]);
        let recorded = log.recorded(1);
        log.reset(0);
        log.push(event(1));
        log.replay(&recorded);
        assert!(log.dropped.is_empty());
        assert_eq!(events(log), [1, 2, 3, 4].map(event));
    }

    #[test]
    fn a_replay_after_other_events() {
        let mut log = log_of(&[1, 2, 3, 4]);
        let recorded = log.recorded(2);
        log.reset(1);
        log.push(event(9));
        log.push(event(8));
        log.push(event(7));
        log.replay(&recorded);
        assert_eq!(events(log), [1, 9, 8, 7, 3, 4].map(event));
    }

    #[test]
    fn a_replay_of_events_dropped_in_parts() {
        let mut log = log_of(&[0, 1, 2, 3, 4, 5]);
        let recorded = log.recorded(1);
        // Drops 4 and 5, then 2 and what replaced them, then 1
        log.reset(4);
        log.push(event(40));
        log.reset(2);
        log.push(event(20));
        log.push(event(21));
        log.push(event(22));
        log.push(event(23));
        log.reset(1);
        log.push(event(10));
        log.replay(&recorded);
        log.reset(1);
        log.replay(&recorded);
        log.replay(&recorded);
        let twice = [0, 1, 2, 3, 4, 5, 1, 2, 3, 4, 5].map(event);
        assert_eq!(events(log), twice);
    }

    #[test]
    fn forgotten_events_are_not_in_the_result() {
        let mut log = log_of(&[1, 2, 3]);
        log.reset(1);
        assert_eq!(log.len(), 1);
        assert_eq!(events(log), [event(1)]);
    }
}

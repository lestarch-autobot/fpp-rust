//! Differential test of [`fpp_scala::collections`] against the Scala
//! runtime. The cases come from `scripts/scala-oracle/collection-cases.py`
//! and the expected orders from `scripts/scala-oracle/CollectionOrder.java`,
//! run on the Scala library of the reference tools.

use fpp_scala::collections::{Collection, collection_order, hash_set_order};

/// The identifier and the hash code of the element of an operation
fn key(operand: &str) -> (u32, i32) {
    let (id, hash) = operand.split_once(':').expect("an element is id:hash");
    (id.parse().unwrap(), hash.parse().unwrap())
}

/// The elements of the second collection of `++` or `--`
fn keys(operand: &str) -> impl Iterator<Item = (u32, i32)> {
    operand.split(',').filter(|e| !e.is_empty()).map(key)
}

/// The order of a set built by adding elements and sets: [`Collection`]
fn union_order(ops: &[&str]) -> Vec<u32> {
    let mut set = Collection::new();
    for op in ops {
        if let Some(operand) = op.strip_prefix("++") {
            let mut other = Collection::new();
            for (id, hash) in keys(operand) {
                other.insert(id, hash);
            }
            set.concat_set(other);
        } else {
            let (id, hash) = key(&op[1..]);
            set.insert(id, hash);
        }
    }
    set.into_ordered()
}

/// The order of the concatenation of maps with disjoint keys, each grown
/// and filtered: [`Collection`]
fn concat_order(ops: &[&str]) -> Vec<u32> {
    let side = |ops: &[&str]| {
        let mut map = Collection::new();
        for op in ops {
            match op.strip_prefix("filter") {
                Some(divisor) => {
                    let divisor: u32 = divisor.parse().unwrap();
                    map.filter(|id| id % divisor != 0);
                }
                None => {
                    let (id, hash) = key(&op[1..]);
                    map.insert(id, hash);
                }
            }
        }
        map
    };
    let mut sides = ops.split(|op| *op == "|");
    let mut map = side(sides.next().unwrap());
    for right in sides {
        map.concat_map(side(right));
    }
    map.into_ordered()
}

/// The order of a set or map that grows and shrinks: the elements that
/// remain, in insertion order, ordered by [`collection_order`] if the
/// collection never had more than four elements and by [`hash_set_order`]
/// if it had
fn history_order(ops: &[&str]) -> Vec<u32> {
    let mut live: Vec<(u32, i32)> = Vec::new();
    let mut hashed = false;
    for op in ops {
        if *op == "hashed" {
            hashed = true;
        } else if let Some(operand) = op.strip_prefix("--") {
            let gone: Vec<u32> = keys(operand).map(|(id, _)| id).collect();
            live.retain(|(id, _)| !gone.contains(id));
        } else if let Some(divisor) = op
            .strip_prefix("filter")
            .or_else(|| op.strip_prefix("collect"))
        {
            let divisor: u32 = divisor.parse().unwrap();
            live.retain(|(id, _)| id % divisor != 0);
        } else if let Some(operand) = op.strip_prefix('+') {
            let element = key(operand);
            if !live.iter().any(|(id, _)| *id == element.0) {
                live.push(element);
            }
            hashed |= live.len() > 4;
        } else if let Some(operand) = op.strip_prefix('-') {
            live.retain(|(id, _)| *id != key(operand).0);
        } else {
            assert_eq!(*op, "map");
        }
    }
    let order = if hashed {
        hash_set_order(live, |(_, hash)| *hash)
    } else {
        collection_order(live, |(_, hash)| *hash)
    };
    order.into_iter().map(|(id, _)| id).collect()
}

#[test]
fn collections_iterate_like_the_scala_runtime() {
    let cases = include_str!("collection_order.cases");
    let expected = include_str!("collection_order.expected");
    assert_eq!(cases.lines().count(), expected.lines().count());
    for (case, expected) in cases.lines().zip(expected.lines()) {
        let ops: Vec<&str> = case.split(' ').collect();
        let order = match ops[0] {
            "union" => union_order(&ops[1..]),
            "concat" => concat_order(&ops[1..]),
            _ => history_order(&ops[1..]),
        };
        let order: Vec<String> = order.iter().map(u32::to_string).collect();
        assert_eq!(order.join(" "), expected, "{case}");
    }
}

//! Differential test of [`fpp_scala::collections`] against the Scala
//! runtime. The cases come from `scripts/scala-oracle/collection-cases.py`
//! and the expected orders from `scripts/scala-oracle/CollectionOrder.java`,
//! run on the Scala library of the reference tools.

use fpp_scala::collections::Collection;

/// The identifier and the hash code of the element of an operation
fn key(operand: &str) -> (u32, i32) {
    let (id, hash) = operand.split_once(':').expect("an element is id:hash");
    (id.parse().unwrap(), hash.parse().unwrap())
}

/// The second collection of `++` or `--`: its elements, and `!` first if
/// it is a hashed one
fn other(operand: &str) -> Collection<u32> {
    let (hashed, elements) = match operand.strip_prefix('!') {
        Some(elements) => (true, elements),
        None => (false, operand),
    };
    let mut collection = Collection::new();
    for (id, hash) in elements.split(',').filter(|e| !e.is_empty()).map(key) {
        collection.insert(id, hash);
    }
    if hashed {
        collection.into_hashed()
    } else {
        collection
    }
}

#[test]
fn collections_iterate_like_the_scala_runtime() {
    let cases = include_str!("collection_order.cases");
    let expected = include_str!("collection_order.expected");
    assert_eq!(cases.lines().count(), expected.lines().count());
    for (case, expected) in cases.lines().zip(expected.lines()) {
        let mut collection = Collection::new();
        let map = case.starts_with("map");
        for op in case.split(' ').skip(1) {
            if op == "hashed" {
                collection = collection.into_hashed();
            } else if let Some(operand) = op.strip_prefix("++") {
                if map {
                    collection.concat_map(other(operand));
                } else {
                    collection.concat_set(other(operand));
                }
            } else if let Some(operand) = op.strip_prefix("--") {
                collection.remove_all(other(operand));
            } else if let Some(divisor) = op.strip_prefix("filter") {
                let divisor: u32 = divisor.parse().unwrap();
                collection.retain(|id| id % divisor != 0);
            } else if op == "map" {
                collection = collection.rebuilt();
            } else if let Some(operand) = op.strip_prefix('+') {
                let (id, hash) = key(operand);
                collection.insert(id, hash);
            } else {
                collection.remove(&key(&op[1..]).0);
            }
        }
        let order: Vec<String> = collection
            .into_ordered()
            .iter()
            .map(u32::to_string)
            .collect();
        assert_eq!(order.join(" "), expected, "{case}");
    }
}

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

#[test]
fn collections_iterate_like_the_scala_runtime() {
    let cases = include_str!("collection_order.cases");
    let expected = include_str!("collection_order.expected");
    assert_eq!(cases.lines().count(), expected.lines().count());
    for (case, expected) in cases.lines().zip(expected.lines()) {
        let mut collection = Collection::new();
        // The kind, `set` or `map`, makes no difference to the order
        for op in case.split(' ').skip(1) {
            if op == "hashed" {
                collection = collection.into_hashed();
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

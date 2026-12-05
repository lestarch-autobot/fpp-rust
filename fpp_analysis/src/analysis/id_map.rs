//! Maps from identifiers to dictionary elements.

use num_bigint::BigInt;
use rustc_hash::{FxBuildHasher, FxHashMap as HashMap};

/// An ID-keyed dictionary map that [`crate::Analysis::add_element_to_id_map`] can fill
pub trait IdMap<T> {
    fn get(&self, id: &BigInt) -> Option<&T>;
    fn insert(&mut self, id: BigInt, element: T);
    /// The values of the map in the order [`crate::Analysis::check_dictionary_names`]
    /// visits them: the order of the Scala map of the reference for an
    /// insertion-ordered map, id order otherwise
    fn values_in_order(&self) -> Vec<&T>;
}

impl<T> IdMap<T> for HashMap<BigInt, T> {
    fn get(&self, id: &BigInt) -> Option<&T> {
        HashMap::get(self, id)
    }

    fn insert(&mut self, id: BigInt, element: T) {
        HashMap::insert(self, id, element);
    }

    fn values_in_order(&self) -> Vec<&T> {
        let mut ids: Vec<&BigInt> = self.keys().collect();
        ids.sort();
        ids.into_iter().map(|id| &self[id]).collect()
    }
}

impl<T> IdMap<T> for indexmap::IndexMap<BigInt, T, FxBuildHasher> {
    fn get(&self, id: &BigInt) -> Option<&T> {
        indexmap::IndexMap::get(self, id)
    }

    fn insert(&mut self, id: BigInt, element: T) {
        indexmap::IndexMap::insert(self, id, element);
    }

    fn values_in_order(&self) -> Vec<&T> {
        // The reference iterates over a `Map[BigInt, T]`
        // (Analysis.scala, checkDictionaryNames)
        crate::semantics::scala_hash::big_int_map_values(self)
    }
}

impl<T> IdMap<T> for std::collections::BTreeMap<BigInt, T> {
    fn get(&self, id: &BigInt) -> Option<&T> {
        std::collections::BTreeMap::get(self, id)
    }

    fn insert(&mut self, id: BigInt, element: T) {
        std::collections::BTreeMap::insert(self, id, element);
    }

    fn values_in_order(&self) -> Vec<&T> {
        self.values().collect()
    }
}

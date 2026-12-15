/// A special map that will manage unique keys for you
/// This will keep key IDs packed and reuse old IDs when items are removed
///
/// The keys are dense, so the items are stored by index: a hash table of
/// them took over half of the memory of a large model and twice that while
/// it grew.
pub(crate) struct IdMap<V> {
    /// The items by key; `None` where the key was dropped
    store: Vec<Option<V>>,
    /// If an item has been invalidated, this keeps track of IDs that can be used
    dropped: Vec<usize>,
}

impl<V> IdMap<V> {
    fn insert(&mut self, key: usize, v: V) {
        if key == self.store.len() {
            self.store.push(Some(v));
        } else {
            match self.store[key].replace(v) {
                None => {}
                Some(_) => panic!("unexpected overlapping map key {key}"),
            }
        }
    }

    fn new_key(&mut self) -> usize {
        self.dropped.pop().unwrap_or(self.store.len())
    }

    /// Add an item to the map
    ///
    /// # Arguments
    ///
    /// * `v`: Value to add to the map
    ///
    /// returns: usize Unique ID assigned to this item
    pub fn push(&mut self, v: V) -> usize {
        let key = self.new_key();
        self.insert(key, v);
        key
    }

    pub fn iter(&self) -> impl Iterator<Item = &V> {
        self.store.iter().flatten()
    }

    /// Insert an item into the map given a predicate.
    /// The predicate will be given the new items key.
    /// This is to be used when they key is needed to construct the item
    ///
    /// # Arguments
    ///
    /// * `f`: Function to construct the item given it's key
    ///
    /// returns: usize
    pub fn push_with<F: FnOnce(usize) -> V>(&mut self, f: F) -> usize {
        let key = self.new_key();
        let v = f(key);
        self.insert(key, v);
        key
    }

    pub fn get(&self, key: usize) -> &V {
        self.try_get(key).expect("the key was issued by this map")
    }

    /// Fallible variant of [`IdMap::get`] that returns `None` when the key is
    /// absent instead of panicking. Used by callers that may hold a stale key
    /// (e.g. the LSP querying an analysis snapshot whose backing nodes have
    /// since been garbage collected).
    pub fn try_get(&self, key: usize) -> Option<&V> {
        self.store.get(key)?.as_ref()
    }

    /// Fallible variant of [`IdMap::get_mut`]
    pub fn try_get_mut(&mut self, key: usize) -> Option<&mut V> {
        self.store.get_mut(key)?.as_mut()
    }

    pub fn get_mut(&mut self, key: usize) -> &mut V {
        self.try_get_mut(key)
            .expect("the key was issued by this map")
    }

    /// Removes the items for which `f` answers true, in the order of their
    /// keys, and returns the keys, which are then free to be issued again.
    pub fn extract_if<F>(&mut self, mut f: F) -> Vec<usize>
    where
        F: FnMut(&usize, &mut V) -> bool,
    {
        let mut dropped_keys = Vec::new();
        for (key, slot) in self.store.iter_mut().enumerate() {
            if slot.as_mut().is_some_and(|v| f(&key, v)) {
                *slot = None;
                dropped_keys.push(key);
            }
        }
        self.dropped.extend(&dropped_keys);
        dropped_keys
    }
}

impl<V> Default for IdMap<V> {
    fn default() -> Self {
        IdMap {
            store: Vec::new(),
            dropped: Vec::new(),
        }
    }
}

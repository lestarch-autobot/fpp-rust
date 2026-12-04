// Prints the iteration order of Scala immutable sets and maps, to check
// fpp_scala::collections against the Scala runtime.
//
// Reads one case per line from standard input: `set` or `map`, then the
// operations `+<id>:<hash>` (add the element `id` whose hash code is `hash`),
// `-<id>:<hash>` (remove it), `hashed` (rebuild the collection as a `HashSet`
// or `HashMap`), `++<id>:<hash>,...` and `--<id>:<hash>,...` (add or remove
// all the elements of a second collection built with `+`, which is hashed
// first if a `!` follows the operator), `filter<n>` (keep the elements whose
// identifier `n` does not divide) and `map` (map each element to itself).
// Prints the identifiers of the elements in iteration order.
//
//   javac -cp target/reference/bin/fpp.jar -d target/oracle scripts/scala-oracle/CollectionOrder.java
//   java -cp target/reference/bin/fpp.jar:target/oracle CollectionOrder < cases.txt

import java.io.BufferedReader;
import java.io.InputStreamReader;
import scala.collection.Iterator;
import scala.collection.immutable.HashMap;
import scala.collection.immutable.HashSet;
import scala.collection.immutable.Map;
import scala.collection.immutable.Map$;
import scala.collection.immutable.Set;
import scala.collection.immutable.Set$;

public class CollectionOrder {
  record Key(int id, int hash) {
    @Override public int hashCode() { return hash; }
    @Override public boolean equals(Object o) { return o instanceof Key k && k.id == id; }
  }

  static Key key(String op) {
    String[] parts = op.substring(1).split(":");
    return new Key(Integer.parseInt(parts[0]), Integer.parseInt(parts[1]));
  }

  /** Whether the operand of `++` or `--` is a hashed collection */
  static boolean hashed(String op) {
    return op.length() > 2 && op.charAt(2) == '!';
  }

  /** The keys of the operand of `++` or `--`, after the optional `!` */
  static Key[] keys(String op) {
    String list = op.substring(hashed(op) ? 3 : 2);
    if (list.isEmpty()) return new Key[0];
    String[] parts = list.split(",");
    Key[] keys = new Key[parts.length];
    for (int i = 0; i < parts.length; i++) keys[i] = key("+" + parts[i]);
    return keys;
  }

  @SuppressWarnings("unchecked")
  static Set<Key> setOf(String op) {
    Set<Key> set = (Set<Key>) (Object) Set$.MODULE$.empty();
    for (Key key : keys(op)) set = (Set<Key>) set.incl(key);
    return hashed(op) ? (Set<Key>) HashSet.from(set) : set;
  }

  @SuppressWarnings("unchecked")
  static Map<Key, Integer> mapOf(String op) {
    Map<Key, Integer> map = (Map<Key, Integer>) (Object) Map$.MODULE$.empty();
    for (Key key : keys(op)) map = (Map<Key, Integer>) map.updated(key, -1);
    return hashed(op) ? (Map<Key, Integer>) HashMap.from(map) : map;
  }

  static boolean kept(String op, Key key) {
    return key.id() % Integer.parseInt(op.substring("filter".length())) != 0;
  }

  @SuppressWarnings("unchecked")
  public static void main(String[] args) throws Exception {
    BufferedReader in = new BufferedReader(new InputStreamReader(System.in));
    StringBuilder out = new StringBuilder();
    for (String line = in.readLine(); line != null; line = in.readLine()) {
      String[] ops = line.trim().split(" ");
      Iterator<Key> it;
      if (ops[0].equals("set")) {
        Set<Key> set = (Set<Key>) (Object) Set$.MODULE$.empty();
        for (int i = 1; i < ops.length; i++) {
          String op = ops[i];
          if (op.equals("hashed")) set = (Set<Key>) HashSet.from(set);
          else if (op.startsWith("++")) set = (Set<Key>) set.concat(setOf(op));
          else if (op.startsWith("--")) set = (Set<Key>) set.removedAll(setOf(op));
          else if (op.startsWith("filter")) set = (Set<Key>) set.filter(key -> kept(op, key));
          else if (op.equals("map")) set = (Set<Key>) set.map(key -> key);
          else if (ops[i].charAt(0) == '+') set = (Set<Key>) set.incl(key(ops[i]));
          else set = (Set<Key>) set.excl(key(ops[i]));
        }
        it = set.iterator();
      } else {
        Map<Key, Integer> map = (Map<Key, Integer>) (Object) Map$.MODULE$.empty();
        for (int i = 1; i < ops.length; i++) {
          String op = ops[i];
          if (op.equals("hashed")) map = (Map<Key, Integer>) HashMap.from(map);
          else if (op.startsWith("++")) map = (Map<Key, Integer>) map.concat(mapOf(op));
          else if (op.startsWith("--")) map = (Map<Key, Integer>) map.removedAll(setOf(op));
          else if (op.startsWith("filter")) map = (Map<Key, Integer>) map.filter(entry -> kept(op, entry._1()));
          else if (op.equals("map")) map = (Map<Key, Integer>) map.map(entry -> entry);
          else if (ops[i].charAt(0) == '+') map = (Map<Key, Integer>) map.updated(key(ops[i]), i);
          else map = (Map<Key, Integer>) map.removed(key(ops[i]));
        }
        it = map.keysIterator();
      }
      while (it.hasNext()) out.append(it.next().id()).append(it.hasNext() ? " " : "");
      out.append('\n');
    }
    System.out.print(out);
  }
}

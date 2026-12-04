// Prints the iteration order of Scala immutable sets and maps, to check
// fpp_scala::collections against the Scala runtime.
//
// Reads one case per line from standard input: `set` or `map`, then the
// operations `+<id>:<hash>` (add the element `id` whose hash code is `hash`),
// `-<id>:<hash>` (remove it) and `hashed` (rebuild the collection as a
// `HashSet` or `HashMap`, as `map` and `filter` on a hashed collection do).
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
          if (ops[i].equals("hashed")) set = (Set<Key>) HashSet.from(set);
          else if (ops[i].charAt(0) == '+') set = (Set<Key>) set.incl(key(ops[i]));
          else set = (Set<Key>) set.excl(key(ops[i]));
        }
        it = set.iterator();
      } else {
        Map<Key, Integer> map = (Map<Key, Integer>) (Object) Map$.MODULE$.empty();
        for (int i = 1; i < ops.length; i++) {
          if (ops[i].equals("hashed")) map = (Map<Key, Integer>) HashMap.from(map);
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

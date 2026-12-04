// Prints hash codes of the Scala runtime, to check fpp_scala::hash against it.
//
// Reads one case per line from standard input: the name of a hash and its
// arguments (see `hash` below; integers stand for values that hash to
// themselves). Prints the hash code of each case.
//
//   javac -cp target/reference/bin/fpp.jar -d target/oracle scripts/scala-oracle/Hashes.java
//   java -cp target/reference/bin/fpp.jar:target/oracle Hashes < cases.txt

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.HexFormat;
import scala.collection.immutable.Map;
import scala.collection.immutable.Map$;
import scala.jdk.javaapi.CollectionConverters;
import scala.runtime.ScalaRunTime;
import scala.runtime.Statics;
import scala.util.hashing.MurmurHash3$;

public class Hashes {
  /** A case class named `prefix` whose fields are `fields` */
  record CaseClass(String prefix, Object[] fields) implements scala.Product {
    @Override public String productPrefix() { return prefix; }
    @Override public int productArity() { return fields.length; }
    @Override public Object productElement(int n) { return fields[n]; }
    @Override public boolean canEqual(Object that) { return that instanceof CaseClass; }
  }

  static String text(String hex) {
    return new String(HexFormat.of().parseHex(hex), StandardCharsets.UTF_8);
  }

  static Object tuple(Object[] e) {
    return switch (e.length) {
      case 1 -> new scala.Tuple1<>(e[0]);
      case 2 -> new scala.Tuple2<>(e[0], e[1]);
      case 3 -> new scala.Tuple3<>(e[0], e[1], e[2]);
      case 4 -> new scala.Tuple4<>(e[0], e[1], e[2], e[3]);
      default -> new scala.Tuple5<>(e[0], e[1], e[2], e[3], e[4]);
    };
  }

  @SuppressWarnings("unchecked")
  static int hash(String name, String[] args) {
    Object[] ints = new Object[args.length];
    if (!name.matches("string|product|map|long|double|boolean|bigint|biginteger"))
      for (int i = 0; i < args.length; i++) ints[i] = Integer.valueOf(args[i]);
    ArrayList<Object> list = new ArrayList<>(java.util.Arrays.asList(ints));
    MurmurHash3$ murmur = MurmurHash3$.MODULE$;
    switch (name) {
      case "mix": return murmur.mix((Integer) ints[0], (Integer) ints[1]);
      case "mixLast": return murmur.mixLast((Integer) ints[0], (Integer) ints[1]);
      case "finalize": return murmur.finalizeHash((Integer) ints[0], (Integer) ints[1]);
      // The text in UTF-8, as hexadecimal digits
      case "string": return text(args.length == 0 ? "" : args[0]).hashCode();
      case "product": {
        Object[] fields = new Object[args.length - 1];
        for (int i = 1; i < args.length; i++) fields[i - 1] = Integer.valueOf(args[i]);
        return ScalaRunTime._hashCode(new CaseClass(args[0], fields));
      }
      case "tuple": return tuple(ints).hashCode();
      case "some": return new scala.Some<>(ints[0]).hashCode();
      case "none": return scala.None$.MODULE$.hashCode();
      case "list": return CollectionConverters.asScala(list).toList().hashCode();
      case "vector": return CollectionConverters.asScala(list).toVector().hashCode();
      case "map": {
        Map<Integer, Integer> map = (Map<Integer, Integer>) (Object) Map$.MODULE$.empty();
        for (String entry : args) {
          String[] kv = entry.split(":");
          map = (Map<Integer, Integer>) map.updated(Integer.valueOf(kv[0]), Integer.valueOf(kv[1]));
        }
        return map.hashCode();
      }
      case "long": return Statics.longHash(Long.parseLong(args[0]));
      // The bits of the value, as hexadecimal digits
      case "double": return Statics.doubleHash(Double.longBitsToDouble(Long.parseUnsignedLong(args[0], 16)));
      case "boolean": return Boolean.valueOf(args[0]).hashCode();
      case "bigint": return new scala.math.BigInt(new java.math.BigInteger(args[0])).hashCode();
      case "biginteger": return new java.math.BigInteger(args[0]).hashCode();
      default: throw new IllegalArgumentException(name);
    }
  }

  public static void main(String[] args) throws Exception {
    BufferedReader in = new BufferedReader(new InputStreamReader(System.in));
    StringBuilder out = new StringBuilder();
    for (String line = in.readLine(); line != null; line = in.readLine()) {
      String[] words = line.trim().split(" ");
      out.append(hash(words[0], java.util.Arrays.copyOfRange(words, 1, words.length))).append('\n');
    }
    System.out.print(out);
  }
}

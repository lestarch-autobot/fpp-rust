import java.lang.reflect.*;
import java.util.ArrayList;
import scala.collection.immutable.List;
import scala.jdk.javaapi.CollectionConverters;
import fpp.compiler.analysis.*;
import fpp.compiler.util.File;

/** Prints the Scala hash code of every telemetry channel entry of every dictionary,
 *  and the tree of hash codes below the entries whose qualified name matches a regex.
 *  Used to port Scala hash codes (see HISTORY.md, `omittedArray`).
 *
 *  javac -cp target/reference/bin/fpp.jar -d target/oracle scripts/scala-oracle/*.java
 *  java -cp target/reference/bin/fpp.jar:target/oracle HashTree <depth> <name-regex> <file.fpp ...> */
public class HashTree {
  static Object right(scala.util.Either<?, ?> e) {
    if (e.isLeft()) Reference.rejected(e.left().get());
    return e.toOption().get();
  }
  static void tree(String name, Object o, int depth, String ind) {
    String cls = o == null ? "null" : o.getClass().getName().replace("fpp.compiler.", "");
    String v = "";
    if (o instanceof String || o instanceof Number || o instanceof Boolean || o instanceof scala.math.BigInt) v = " = " + o;
    System.out.println(ind + name + ": " + cls + " #" + (o == null ? 0 : o.hashCode()) + v);
    if (depth == 0 || o == null) return;
    if (o instanceof scala.collection.Map<?, ?> m) {
      int i = 0;
      for (Object kv : CollectionConverters.asJava(m.toList())) tree("[" + (i++) + "]", kv, depth - 1, ind + "  ");
    } else if (o instanceof scala.collection.Iterable<?> it) {
      int i = 0;
      for (Object x : CollectionConverters.asJava(it.toList())) tree("[" + (i++) + "]", x, depth - 1, ind + "  ");
    } else if (o instanceof scala.Product p && !(o instanceof String)) {
      for (int i = 0; i < p.productArity(); i++) tree(p.productElementName(i), p.productElement(i), depth - 1, ind + "  ");
    }
  }
  public static void main(String[] args) throws Exception {
    Reference.dieOfExceptions();
    int depth = Integer.parseInt(args[0]);
    String filter = args[1];
    ArrayList<File> files = new ArrayList<>();
    for (int i = 2; i < args.length; i++) files.add(File.fromString(args[i]));
    List<File> fl = CollectionConverters.asScala(files).toList();
    Object comp = Analysis$.MODULE$;
    Method apply = null;
    for (Method m : comp.getClass().getMethods()) if (m.getName().equals("apply") && m.getParameterCount() > 3) apply = m;
    Object[] a = new Object[apply.getParameterCount()];
    for (int i = 0; i < a.length; i++) a[i] = comp.getClass().getMethod("$lessinit$greater$default$" + (i + 1)).invoke(comp);
    a[0] = fl.toSet();
    Analysis an = (Analysis) apply.invoke(comp, a);
    Object tul = right(fpp.compiler.tools.ToolUtils$.MODULE$.parseFiles(fl));
    scala.Tuple2<Analysis, ?> r = (scala.Tuple2<Analysis, ?>) right(CheckSemantics$.MODULE$.tuList(an, (List) tul));
    an = r._1();
    for (Object d : CollectionConverters.asJava(an.dictionaryMap().values().toList())) {
      Dictionary dict = (Dictionary) d;
      for (Object kv : CollectionConverters.asJava(dict.tlmChannelEntryMap().toList())) {
        scala.Tuple2<?, ?> t = (scala.Tuple2<?, ?>) kv;
        Dictionary.TlmChannelEntry e = (Dictionary.TlmChannelEntry) t._2();
        String qn = e.getQualifiedName().toString();
        System.out.println("ENTRY " + t._1() + " " + qn + " #" + e.hashCode());
        if (qn.matches(filter)) tree("entry", e, depth, "  ");
      }
    }
  }
}

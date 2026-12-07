import java.lang.reflect.*;
import java.util.ArrayList;
import scala.collection.immutable.List;
import scala.jdk.javaapi.CollectionConverters;
import fpp.compiler.analysis.*;
import fpp.compiler.util.File;

/** Prints the implied uses of every node that has some, by kind, in the iteration order
 *  of their sets, with their Scala hash codes.
 *
 *  java -cp target/reference/bin/fpp.jar:target/oracle ImpliedUses <file.fpp ...> */
public class ImpliedUses {
  static Object right(scala.util.Either<?, ?> e) {
    if (e.isLeft()) Reference.rejected(e.left().get());
    return e.toOption().get();
  }
  public static void main(String[] args) throws Exception {
    Reference.dieOfExceptions();
    ArrayList<File> files = new ArrayList<>();
    for (int i = 0; i < args.length; i++) files.add(File.fromString(args[i]));
    List<File> fl = CollectionConverters.asScala(files).toList();
    Object comp = Analysis$.MODULE$;
    Method apply = null;
    for (Method m : comp.getClass().getMethods()) if (m.getName().equals("apply") && m.getParameterCount() > 3) apply = m;
    Object[] a = new Object[apply.getParameterCount()];
    for (int i = 0; i < a.length; i++) a[i] = comp.getClass().getMethod("$lessinit$greater$default$" + (i + 1)).invoke(comp);
    a[0] = fl.toSet();
    Analysis an = (Analysis) apply.invoke(comp, a);
    // The dictionary tools request the implied uses of dictionary generation
    for (int i = 0; i < a.length; i++) if (an.productElementName(i).equals("dictionaryGeneration")) a[i] = true;
    an = (Analysis) apply.invoke(comp, a);
    Object tul = right(fpp.compiler.tools.ToolUtils$.MODULE$.parseFiles(fl));
    scala.Tuple2<Analysis, ?> r = (scala.Tuple2<Analysis, ?>) right(CheckSemantics$.MODULE$.tuList(an, (List) tul));
    an = r._1();
    java.util.TreeMap<Integer, Object> nodes = new java.util.TreeMap<>();
    for (Object kv : CollectionConverters.asJava(an.impliedUseMap().toList())) {
      scala.Tuple2<?, ?> t = (scala.Tuple2<?, ?>) kv;
      nodes.put((Integer) t._1(), t._2());
    }
    for (var node : nodes.entrySet()) {
      java.util.TreeMap<String, Object> kinds = new java.util.TreeMap<>();
      scala.collection.immutable.Map<?, ?> uses = (scala.collection.immutable.Map<?, ?>) node.getValue();
      for (Object kv : CollectionConverters.asJava(uses.toList())) {
        scala.Tuple2<?, ?> t = (scala.Tuple2<?, ?>) kv;
        kinds.put(t._1().toString(), t._2());
      }
      for (var kind : kinds.entrySet()) {
        scala.collection.immutable.Set<?> set = (scala.collection.immutable.Set<?>) kind.getValue();
        for (Object u : CollectionConverters.asJava(set.toList())) {
          ImpliedUse use = (ImpliedUse) u;
          System.out.println(node.getKey() + " " + kind.getKey() + " " + use.name() + " " + use.id() + " #" + use.hashCode());
        }
      }
    }
  }
}

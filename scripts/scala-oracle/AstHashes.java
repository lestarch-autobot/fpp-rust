import java.lang.reflect.*;
import java.util.ArrayList;
import java.util.TreeMap;
import scala.collection.immutable.List;
import scala.jdk.javaapi.CollectionConverters;
import fpp.compiler.analysis.*;
import fpp.compiler.ast.AstNode;
import fpp.compiler.util.File;

/** Prints, for every AST node of the checked model (of the parsed
 *  model if it does not check) by identifier, the Scala
 *  hash code of the node, the hash code of its data and the class of its data.
 *  The port of the structural hashes of the syntax tree is checked against it
 *  (fpp/examples/ast-hashes.rs prints the same).
 *
 *  javac -cp target/reference/bin/fpp.jar -d target/oracle scripts/scala-oracle/*.java
 *  java -cp target/reference/bin/fpp.jar:target/oracle AstHashes <file.fpp ...> */
public class AstHashes {
  static TreeMap<Integer, String> nodes = new TreeMap<>();
  static void walk(Object o) {
    if (o instanceof AstNode<?> n) {
      
      nodes.put(n.id(), n.hashCode() + " " + n.data().hashCode() + " " + n.data().getClass().getSimpleName());
    }
    if (o instanceof scala.collection.Iterable<?> it) {
      for (Object x : CollectionConverters.asJava(it.toList())) walk(x);
    } else if (o instanceof scala.Product p) {
      for (int i = 0; i < p.productArity(); i++) walk(p.productElement(i));
    }
  }
  public static void main(String[] args) throws Exception {
    ArrayList<File> files = new ArrayList<>();
    for (String arg : args) files.add(File.fromString(arg));
    List<File> fl = CollectionConverters.asScala(files).toList();
    Object comp = Analysis$.MODULE$;
    Method apply = null;
    for (Method m : comp.getClass().getMethods()) if (m.getName().equals("apply") && m.getParameterCount() > 3) apply = m;
    Object[] a = new Object[apply.getParameterCount()];
    for (int i = 0; i < a.length; i++) a[i] = comp.getClass().getMethod("$lessinit$greater$default$" + (i + 1)).invoke(comp);
    a[0] = fl.toSet();
    Analysis an = (Analysis) apply.invoke(comp, a);
    scala.util.Either<?, ?> tul = fpp.compiler.tools.ToolUtils$.MODULE$.parseFiles(fl);
    if (tul.isLeft()) { System.out.println("error"); return; }
    scala.util.Either<?, ?> checked = CheckSemantics$.MODULE$.tuList(an, (List) tul.toOption().get());
    // A model that does not check still has the tree the parser built
    walk(checked.isLeft() ? tul.toOption().get() : ((scala.Tuple2<?, ?>) checked.toOption().get())._2());
    nodes.forEach((id, hashes) -> System.out.println(id + " " + hashes));
  }
}

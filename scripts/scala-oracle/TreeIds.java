import java.lang.reflect.*;
import java.util.ArrayList;
import java.util.TreeMap;
import scala.collection.immutable.List;
import scala.jdk.javaapi.CollectionConverters;
import fpp.compiler.analysis.*;
import fpp.compiler.ast.AstNode;
import fpp.compiler.util.File;

/** Prints the identifier and the location of every AST node of the checked model,
 *  that is after all transformations (included files, templates, state enums),
 *  by identifier. These are the identifiers that the hash codes of semantic
 *  objects contain.
 *
 *  javac -cp target/reference/bin/fpp.jar -d target/oracle scripts/scala-oracle/*.java
 *  java -cp target/reference/bin/fpp.jar:target/oracle TreeIds <file.fpp ...> */
public class TreeIds {
  static TreeMap<Integer, String> nodes = new TreeMap<>();
  static void walk(Object o) {
    if (o instanceof AstNode<?> n) {
      scala.Option<?> l = fpp.compiler.ast.Locations$.MODULE$.getOpt(n.id());
      nodes.put(n.id(), l.isEmpty() ? "-" : l.get().toString().replace("\n", " "));
    }
    if (o instanceof scala.collection.Iterable<?> it) {
      for (Object x : CollectionConverters.asJava(it.toList())) walk(x);
    } else if (o instanceof scala.Product p) {
      for (int i = 0; i < p.productArity(); i++) walk(p.productElement(i));
    }
  }
  public static void main(String[] args) throws Exception {
    Reference.dieOfExceptions();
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
    if (tul.isLeft()) Reference.rejected(tul.left().get());
    scala.util.Either<?, ?> checked = CheckSemantics$.MODULE$.tuList(an, (List) tul.toOption().get());
    if (checked.isLeft()) Reference.rejected(checked.left().get());
    walk(((scala.Tuple2<?, ?>) checked.toOption().get())._2());
    nodes.forEach((id, location) -> System.out.println(id + " " + location));
  }
}

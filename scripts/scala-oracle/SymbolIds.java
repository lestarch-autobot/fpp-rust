import java.lang.reflect.*;
import java.util.ArrayList;
import java.util.TreeSet;
import scala.collection.immutable.List;
import scala.jdk.javaapi.CollectionConverters;
import fpp.compiler.analysis.*;
import fpp.compiler.util.File;

/** Prints the qualified name and the AST node id of every symbol of the checked model,
 *  sorted. The ids are those after all transformations (included files, templates,
 *  state enums), which is what the hash codes of the symbols contain.
 *
 *  javac -cp target/reference/bin/fpp.jar -d target/oracle scripts/scala-oracle/*.java
 *  java -cp target/reference/bin/fpp.jar:target/oracle SymbolIds <file.fpp ...> */
public class SymbolIds {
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
    an = (Analysis) ((scala.Tuple2<?, ?>) checked.toOption().get())._1();
    ArrayList<Object> symbols = new ArrayList<>();
    symbols.addAll(CollectionConverters.asJava(an.parentSymbolMap().keys().toList()));
    symbols.addAll(CollectionConverters.asJava(an.parentSymbolMap().values().toList()));
    symbols.addAll(CollectionConverters.asJava(an.symbolScopeMap().keys().toList()));
    TreeSet<String> lines = new TreeSet<>();
    for (Object o : symbols) {
      Symbol s = (Symbol) o;
      lines.add(((scala.Function1<Object, Object>) (Object) an.getQualifiedName()).apply(s) + " " + s.getNodeId());
    }
    for (String line : lines) System.out.println(line);
  }
}

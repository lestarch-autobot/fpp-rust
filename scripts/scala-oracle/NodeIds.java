import java.lang.reflect.Method;
import java.util.ArrayList;
import scala.collection.immutable.List;
import scala.jdk.javaapi.CollectionConverters;
import fpp.compiler.analysis.Analysis;
import fpp.compiler.analysis.Analysis$;
import fpp.compiler.util.File;

/** Prints the location of every AST node identifier that the Scala parser
 *  allocated for the files and the files they include, including those of
 *  abandoned parses. A model that is rejected prints the identifiers
 *  allocated up to the error, and the exit status is 3 (scripts/scala_oracle.py).
 *
 *  javac -cp target/reference/bin/fpp.jar -d target/oracle scripts/scala-oracle/*.java
 *  java -cp target/reference/bin/fpp.jar:target/oracle NodeIds <file.fpp ...> */
public class NodeIds {
  /** An analysis with the default value of every field and the input files */
  static Analysis analysis(List<File> files) throws Exception {
    Object companion = Analysis$.MODULE$;
    Method apply = null;
    for (Method m : companion.getClass().getMethods())
      if (m.getName().equals("apply") && m.getParameterCount() > 3) apply = m;
    Object[] args = new Object[apply.getParameterCount()];
    for (int i = 0; i < args.length; i++)
      args[i] = companion.getClass().getMethod("$lessinit$greater$default$" + (i + 1)).invoke(companion);
    args[0] = files.toSet();
    return (Analysis) apply.invoke(companion, args);
  }
  public static void main(String[] args) throws Exception {
    ArrayList<File> files = new ArrayList<>();
    for (String a : args) files.add(File.fromString(a));
    List<File> fl = CollectionConverters.asScala(files).toList();
    scala.util.Either<?, ?> e = fpp.compiler.tools.ToolUtils$.MODULE$.parseFiles(fl);
    // The tools resolve the include specifiers next, which parses the included files
    if (e.isRight())
      e = fpp.compiler.transform.ResolveSpecInclude$.MODULE$.transUnitList(analysis(fl), (List) e.toOption().get());
    int n = fpp.compiler.ast.AstNode$.MODULE$.getId();
    for (int i = 0; i < n; i++) {
      scala.Option<?> l = fpp.compiler.ast.Locations$.MODULE$.getOpt(i);
      System.out.println(i + " " + (l.isEmpty() ? "-" : l.get().toString().replace("\n", " ")));
    }
    if (e.isLeft()) System.exit(3);
  }
}

import java.util.ArrayList;
import scala.collection.immutable.List;
import scala.jdk.javaapi.CollectionConverters;
import fpp.compiler.util.File;

/** Prints the location of every AST node identifier the Scala parser allocated,
 *  including those of abandoned parses.
 *
 *  javac -cp target/reference/bin/fpp.jar -d target/oracle scripts/scala-oracle/*.java
 *  java -cp target/reference/bin/fpp.jar:target/oracle NodeIds <file.fpp ...> */
public class NodeIds {
  public static void main(String[] args) throws Exception {
    ArrayList<File> files = new ArrayList<>();
    for (String a : args) files.add(File.fromString(a));
    List<File> fl = CollectionConverters.asScala(files).toList();
    scala.util.Either<?, ?> e = fpp.compiler.tools.ToolUtils$.MODULE$.parseFiles(fl);
    if (e.isLeft()) throw new RuntimeException("" + e);
    int n = fpp.compiler.ast.AstNode$.MODULE$.getId();
    for (int i = 0; i < n; i++) {
      scala.Option<?> l = fpp.compiler.ast.Locations$.MODULE$.getOpt(i);
      System.out.println(i + " " + (l.isEmpty() ? "-" : l.get().toString().replace("\n", " ")));
    }
  }
}

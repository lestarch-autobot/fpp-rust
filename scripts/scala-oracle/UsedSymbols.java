import java.lang.reflect.*;
import java.util.ArrayList;
import scala.collection.immutable.List;
import scala.jdk.javaapi.CollectionConverters;
import fpp.compiler.analysis.*;
import fpp.compiler.util.File;

/** Prints the used symbols of every dictionary in the iteration order of their set,
 *  with their Scala hash codes.
 *
 *  java -cp target/reference/bin/fpp.jar:target/oracle UsedSymbols <file.fpp ...> */
public class UsedSymbols {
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
    for (Object d : CollectionConverters.asJava(an.dictionaryMap().values().toList())) {
      Dictionary dict = (Dictionary) d;
      System.out.println("SET " + dict.usedSymbolSet().getClass().getSimpleName());
      for (Object s : CollectionConverters.asJava(dict.usedSymbolSet().toList())) {
        Symbol symbol = (Symbol) s;
        System.out.println(symbol.getClass().getSimpleName() + " " + symbol.getUnqualifiedName() + " #" + symbol.hashCode());
      }
    }
  }
}

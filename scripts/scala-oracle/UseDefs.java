import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.lang.reflect.Method;
import java.util.ArrayList;
import scala.collection.immutable.List;
import scala.jdk.javaapi.CollectionConverters;
import fpp.compiler.analysis.*;
import fpp.compiler.ast.*;
import fpp.compiler.util.*;

/** What the reference resolves in a model, for scripts/lsp-requests-vs-scala.py.
 *
 *  Reads requests from standard input, one per line, and answers each between
 *  the lines `BEGIN` and `END <status>` (`OK`, `REJECTED` with the error of
 *  the reference, `DIED` when it throws):
 *
 *  `USES <file>...`: the analysis of the files as one model. Tab-separated rows:
 *    USE   <use location> <kind of symbol> <qualified name> <location of the symbol>
 *    SYM   <kind of symbol> <qualified name> <location of the symbol>
 *    SMUSE as USE, for a member of a state machine (`<machine>::<name>`)
 *    INST  <instance> <location of its component>
 *    PORT, TLM, TPORT  <component or topology> <name> <location>
 *  A location is `<file> <line> <column> <-|I|X|IX>` (included, expanded).
 *
 *  `AST <file>`: the syntax tree of the file, as `fpp-syntax -a` prints it.
 */
public class UseDefs {
  static final class Rejected extends RuntimeException {
    Rejected(Object error) { super(String.valueOf(error)); }
  }

  static Object right(scala.util.Either<?, ?> e) {
    if (e.isLeft()) throw new Rejected(e.left().get());
    return e.toOption().get();
  }

  static String loc(int id) {
    scala.Option<Location> o = Locations$.MODULE$.getOpt(id);
    if (o.isEmpty()) return "?\t0\t0\t-";
    Location l = o.get();
    String inc = (l.includingLoc().isDefined() ? "I" : "") + (l.expandingLoc().isDefined() ? "X" : "");
    scala.util.parsing.input.Position p = l.pos();
    return l.file() + "\t" + p.line() + "\t" + p.column() + "\t" + (inc.isEmpty() ? "-" : inc);
  }

  static List<File> files(String[] names) {
    ArrayList<File> files = new ArrayList<>();
    for (int i = 1; i < names.length; i++) files.add(File.fromString(names[i]));
    return CollectionConverters.asScala(files).toList();
  }

  @SuppressWarnings("unchecked")
  static void ast(String[] request, StringBuilder out) throws Exception {
    Object tul = right(fpp.compiler.tools.ToolUtils$.MODULE$.parseFiles(files(request)));
    Object writer = fpp.compiler.codegen.AstWriter$.MODULE$;
    Method transUnit = null;
    for (Method m : writer.getClass().getMethods())
      if (m.getName().equals("transUnit") && m.getParameterCount() == 2) transUnit = m;
    for (Object tu : CollectionConverters.asJava((List<Object>) tul))
      for (Object line : CollectionConverters.asJava(
          (List<Object>) transUnit.invoke(writer, scala.runtime.BoxedUnit.UNIT, tu)))
        out.append(line).append('\n');
  }

  @SuppressWarnings("unchecked")
  static void uses(String[] request, StringBuilder out) throws Exception {
    List<File> fl = files(request);
    Object comp = Analysis$.MODULE$;
    Method apply = null;
    for (Method m : comp.getClass().getMethods())
      if (m.getName().equals("apply") && m.getParameterCount() > 3) apply = m;
    Object[] a = new Object[apply.getParameterCount()];
    for (int i = 0; i < a.length; i++)
      a[i] = comp.getClass().getMethod("$lessinit$greater$default$" + (i + 1)).invoke(comp);
    a[0] = fl.toSet();
    Analysis an = (Analysis) apply.invoke(comp, a);
    Object tul = right(fpp.compiler.tools.ToolUtils$.MODULE$.parseFiles(fl));
    scala.Tuple2<Analysis, ?> r =
        (scala.Tuple2<Analysis, ?>) right(CheckSemantics$.MODULE$.tuList(an, (List) tul));
    an = r._1();
    for (Object o : CollectionConverters.asJava(an.useDefMap().toList())) {
      scala.Tuple2<Object, Symbol> t = (scala.Tuple2<Object, Symbol>) o;
      Symbol s = t._2();
      out.append("USE\t" + loc((Integer) t._1()) + "\t" + s.getClass().getSimpleName() + "\t"
          + an.getQualifiedName().apply(s) + "\t" + loc(s.getNodeId()) + "\n");
    }
    for (Object o : CollectionConverters.asJava(an.parentSymbolMap().toList())) {
      scala.Tuple2<Symbol, Symbol> t = (scala.Tuple2<Symbol, Symbol>) o;
      for (Symbol s : new Symbol[] {t._1(), t._2()})
        out.append("SYM\t" + s.getClass().getSimpleName() + "\t" + an.getQualifiedName().apply(s)
            + "\t" + loc(s.getNodeId()) + "\n");
    }
    for (Object o : CollectionConverters.asJava(an.stateMachineMap().toList())) {
      scala.Tuple2<Symbol, StateMachine> t = (scala.Tuple2<Symbol, StateMachine>) o;
      String machine = an.getQualifiedName().apply(t._1()).toString();
      StateMachineAnalysis sma = t._2().sma();
      for (Object u : CollectionConverters.asJava(sma.useDefMap().toList())) {
        scala.Tuple2<Object, StateMachineSymbol> ut = (scala.Tuple2<Object, StateMachineSymbol>) u;
        StateMachineSymbol s = ut._2();
        out.append("SMUSE\t" + loc((Integer) ut._1()) + "\t" + s.getClass().getSimpleName() + "\t"
            + machine + "::" + s.getUnqualifiedName() + "\t" + loc(s.getNodeId()) + "\n");
      }
    }
    for (Object o : CollectionConverters.asJava(an.componentInstanceMap().toList())) {
      scala.Tuple2<Symbol, ComponentInstance> t = (scala.Tuple2<Symbol, ComponentInstance>) o;
      out.append("INST\t" + an.getQualifiedName().apply(t._1()) + "\t"
          + loc(t._2().component().aNode()._2().id()) + "\n");
    }
    for (Object o : CollectionConverters.asJava(an.componentMap().toList())) {
      scala.Tuple2<Symbol, Component> t = (scala.Tuple2<Symbol, Component>) o;
      String name = an.getQualifiedName().apply(t._1()).toString();
      for (Object p : CollectionConverters.asJava(t._2().portInterface().portMap().toList())) {
        scala.Tuple2<String, PortInstance> pt = (scala.Tuple2<String, PortInstance>) p;
        out.append("PORT\t" + name + "\t" + pt._1() + "\t" + loc(pt._2().getNodeId()) + "\n");
      }
      for (Object p : CollectionConverters.asJava(t._2().tlmChannelNameMap().toList())) {
        scala.Tuple2<String, TlmChannel> pt = (scala.Tuple2<String, TlmChannel>) p;
        out.append("TLM\t" + name + "\t" + pt._1() + "\t" + loc(pt._2().aNode()._2().id()) + "\n");
      }
    }
    for (Object o : CollectionConverters.asJava(an.topologyMap().toList())) {
      scala.Tuple2<Symbol, Topology> t = (scala.Tuple2<Symbol, Topology>) o;
      String name = an.getQualifiedName().apply(t._1()).toString();
      for (Object p : CollectionConverters.asJava(t._2().portInterface().portMap().toList())) {
        scala.Tuple2<String, PortInstance> pt = (scala.Tuple2<String, PortInstance>) p;
        out.append("TPORT\t" + name + "\t" + pt._1() + "\t" + loc(pt._2().getNodeId()) + "\n");
      }
    }
  }

  /** One request, on a thread with the stack of the reference's native image */
  static void answer(String line) throws InterruptedException {
    String[] request = line.split("\t");
    StringBuilder out = new StringBuilder();
    String[] status = {"OK"};
    Thread thread = new Thread(null, () -> {
      try {
        if (request[0].equals("AST")) ast(request, out); else uses(request, out);
      } catch (Throwable thrown) {
        Throwable cause = thrown;
        while (cause instanceof java.lang.reflect.InvocationTargetException && cause.getCause() != null)
          cause = cause.getCause();
        if (!(cause instanceof Exception || cause instanceof StackOverflowError)) {
          cause.printStackTrace();
          System.exit(1);
        }
        out.setLength(0);
        status[0] = (cause instanceof Rejected ? "REJECTED\t" : "DIED\t")
            + String.valueOf(cause.getMessage()).replace('\n', ' ');
      }
    }, "request", 1L << 30);
    thread.start();
    thread.join();
    System.out.print("BEGIN\n" + out + "END\t" + status[0] + "\n");
    System.out.flush();
  }

  public static void main(String[] args) throws Exception {
    BufferedReader in = new BufferedReader(new InputStreamReader(System.in, "UTF-8"));
    System.setOut(new java.io.PrintStream(new java.io.FileOutputStream(java.io.FileDescriptor.out), false, "UTF-8"));
    for (String line = in.readLine(); line != null; line = in.readLine()) answer(line);
  }
}

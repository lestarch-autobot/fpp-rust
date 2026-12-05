import java.io.*;
import java.lang.classfile.*;
import java.lang.constant.*;
import java.lang.instrument.*;
import java.security.ProtectionDomain;
import java.util.*;

/** Java agent: records each fpp.compiler source line that calls an
 *  order-revealing or deriving method of a Scala immutable hash/small Set/Map. */
public class IterTrace {
  static final Set<String> SKIP = Set.of("contains","apply","get","getOrElse","size","knownSize","isEmpty","nonEmpty",
    "updated","incl","excl","removed","hashCode","equals","$plus","$minus","className","iterableFactory","mapFactory",
    "empty","canEqual","subsetOf","applyOrElse","isDefinedAt","<init>","<clinit>","stringPrefix","withDefaultValue","withDefault","default","toString","rootNode","sizeCompare","sizeIs","lengthCompare");
  static final Set<String> seen = Collections.synchronizedSet(new TreeSet<>());
  static final ThreadLocal<Boolean> busy = ThreadLocal.withInitial(() -> false);
  public static void hit(String what) {
    if (busy.get()) return;
    busy.set(true);
    try {
      StackWalker.getInstance().walk(s -> {
        var it = s.iterator(); String via = null;
        while (it.hasNext()) {
          var f = it.next(); String c = f.getClassName();
          if (c.equals("IterTrace")) continue;
          if (c.startsWith("fpp.compiler")) { seen.add(f.getFileName() + ":" + f.getLineNumber() + " " + (via == null ? what : via) + " <" + what); break; }
          if (!c.startsWith("scala.")) break;
          // the outermost collection method between the fpp frame and here names the operation
          via = c.replace("scala.collection.", "") + "." + f.getMethodName();
        }
        return null;
      });
    } finally { busy.set(false); }
  }
  public static void premain(String arg, Instrumentation inst) {
    String dir = System.getenv("ITERTRACE_DIR");
    Runtime.getRuntime().addShutdownHook(new Thread(() -> {
      try (PrintWriter w = new PrintWriter(new File(dir, ProcessHandle.current().pid() + "-" + System.nanoTime() + ".txt"))) {
        synchronized (seen) { for (String s : seen) w.println(s); }
      } catch (IOException e) { e.printStackTrace(); }
    }));
    inst.addTransformer(new ClassFileTransformer() {
      public byte[] transform(ClassLoader l, String name, Class<?> c, ProtectionDomain d, byte[] bytes) {
        if (name == null || !name.matches("scala/collection/immutable/(HashSet|HashMap|Set\\$Set[2-4]|Map\\$Map[2-4])")) return null;
        try {
          ClassFile cf = ClassFile.of(ClassFile.ClassHierarchyResolverOption.of(ClassHierarchyResolver.ofResourceParsing(l)));
          String cls = name.substring(name.lastIndexOf('/') + 1);
          ClassTransform ct = (cb, ce) -> {
            if (ce instanceof MethodModel mm && mm.code().isPresent() && mm.flags().has(java.lang.reflect.AccessFlag.PUBLIC)
                && !mm.flags().has(java.lang.reflect.AccessFlag.STATIC) && !SKIP.contains(mm.methodName().stringValue())) {
              String what = cls + "." + mm.methodName().stringValue();
              cb.transformMethod(mm, MethodTransform.transformingCode(new CodeTransform() {
                public void atStart(CodeBuilder b) {
                  b.ldc(what); b.invokestatic(ClassDesc.of("IterTrace"), "hit", MethodTypeDesc.ofDescriptor("(Ljava/lang/String;)V"));
                }
                public void accept(CodeBuilder b, CodeElement e) { b.with(e); }
              }));
            } else cb.with(ce);
          };
          return cf.transformClass(cf.parse(bytes), ct);
        } catch (Throwable t) { t.printStackTrace(); return null; }
      }
    });
  }
}

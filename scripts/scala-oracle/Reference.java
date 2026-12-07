/** What the oracles share: the exit statuses with which an oracle says that
 *  the reference does not accept the model (scripts/scala_oracle.py). */
public final class Reference {
  static final int REJECTED = 3;
  static final int DIED = 4;

  /** The reference reports an error in the model */
  static void rejected(Object error) {
    System.err.println("error: " + error);
    System.exit(REJECTED);
  }

  /** An exception that the reference throws on the model, of which its tools
   *  die with a stack trace, ends the oracle with `DIED`. Running out of
   *  memory and the other errors of the Java runtime, a stack overflow
   *  apart, say nothing about the model: they stay a failed run. */
  static void dieOfExceptions() {
    Thread.setDefaultUncaughtExceptionHandler((thread, thrown) -> {
      Throwable cause = thrown;
      while (cause instanceof java.lang.reflect.InvocationTargetException && cause.getCause() != null)
        cause = cause.getCause();
      cause.printStackTrace();
      System.exit(cause instanceof Exception || cause instanceof StackOverflowError ? DIED : 1);
    });
  }
}

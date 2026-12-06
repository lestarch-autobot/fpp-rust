import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.LinkOption;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.attribute.PosixFilePermissions;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.stream.Stream;

/**
 * What `java.nio.file.Paths.get` and `java.nio.file.Files.createDirectories`
 * do, seen through their public API: the oracle of
 * `fpp_layout_writer/src/java_files.rs`.
 *
 * usage: java FilesProbe.java ROOT < cases > expected
 *
 * ROOT is a relative path to an empty scratch directory. A case is one line,
 * `STEP; STEP; ... | PART PART ...`. The steps build a directory `ROOT/cN`:
 * `d PATH` makes directories, `f PATH` a file, `l TARGET PATH` a symbolic
 * link, `m MODE PATH` sets permissions (`r-xr-xr-x`). The parts are the
 * arguments of `Paths.get`, the first one below `ROOT/cN` (`_` is the empty
 * string). The answer is the path, the result of `createDirectories` on it
 * (with the working directory as `$PWD`), and what is in `ROOT/cN`
 * afterwards. `LONG` in a part is a name of 300 characters.
 */
public class FilesProbe {
  public static void main(String[] args) throws IOException {
    String root = args[0];
    String working = Paths.get("").toAbsolutePath().toString();
    BufferedReader in = new BufferedReader(new InputStreamReader(System.in, StandardCharsets.UTF_8));
    StringBuilder out = new StringBuilder();
    int number = 0;
    for (String line = in.readLine(); line != null; line = in.readLine()) {
      if (line.isEmpty() || line.startsWith("#")) continue;
      String base = root + "/c" + number++;
      Path scratch = Paths.get(base);
      Files.createDirectory(scratch);
      String[] halves = line.split("\\|", -1);
      List<Path> restricted = new ArrayList<>();
      for (String step : halves[0].split(";")) {
        String[] words = step.trim().split(" ");
        switch (words[0]) {
          case "d" -> Files.createDirectories(scratch.resolve(words[1]));
          case "f" -> Files.createFile(scratch.resolve(words[1]));
          case "l" -> Files.createSymbolicLink(scratch.resolve(words[2]), Paths.get(words[1]));
          case "m" -> {
            Path path = scratch.resolve(words[2]);
            Files.setPosixFilePermissions(path, PosixFilePermissions.fromString(words[1]));
            restricted.add(path);
          }
          default -> {}
        }
      }
      String[] parts = halves[1].trim().split(" ");
      for (int i = 0; i < parts.length; i++) {
        parts[i] = parts[i].equals("_") ? "" : parts[i].replace("LONG", "x".repeat(300));
      }
      Path path = Paths.get(base + "/" + parts[0], Arrays.copyOfRange(parts, 1, parts.length));
      out.append("case ").append(line).append('\n');
      out.append("  path ").append(path.toString().substring(base.length()).replace("x".repeat(300), "LONG")).append('\n');
      String result = "ok";
      try {
        Files.createDirectories(path);
      } catch (Exception e) {
        result = e.toString().replace(working, "$PWD").replace("x".repeat(300), "LONG");
      }
      out.append("  result ").append(result).append('\n');
      for (Path path2 : restricted) {
        Files.setPosixFilePermissions(path2, PosixFilePermissions.fromString("rwxr-xr-x"));
      }
      try (Stream<Path> tree = Files.walk(scratch)) {
        for (Path entry : tree.sorted().toList()) {
          if (entry.equals(scratch)) continue;
          String name = scratch.relativize(entry).toString();
          if (Files.isSymbolicLink(entry)) {
            out.append("  l ").append(name).append(" -> ").append(Files.readSymbolicLink(entry)).append('\n');
          } else if (Files.isDirectory(entry, LinkOption.NOFOLLOW_LINKS)) {
            out.append("  d ").append(name).append('\n');
          } else {
            out.append("  f ").append(name).append('\n');
          }
        }
      }
    }
    System.out.print(out);
  }
}

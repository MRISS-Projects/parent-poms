# Build Tools

Shared build configuration files, loaded by Maven plugins from their classpath.

- `mriss/checkstyle.xml`: the Checkstyle ruleset `products` enforces. It is Checkstyle's own
  `google_checks.xml` with four-space indentation, line length 120, every finding an error, and
  LF line endings required. Each change from Google's file is marked by a comment naming `#116`.

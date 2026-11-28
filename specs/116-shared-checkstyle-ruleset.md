# Spec: ship a shared Checkstyle ruleset and enforce Checkstyle and SpotBugs in `products` (`#116`)

| | |
|---|---|
| Issue | [`#116`](https://github.com/MRISS-Projects/parent-poms/issues/116): Ship a shared Checkstyle ruleset and enforce Checkstyle and SpotBugs in products |
| Milestone | `3.11.3-SNAPSHOT`, a hotfix line carrying only this issue. 3.11.3 is released when DSH is green against it |
| Branch | `issue-116-shared-checkstyle-ruleset`, cut from `master` at `80bf92de` |
| Asked for by | [`MRISS-Projects/dsh#132`](https://github.com/MRISS-Projects/dsh/issues/132), whose spec is `specs/stories/132-enforce-spotbugs-and-checkstyle.md` in DSH |

> **For agentic workers:** implement this task-by-task. Steps use checkbox (`- [ ]`) syntax.

**Goal.** A product of `products` fails its build at `verify` on any Checkstyle or SpotBugs finding,
and publishes both reports on its site, with the ruleset and the plugin configuration owned here.

**Architecture.** A new `build-tools` jar module carries the Checkstyle ruleset as a classpath
resource. `products/pom.xml` configures both plugins, binds their `check` goals to `verify`, adds a
profile for an optional SpotBugs exclude file, and adds both reports. The root `pom.xml` gains the
module and three version properties. `master` is re-versioned to the hotfix `SNAPSHOT`.

## 1. What is true today

1. **Neither analyser appears anywhere** in parent-poms or in DSH. DSH's conventions say "Follow
   Google Java Style Guide" and "Maximum line length: 120 characters", and nothing enforces either.
2. **`master` is `3.12.0-SNAPSHOT`**, with nothing on it since the 3.11.2 release (`80bf92de`). Its
   milestone `3.12.0-SNAPSHOT` holds `#90` and `#109`, which wait for this hotfix, as they did for
   3.11.1 and 3.11.2.
3. **DSH is the only product on the current `products`.** `mail-processor-service` is pinned to
   3.6.3 and `radio` has no parent, so turning the checks on breaks nobody else.
4. **Checkstyle's built-in `google_checks.xml` hard-codes two-space indentation.** No property
   overrides `Indentation`'s offsets, so a ruleset of our own is needed, and a jar is how Maven
   shares one between repositories.

## 2. Design

### 2.1 The versions

| Artifact | Version | Why |
|---|---|---|
| `maven-checkstyle-plugin` | 3.6.0 | Latest |
| `com.puppycrawl.tools:checkstyle` | 12.3.1 | The last line that runs on Java 17: 13.0 and later are compiled for Java 21 (class major 65), 12.3.1 for Java 17 (61) |
| `com.github.spotbugs:spotbugs-maven-plugin` | 4.10.5.0 | Latest; SpotBugs 4.10.5, compiled for Java 11 |

### 2.2 The version reference to `build-tools`

`build-tools` is a reactor module that inherits the root's version, and `products` names it with a
**literal** version. `${project.version}` would be interpolated in the consumer, as the consumer's
own version, and a property declared in `products` is one a consumer could override.

**Corrected after DSH `#132`'s review.** This section first said the release's root
`versions:set -N` rewrites the literal, so `deploy.yml` needed no change. A probe in DSH `#132`
on 2026-11-20 showed that, but in a throwaway reactor. Here the root's `versions-maven-plugin`
configuration sets `processDependencies` to `false`, the only setting under which `versions:set`
touches a plugin's dependencies, and the 3.11.2 release (`80bf92de`) changed only the root's version
that way. A dry run of `deploy.yml`'s version steps in a scratch clone confirmed it: after the root
`versions:set`, `products` still named `build-tools` `3.11.3-SNAPSHOT`. The release would have
deployed a `products-3.11.3` naming a `build-tools` that is never deployed, and left `master` naming
it too.

So the release rewrites the literal itself, with `.github/scripts/set-build-tools-version.sh`
(§2.3): to the release version right after the first `versions:set`, before anything is deployed,
and to the next `SNAPSHOT` after the last. The script fails, changing nothing, unless it finds the
dependency exactly once at the expected version, and checks its result. The same dry run, with the
script, gave `3.11.3` and then `3.12.0-SNAPSHOT`, matching the root at each stage.

### 2.3 The change

- **Re-version** the eight POMs at `3.12.0-SNAPSHOT` to `3.11.3-SNAPSHOT`, by hand, as `4e0aa3b3`
  did, not with `set-version.sh` (its `release:update-versions` also moves the independently
  released modules' parents and reformats every POM, `d5a80948`).
- **`build-tools/`**, a new root-level jar module, parent `mriss-parent`, no `<version>` of its own,
  listed in the root `<modules>` **before** `products`, so that the release's recursion deploys it
  first. It holds one resource, `mriss/checkstyle.xml`, and no Java. Its site files follow the
  `framework` module.
- **The ruleset**, `build-tools/src/main/resources/mriss/checkstyle.xml`, is Checkstyle 12.3.1's own
  `google_checks.xml` with exactly these changes, each marked by a comment naming `#116`:
  - `Indentation`: `basicOffset` 4, `braceAdjustment` 0, `caseIndent` 4, `throwsIndent` 8,
    `lineWrappingIndentation` 8, `arrayInitIndent` 4.
  - `LineLength`: `max` 120.
  - The checker's default `severity`: `error`.
  - Added: `NewlineAtEndOfFile` with `lineSeparator` `lf`, and a `RegexpMultiline` whose `format`
    is `\r` and whose message says the file has a CR line ending.
  - `AbbreviationAsWordInName`: `allowedAbbreviations` `IT`. The root POM's surefire and failsafe
    split tests by the `*IT` suffix, so an integration test class ends in two capitals. Found by
    DSH `#132`'s build, not in the first design.
  - Google's `SuppressionFilter` and `SuppressWarningsFilter` stay. The filter reads
    `org.checkstyle.google.suppressionfilter.config`, which `products` sets (below) to the module's
    optional `checkstyle-suppressions.xml`.
- **Root `pom.xml`**, `<properties>`: `checkstyle.plugin.version`, `checkstyle.version` and
  `spotbugs.plugin.version`, at §2.1's versions.
- **`products/pom.xml`**:
  - `pluginManagement`: `maven-checkstyle-plugin` with two dependencies, `checkstyle` at its
    property and `com.mriss:build-tools` at the literal `3.11.3-SNAPSHOT`, with a comment saying
    why the literal (§2.2). Configuration: `configLocation` `mriss/checkstyle.xml`,
    `includeTestSourceDirectory` true, `includeResources` and `includeTestResources` false (Java
    only: a product's resource roots can hold build output, found by DSH `#132`'s build),
    `consoleOutput` true, `failOnViolation` true,
    `violationSeverity` `error`, and the `propertyExpansion` that sets
    `org.checkstyle.google.suppressionfilter.config` to
    `${project.basedir}/checkstyle-suppressions.xml`. `spotbugs-maven-plugin` with `effort` `Max`,
    `threshold` `Medium`, `includeTests` false, `failOnError` true.
  - `plugins`: both plugins' `check` goals bound to `verify`.
  - A profile activated by `<file><exists>${basedir}/spotbugs-exclude.xml</exists></file>` that
    sets SpotBugs' `excludeFilterFile` to that file. Without the profile, a missing file would fail
    every module that has nothing to suppress.
  - `<reporting>`: the Checkstyle `checkstyle` report and the SpotBugs `spotbugs` report. A
    `<reporting>` plugin cannot declare dependencies; Maven applies the build section's
    dependencies of the same plugin to the report, which is what makes `mriss/checkstyle.xml`
    resolvable there. Verified in DSH `#132` (its AC002), not assumed. Fallback if it does not
    hold: the report's `configLocation` points at the file `check` writes,
    `${project.build.directory}/checkstyle-checker.xml`.
- **`.github/scripts/set-build-tools-version.sh`** `<pom> <from> <to>`, added after DSH `#132`'s
  review (§2.2): rewrites the `com.mriss:build-tools` dependency's version, refusing unless it
  appears exactly once at `<from>`. Its suite, `set-build-tools-version.test.sh`, also checks that
  the real `products/pom.xml` names `build-tools` at the root's version and round-trips; `build.yml`
  runs it on every push. `deploy.yml`'s release calls the script twice, as §2.2 says.
- **Site menus**: `build-tools` is listed under "Project Modules" in the root's, `framework`'s,
  `products`' and its own `site.xml`.

### 2.4 The release

No snapshot deploy: DSH `#132` validates against the `SNAPSHOT` installed locally, and its pull
request builds against the released 3.11.3. With this issue closed, milestone `3.11.3-SNAPSHOT` has
nothing open; it is renamed `3.11.3` and released with `deploy.yml`, `release_type: releases`,
after DSH `#132`'s local review. That release tags `mriss-parent-3.11.3` and moves `master` back to
`3.12.0-SNAPSHOT`. The released `products-3.11.3.pom` is checked to name `build-tools` `3.11.3`, and
`master`'s to name `3.12.0-SNAPSHOT`: §2.2's dry run, confirmed on the real release. Before the
dispatch, `build-tools`' site is generated locally: the release runs each module's `site-deploy`
after its artifact deploy, so a site that fails there would leave 3.11.3 partly published.

## 3. Acceptance criteria

- **AC001.** `mvn -B clean install` is green here, `checkstyle:check` and `spotbugs:check` passing or
  skipping on every module; the installed `build-tools-3.11.3-SNAPSHOT.jar` holds
  `mriss/checkstyle.xml`, and the installed `products-3.11.3-SNAPSHOT.pom` names `build-tools` at
  `3.11.3-SNAPSHOT`. (Task 2.)
- **AC002.** DSH builds green against `3.11.3-SNAPSHOT` with both checks enforced, and its site
  carries both reports. (Task 3.)
- **AC003.** After the release, `products-3.11.3.pom` names `build-tools` `3.11.3`, and `master`'s
  `products/pom.xml` names `3.12.0-SNAPSHOT`. (Task 4.)
- **AC004.** `set-build-tools-version.test.sh` passes; a dry run of `deploy.yml`'s version steps in
  a scratch clone leaves `products` naming `build-tools` at the release version, then at the next
  `SNAPSHOT`; and `mvn -B -N -f build-tools/pom.xml site` exits 0. (Task 2, step 2.)

## 4. Tasks

### Task 1: re-version

- [x] **Step 1:** the eight POMs at `3.12.0-SNAPSHOT` become `3.11.3-SNAPSHOT`, by hand.
  `git grep -n '3\.12\.0-SNAPSHOT' -- '*.xml'` returns nothing. Commit
  `build(#116): re-version master to 3.11.3-SNAPSHOT for the hotfix line`.

### Task 2: the change (AC001)

- [x] **Step 1:** §2.3's `build-tools` module, ruleset, properties and `products` configuration.
  `mvn -B clean install`. Expected as AC001. Commit
  `build(#116): ship the shared Checkstyle ruleset and enforce both analysers in products`.
- [x] **Step 2:** after DSH `#132`'s review: `set-build-tools-version.sh` and its suite, test first;
  `deploy.yml` and `build.yml` call them; the dry run and the `build-tools` site. Expected as AC004.
  Then `mvn -B clean install` again.

### Task 3: verified in DSH (AC002)

DSH's story `#132` builds against the installed `SNAPSHOT` and runs its gates. The results are
recorded in DSH's spec, §7.

### Task 4: the release (AC003)

On the owner's go, after DSH `#132`'s local review: §2.4.

## 5. Out of scope

- Rolling the checks out to any other product. Only DSH is on the current `products`.
- PMD, Error Prone, SonarQube, or any other analyser. The coverage gate.
- `.gitattributes` here, and Checkstyle in an IDE or a pre-commit hook.
- Running the checks on parent-poms itself beyond passing or skipping cleanly: it has no Java.

## 6. Results

- **Task 1.** `77212b31`: eight POMs, one line each; `git grep 3.12.0-SNAPSHOT -- '*.xml'` is empty.
- **Task 2.** `638a9873`, then two changes DSH `#132`'s build found, both in §2.3:
  `7d1d58ce` (Checkstyle reads Java only: `includeResources` and `includeTestResources` false, since a
  product's resource roots can hold build output) and `a4de8a37` (`IT` allowed in
  `AbbreviationAsWordInName`). `mvn -B clean install` exited 0; `products`, pom-packaged, passes
  Checkstyle with 0 files and SpotBugs with no classes. The installed jar holds `mriss/checkstyle.xml`
  byte for byte, and the installed `products-3.11.3-SNAPSHOT.pom` names `build-tools`
  `3.11.3-SNAPSHOT`. The checker severity is a fixed `error`, not a property, so no `-D` can lower it.
- **Task 2, step 2.** After DSH `#132`'s review, 2026-11-28. `88a1ae9e`: the script's suite failed
  all six cases before the script existed and passes all six after; `build.yml` runs it, and
  `check-run-interpolation.sh` still passes. Dry run of `deploy.yml`'s version steps in a scratch
  clone: after the root `versions:set`, `products` still named `build-tools` `3.11.3-SNAPSHOT`; the
  script moved it to `3.11.3`, and after the last `versions:set` to `3.12.0-SNAPSHOT`. `mvn -B clean
  install` exited 0. `mvn -B -N -f build-tools/pom.xml site` exited 0, and the snapshot staging
  step's own command (`-Ddeployment ... -Dscmpublish.skipDeploy=true site-deploy`) staged
  `snapshots/build-tools/index.html`, which `verify-staged-site` requires.
  A focused review of these fixes found nothing critical or important and five minor points, all
  taken: the suite's duplicate case now uses a second reference at another version, which only the
  count of every reference can reject (shown red with that count disabled), and a new case checks
  the error names zero references when there are none; the suite strips carriage returns before
  reading the root's version; the script reads with `perl -0777`; "every pull request" is "every
  push", since `build.yml` triggers on push. PR `#117`'s CI ran the suite green on Ubuntu.
- **Task 3.** DSH `#132` on 2026-11-27, against the installed `SNAPSHOT`: gates 1 and 3 exited 0, both
  analysers pass on all nine modules, and its site carries both reports, the Checkstyle report
  loading `mriss/checkstyle.xml` through the build section's dependency. Recorded in DSH's spec, §7.
- **Task 4.** Pending: after DSH `#132`'s local review, on the owner's go.

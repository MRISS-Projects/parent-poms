# Parent POMs Structure Project

![GitHub](https://img.shields.io/github/license/MRISS-Projects/parent-poms?color=blue&label=License) [![Deploy Status](https://github.com/MRISS-Projects/parent-poms/actions/workflows/deploy.yml/badge.svg)](https://github.com/MRISS-Projects/parent-poms/actions/workflows/deploy.yml)

## Version

3.11.3

## Build from Sources

```bash
# Unit tests only. This is the ordinary build, and the one the 95% coverage gate measures.
mvn -B clean install

# Unit tests, then integration tests.
mvn -B clean install -DintegrationTests
```

Integration tests are the classes named `*IT.java` or `*IntegrationTest.java`; by convention
they live in an `integration` package under `src/test/java`. They run only when
`-DintegrationTests` is passed, and on every staging build. Their coverage is collected
separately, in `target/jacoco-it.exec`, and is deliberately not counted toward the coverage
gate — that gate measures unit tests.

## Code Based Site

Snapshot: https://mriss-projects.github.io/parent-poms/snapshots

Release: https://mriss-projects.github.io/parent-poms/releases

## Release Notes

### Version 3.11.3

| # | Type | Summary | Assignee | Reporter | Updated |
| --- | ---- | ------- | -------- | -------- | ------- |
| [116](https://github.com/MRISS-Projects/parent-poms/issues/116) | task | Ship a shared Checkstyle ruleset and enforce Checkstyle and SpotBugs in products | null | mriss | 11/28/26 |

### Version 3.11.2

| # | Type | Summary | Assignee | Reporter | Updated |
| --- | ---- | ------- | -------- | -------- | ------- |
| [114](https://github.com/MRISS-Projects/parent-poms/issues/114) | task | Move products to Spring Boot 4.1.1 and drop what Boot 4 leaves dead | null | mriss | 10/28/26 |
| [115](https://github.com/MRISS-Projects/parent-poms/issues/115) | task | Move products to Spring Boot 4.1.1 and drop what Boot 4 leaves dead | null | mriss | 10/28/26 |
| [112](https://github.com/MRISS-Projects/parent-poms/issues/112) | task | Manage mockito-junit-jupiter at mockito-core's version | null | mriss | 10/21/26 |
| [113](https://github.com/MRISS-Projects/parent-poms/issues/113) | n/a | Manage mockito-junit-jupiter at mockito-core's version (#112) | null | mriss | 10/21/26 |

### Version 3.11.1

| # | Type | Summary | Assignee | Reporter | Updated |
| --- | ---- | ------- | -------- | -------- | ------- |
| [110](https://github.com/MRISS-Projects/parent-poms/issues/110) | enhancement | Filter classpath resources with `@…@` only, as spring-boot-starter-parent does | null | mriss | 10/20/26 |

### Version 3.11.0

| # | Type | Summary | Assignee | Reporter | Updated |
| --- | ---- | ------- | -------- | -------- | ------- |
| [98](https://github.com/MRISS-Projects/parent-poms/issues/98) | bug | release:perform fails the whole release on a transient GitHub Packages 500, with no retry | null | mriss | 10/4/26 |
| [106](https://github.com/MRISS-Projects/parent-poms/issues/106) | enhancement | project-staging.yml has no concurrency group, unlike project-release.yml and project-hotfix.yml | null | mriss | 10/3/26 |

### Version 3.10.0

| # | Type | Summary | Assignee | Reporter | Updated |
| --- | ---- | ------- | -------- | -------- | ------- |
| [89](https://github.com/MRISS-Projects/parent-poms/issues/89) | bug | Consumer sites link to their parent "Products" page with a relative URL that 404s | null | mriss | 10/2/26 |
| [104](https://github.com/MRISS-Projects/parent-poms/issues/104) | enhancement | project-staging.yml: a release_type input, so a consumer can deploy its snapshot site | null | mriss | 10/2/26 |
| [74](https://github.com/MRISS-Projects/parent-poms/issues/74) | task | Reshape src/site/markdown/index.md - it is two lines and says almost nothing | null | mriss | 10/2/26 |
| [88](https://github.com/MRISS-Projects/parent-poms/issues/88) | enhancement | Fail staging/release site publication when a module's staged site has no index.html | null | mriss | 10/1/26 |
| [81](https://github.com/MRISS-Projects/parent-poms/issues/81) | task | Harden project-release.yml: dispatch inputs interpolated into run: bodies in 12 more steps | null | mriss | 10/1/26 |
| [86](https://github.com/MRISS-Projects/parent-poms/issues/86) | task | Bump maven-changes-plugin to 2.12.10 so the README lists unlabelled issues | null | mriss | 10/1/26 |

### Version 3.9.2

| # | Type | Summary | Assignee | Reporter | Updated |
| --- | ---- | ------- | -------- | -------- | ------- |
| [96](https://github.com/MRISS-Projects/parent-poms/issues/96) | bug | Release site publishes no coverage badge, so the released README shows a broken image | null | mriss | 9/29/26 |
| [95](https://github.com/MRISS-Projects/parent-poms/issues/95) | bug | Release site's test and coverage reports are empty because the site is built without test output | null | mriss | 9/29/26 |

### Version 3.9.1

| # | Type | Summary | Assignee | Reporter | Updated |
| --- | ---- | ------- | -------- | -------- | ------- |
| [93](https://github.com/MRISS-Projects/parent-poms/issues/93) | bug | README placeholder guard rejects release notes whose issue titles contain a literal property reference | null | mriss | 9/29/26 |

### Version 3.9.0

| # | Type | Summary | Assignee | Reporter | Updated |
| --- | ---- | ------- | -------- | -------- | ------- |
| [70](https://github.com/MRISS-Projects/parent-poms/issues/70) | task | Convert the remaining APT site pages to Markdown | null | mriss | 9/27/26 |
| [71](https://github.com/MRISS-Projects/parent-poms/issues/71) | task | commit-readme-md runs three times per staging run, and one commit contains an unresolved 20261128-133101 | null | mriss | 9/27/26 |
| [69](https://github.com/MRISS-Projects/parent-poms/issues/69) | task | project-release.yml sets the hotfix version on the root POM only | null | mriss | 9/27/26 |
| [65](https://github.com/MRISS-Projects/parent-poms/issues/65) | task | Merge release tag back into DEVELOP after project-release.yml / project-hotfix.yml | null | mriss | 9/27/26 |
| [59](https://github.com/MRISS-Projects/parent-poms/issues/59) | task | Update Maven pinned version from 3.9.9 to 3.9.16 in documentation and GitHub Actions | null | mriss | 9/26/26 |
| [78](https://github.com/MRISS-Projects/parent-poms/issues/78) | task | project-staging.yml hardcodes one consumer's service containers and Mongo user creation | null | mriss | 9/26/26 |
| [72](https://github.com/MRISS-Projects/parent-poms/issues/72) | task | No way to rehearse project-release.yml / project-hotfix.yml without performing a real release | null | mriss | 9/23/26 |
| [76](https://github.com/MRISS-Projects/parent-poms/issues/76) | task | Consumer projects cannot supply build-time Maven properties to the reusable release, hotfix and staging workflows | null | mriss | 9/23/26 |
| [67](https://github.com/MRISS-Projects/parent-poms/issues/67) | task | Activate failsafe behind a -DintegrationTests profile | null | mriss | 9/21/26 |

### Version 3.8.0

| # | Type | Summary | Assignee | Reporter | Updated |
| --- | ---- | ------- | -------- | -------- | ------- |
| [68](https://github.com/MRISS-Projects/parent-poms/issues/68) | task | README regeneration is unreachable from any consuming project | null | mriss | 9/27/26 |
| [13](https://github.com/MRISS-Projects/parent-poms/issues/13) | bug | Image links don't work at .md files in maven generated site | mriss | mriss | 9/19/26 |
| [57](https://github.com/MRISS-Projects/parent-poms/issues/57) | task | Update documentation: replace Maven 3.3.9 with 3.9.9 and standardise Java version to 17 | null | mriss | 9/18/26 |
| [58](https://github.com/MRISS-Projects/parent-poms/issues/58) | task | Pin Maven 3.9.9 in all GitHub Actions workflows that invoke Maven | null | mriss | 9/18/26 |
| [55](https://github.com/MRISS-Projects/parent-poms/issues/55) | task | Convert jenkins files for every stage of deployment | mriss | mriss | 9/15/26 |
| [56](https://github.com/MRISS-Projects/parent-poms/issues/56) | enhancement | Unify/reorganize deployment profiles | mriss | mriss | 5/22/26 |
| [54](https://github.com/MRISS-Projects/parent-poms/issues/54) | enhancement | Improve versions of frameworks like spring and spring boot. Add more configuration to be generic, getting insights from DSH project | mriss | mriss | 5/22/26 |
| [14](https://github.com/MRISS-Projects/parent-poms/issues/14) | bug | Markdown tables are not accepted by maven pdf plugin | mriss | mriss | 5/22/26 |

### Version 3.7.1

| # | Type | Summary | Assignee | Reporter | Updated |
| --- | ---- | ------- | -------- | -------- | ------- |
| [53](https://github.com/MRISS-Projects/parent-poms/issues/53) | bug | Changes plugin is not correct at maven generated site | null | mriss | 4/5/26 |
| [52](https://github.com/MRISS-Projects/parent-poms/issues/52) | bug | Release site is not generating modules section at final deployed site | null | mriss | 4/4/26 |

### Version 3.7.0

| # | Type | Summary | Assignee | Reporter | Updated |
| --- | ---- | ------- | -------- | -------- | ------- |
| [29](https://github.com/MRISS-Projects/parent-poms/issues/29) | task | Update jenkins server name | mriss | mriss | 9/27/26 |
| [43](https://github.com/MRISS-Projects/parent-poms/issues/43) | task | Upgrade maven-changes-plugin to 2.12.7 | null | mriss | 4/1/26 |
| [28](https://github.com/MRISS-Projects/parent-poms/issues/28) | enhancement | Upgrade junit to 4.13.1 to fix vulnerability issues. | mriss | mriss | 3/25/26 |

### Version 3.6.3

| # | Type | Summary | Assignee | Reporter | Updated |
| --- | ---- | ------- | -------- | -------- | ------- |
| [25](https://github.com/MRISS-Projects/parent-poms/issues/25) | bug | New PDF generation for README.md was not creating right folder structure | mriss | mriss | 10/7/20 |

### Version 3.6.2

| # | Type | Summary | Assignee | Reporter | Updated |
| --- | ---- | ------- | -------- | -------- | ------- |
| [24](https://github.com/MRISS-Projects/parent-poms/issues/24) | task | Replace pdf generation configuration for README.md | mriss | mriss | 10/7/20 |

### Version 3.6.1

| # | Type | Summary | Assignee | Reporter | Updated |
| --- | ---- | ------- | -------- | -------- | ------- |
| [23](https://github.com/MRISS-Projects/parent-poms/issues/23) | task | Upgrade infrastructure to new maven changes plugin | mriss | mriss | 10/4/20 |

### Version 3.6.0

| # | Type | Summary | Assignee | Reporter | Updated |
| --- | ---- | ------- | -------- | -------- | ------- |
| [22](https://github.com/MRISS-Projects/parent-poms/issues/22) | enhancement | Add global spring boot starter dependency | mriss | mriss | 10/1/20 |
| [21](https://github.com/MRISS-Projects/parent-poms/issues/21) | enhancement | Add maven appengine configuration | mriss | mriss | 10/1/20 |
| [20](https://github.com/MRISS-Projects/parent-poms/issues/20) | enhancement | Add spring boot maven plugin configuration | mriss | mriss | 10/1/20 |
| [19](https://github.com/MRISS-Projects/parent-poms/issues/19) | enhancement | Add new jacoco plugin version. | mriss | mriss | 10/1/20 |

### Version 3.5.0

| # | Type | Summary | Assignee | Reporter | Updated |
| --- | ---- | ------- | -------- | -------- | ------- |
| [18](https://github.com/MRISS-Projects/parent-poms/issues/18) | wontfix | Implement pom parent update for snapshots at release of parent poms. | mriss | mriss | 9/21/20 |
| [17](https://github.com/MRISS-Projects/parent-poms/issues/17) | task | Check all [skip jenkins] push message at pom.xml files and jenkins scripts | mriss | mriss | 9/21/20 |
| [16](https://github.com/MRISS-Projects/parent-poms/issues/16) | task | Make project snapshot oriented by github webhook. | mriss | mriss | 9/21/20 |
| [15](https://github.com/MRISS-Projects/parent-poms/issues/15) | task | Configure https for jenkins server. | mriss | mriss | 9/20/20 |

### Version 3.4.0

| # | Type | Summary | Assignee | Reporter | Updated |
| --- | ---- | ------- | -------- | -------- | ------- |
| [12](https://github.com/MRISS-Projects/parent-poms/issues/12) | task | Jenkins view for ciManagement needs to be static for product parent. | mriss | mriss | 9/20/20 |
| [11](https://github.com/MRISS-Projects/parent-poms/issues/11) | task | Implement specific configurations for product deployment | mriss | mriss | 9/20/20 |

### Version 3.3.1

| # | Type | Summary | Assignee | Reporter | Updated |
| --- | ---- | ------- | -------- | -------- | ------- |
| [10](https://github.com/MRISS-Projects/parent-poms/issues/10) | task | Change jenkins server address | mriss | mriss | 9/14/20 |

### Version 3.3.0

| # | Type | Summary | Assignee | Reporter | Updated |
| --- | ---- | ------- | -------- | -------- | ------- |
| [9](https://github.com/MRISS-Projects/parent-poms/issues/9) | task | Change pipeline jenkins file to start a new snapshot right after a release. | mriss | mriss | 9/12/20 |

### Version 3.2.0

| # | Type | Summary | Assignee | Reporter | Updated |
| --- | ---- | ------- | -------- | -------- | ------- |
| [5](https://github.com/MRISS-Projects/parent-poms/issues/5) | task | Source code browsing | mriss | mriss | 9/12/20 |
| [8](https://github.com/MRISS-Projects/parent-poms/issues/8) | task | Set releases history page pointing to the milestones | mriss | mriss | 9/12/20 |

### Version 3.1.2

| # | Type | Summary | Assignee | Reporter | Updated |
| --- | ---- | ------- | -------- | -------- | ------- |
| [7](https://github.com/MRISS-Projects/parent-poms/issues/7) | bug | Version is still null at commit message when doing the release | mriss | mriss | 9/12/20 |

### Version 3.1.1

| # | Type | Summary | Assignee | Reporter | Updated |
| --- | ---- | ------- | -------- | -------- | ------- |
| [6](https://github.com/MRISS-Projects/parent-poms/issues/6) | bug | Version in commit is null | mriss | mriss | 9/12/20 |

### Version 3.0.0

| # | Type | Summary | Assignee | Reporter | Updated |
| --- | ---- | ------- | -------- | -------- | ------- |
| [2](https://github.com/MRISS-Projects/parent-poms/issues/2) | task | First release | mriss | mriss | 9/12/20 |
| [3](https://github.com/MRISS-Projects/parent-poms/issues/3) | task | Configure Jenkins at Google Cloud | mriss | mriss | 9/8/20 |
| [1](https://github.com/MRISS-Projects/parent-poms/issues/1) | task | Initialize standard structure. | mriss | mriss | 9/7/20 |


# Changelog

All notable changes to this project are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and the project uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added
- Nix flake: package with a `material-morph-shell` wrapper (runtime tools on
  `PATH`, Roboto Flex and Roboto Mono via fontconfig), `nix run`, dev shell,
  formatter and checks (build, qmllint, qmlformat, nixfmt).
- Static Idle island (340 × 40, 10 px from the top) on every monitor; clicks
  outside the island pass through.

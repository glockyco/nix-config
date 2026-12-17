# codex-desktop Specification

## Purpose

Make OpenAI Codex available as a desktop app on the MacBook Pro without requiring a terminal installation.

## Requirements

### Requirement: Desktop-only Codex installation

The MacBook Pro configuration SHALL install OpenAI Codex in Applications without installing the standalone Codex CLI or configuring automatic startup.

#### Scenario: Activate on a Mac without Codex

- **WHEN** activation succeeds on the MacBook Pro with neither Codex interface installed
- **THEN** `/Applications/Codex.app` opens as a desktop app
- **AND** the shell has no standalone `codex` command
- **AND** the configuration adds no Codex Dock shortcut or login item

# Design

## Context

The Darwin desktop module generates Homebrew casks from each host's application records.

## Goals / Non-Goals

Use the existing inventory without adding a setup script or managing Codex data.

## Decisions

Choose `codex-app` because its Homebrew artifact is `Codex.app`. The Nix `codex` package provides the terminal interface instead. A manual download would bypass the inventory.

## Risks / Trade-offs

Homebrew resolves the cask at activation time. Check the installed bundle and launch it after activation because the Nix build alone cannot verify the download.

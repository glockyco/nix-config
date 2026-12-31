{ pkgs }:
# Ordinary tools share the host's overlay-extended package set. OMP and its
# runtime plugin remain installer/plugin-manager owned.
with pkgs;
[
  git
  git-lfs
  delta
  gh
  ghq
  uv
  bun-bin
  openspec
  plannotator
  bitwarden-cli
  markdown-oxide
  nixd
  pyright
  svelte-language-server
  typescript-language-server
  fzf
  zoxide
  ripgrep
  fd
  bat
  eza
  starship
  typst
  tinymist
  texliveFull
  texlab
  poppler-utils
  # Agents and scripts use these for pictures, tables and data files in every project.
  (python3.withPackages (ps: [
    ps.numpy
    ps.pillow
    ps.pygments
    ps.pyyaml
  ]))
  aspell
  aspellDicts.en
  chezmoi
]

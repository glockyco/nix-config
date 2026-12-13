## 1. Configuration

- [x] 1.1 Remove `herdr` from `modules/shared/user-packages.nix` and its mention in the file's comment.
- [x] 1.2 Remove `herdr` from the overlay in `flake-modules/packages.nix`.
- [x] 1.3 Remove the `llm-agents` input from `flake.nix` and update `flake.lock`.

## 2. Checks

- [x] 2.1 Run the README checks for the Mac.

## 3. Mac

- [ ] 3.1 After approved activation, confirm `herdr` is no longer on the Mac's PATH.
- [ ] 3.2 Remove Herdr's OMP extension from `~/.omp/agent/extensions` and the folder `~/.config/herdr`, and confirm a fresh OMP session in Tern starts without it.

## Decisions

Read `PathEnvironmentVariable` from the saved launchd user plist, not the environment of the running launchd session. The saved value can already be correct before a reboot. If it is missing, unreadable or different, keep using Apple's supported write command. Give it 30 seconds to finish and one more second after termination before forcing it to exit. Report a failed write and stop activation instead of continuing with an unknown saved value.

Source the installer-owned environment in Darwin `.zshenv` only, with a file-existence guard. Zsh reads `.zshenv` for both interactive and non-interactive shells. Chezmoi does not manage or create the Unity environment file.

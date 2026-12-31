# Mac backup

`mac-backup` saves the Mac to an encrypted restic repository in the private Google Drive. A [user agent](../../modules/roles/darwin/desktop/mac-backup.nix) starts it every hour. It backs up each set once a day, only on power and on wifi, and stops a running upload when either goes away. It uploads at most 500 KiB/s, so that other uploads still get through. The next run continues where it stopped. Once every set is saved for the day, it removes old versions and keeps 14 daily, 8 weekly and 12 monthly ones of each set.

| Set         | Contents                                                                                      |
| ----------- | --------------------------------------------------------------------------------------------- |
| `teralizer` | An export of Teralizer's database from the Docker volume `teralizer_postgres-data`            |
| `crossover` | Saves, settings, mods and recordings of the games in the CrossOver bottles, without the games |
| `home`      | `.omp`, `.codex`, `.config`, Documents and Pictures                                           |
| `projects`  | `~/src`, without dependencies, caches and game files that can be created or downloaded again  |

The [include and exclude files](../../packages/mac-backup/sets/) decide what each set contains. The backup doesn't replace Time Machine, because it can't restore macOS or the applications.

A notification appears once a day while a set has had no backup for three days. It gives the reason. Read `~/Library/Logs/mac-backup.log` for the details. `mac-backup run --dry-run` checks the whole job without uploading anything.

## Permission

The job needs to read Documents, Pictures and the photo library. Add `/bin/bash` in System Settings under Privacy & Security, Full Disk Access. In the file dialog, press Command-Shift-G to enter the path.

## Renew the sign-in

When the notification says that the Google Drive sign-in has expired, run this in a terminal and accept the default answers. The browser opens for the sign-in to the account that holds the backup.

```sh
mac-backup sign-in
```

The rclone remote `jaichbergw` signs in through its own Google app, which belongs to the account that holds the backup. In the Google Cloud console, the app must have the publishing status "In production". While the status is "Testing", Google ends every sign-in after 7 days. After changing the status, renew the sign-in once.

Google requires links to a home page and a privacy policy for this status. The app uses this guide and the section below.

## Privacy

The Google app is for private use by the owner of this repository. It reads and writes files only in the Google Drive of the account that signs in, through rclone on that person's own computer. The sign-in is stored on that computer. The app has no server, and its owner receives no data from it.

## Restore

`mac-backup restic` runs any [restic command](https://restic.readthedocs.io/en/stable/050_restore.html) on the repository. Restore into an empty folder and copy what you need from there:

```sh
mac-backup restic snapshots --group-by tags
mac-backup restic find --tag projects 'notes.md'
mac-backup restic restore latest --tag home --include '/Documents/Taxes' --target ~/Restored
```

Paths inside a snapshot start at the home folder, so Documents is `/Documents`. An `--include` path for the projects set starts with `/src`.

On a new Mac, restic and rclone are enough. Set up an rclone remote for the same Google account, then open the repository `Backups/macbook-pro-restic` with the password from the entry "Mac backup (restic)" in the private Bitwarden vault:

```sh
restic -r rclone:<remote>:Backups/macbook-pro-restic snapshots
```

To let the job run there, name the remote `jaichbergw` and store the password in the login keychain. The command asks for it:

```sh
security add-generic-password -a "$USER" -s mac-backup-restic -w
```

## Teralizer's database

The job never starts Colima. It exports the databases when the container is running and otherwise keeps the last export in `~/Library/Application Support/mac-backup/teralizer`. It reads each new export to the end before it replaces the old one. To export right away, start Colima and the database, then run:

```sh
mac-backup export-teralizer
```

The Mac's own PostgreSQL holds the same databases, so it has no set of its own.

To restore, load `globals.sql` with `psql`, create each database and load its file with `pg_restore --dbname=<database> <database>.dump`.

# Notes for NearlyFreeSpeech setup

## Setup

The part where you plug in all the wires and pray.

- Create a site

- Create an SQL

- Add an `.env` file (for Evan this is `athemath.env`)

- Install `uv` (struggle bus)

- Create a bare repository `~/atheweb.git`

- Copy or symlink `postreceive.sh` as a post-receive hook for that Git repository.

- Make sure permissions work in `public` and `protected`:
  - `chgrp` and `chmod g+s` all of `static/`, `/media`, and the repository
  - Write a simple `.htaccess` that says `Require all granted` for `/home/public`

- Create a daemon using `gunicorn.sh`

- Set up proxies for `static/` and `media/`

- Apparently you have to install time zones manually,
  [as described here](https://members.nearlyfreespeech.net/forums/viewtopic.php?t=11631).

  `mysql -h $HOST -u venhance -p mysql <timezones.sql`

  Then `flush tables;` to actually get it live.

## Gotcha: OpenSSL

FreeBSD might pick up an ancient version of OpenSSL (like 1.x)
which will cause `cryptography` build with `maturin` to fail.
That's why we have `export OPENSSL_DIR=/usr` above.

## Gotcha: nh3 and other Rust extensions

`nh3` (pulled in by `django-markdownfield`) publishes wheels for Linux, macOS and
Windows only, so on FreeBSD `uv sync` always compiles it from source with cargo.
Cargo defaults to one build job per core, and several of the crates in that tree
(`icu_properties_data`, `syn`) are memory-hungry, so the parallel `rustc` processes
blow past the jail's per-process memory cap and get SIGKILLed:

```text
error: could not compile `syn` (lib)
  process didn't exit successfully: `rustc ...` (signal: 9, SIGKILL: kill)
```

That's why we have `export CARGO_BUILD_JOBS=1` above. The build takes a few minutes
but normally only happens once per `nh3` version: uv caches the wheel it produces, so
later deploys reuse it (until uv or the OS is upgraded, see below).
If a deploy fails this way after a dependency bump, run
`CARGO_BUILD_JOBS=1 uv sync --all-extras --no-dev -v`
by hand as the `atheweb` user to warm the cache, then re-run the hook.
Don't `uv cache clean`; it throws away the built wheels.

## Gotcha: NFSN upgrades Python or uv

Both `python3.14` and `uv` live in `/usr/local/bin`, so NFSN can upgrade them under us:

- A new Python patch version makes `uv sync` recreate `.venv`, which can fail with
  `failed to remove directory ... Directory not empty`, probably because the daemon
  is still using it.
- A new uv version may change its cache format and ignore every wheel it built before.
  Recompiling everything took 18 minutes in December 2026.

So keep copies of the compiled wheels in `~/wheels`, outside uv's cache, by running
`./backup-wheels.sh` after a deploy that compiled something.

To recover, stop the `django` daemon in the NFSN web interface, then:

```bash
cd /home/protected/atheweb
./restore-wheels.sh # moves .venv to .venv.old and makes a new one
./postreceive.sh
```

The last line of `postreceive.sh` may complain that the daemon is stopped; that's fine.
Start the daemon again (a HUP is not enough, since the gunicorn master would keep
running the old Python), check the site, and delete `.venv.old`.

Anything missing from `~/wheels`, or older there than in `uv.lock`, gets compiled by
`postreceive.sh` as usual.

This does not help when NFSN upgrades the OS. Wheels are tagged with the exact FreeBSD
version, such as `freebsd_15_2_nfsn_p2`, and uv ignores any whose tag does not match the
current system. Even a patch-level bump probably means recompiling everything, so run
`./backup-wheels.sh` again afterwards. If `restore-wheels.sh` fails because no saved
wheel matches, `.venv` has already been replaced, so just run `./postreceive.sh`.

## Gotchas: permission issues on protected/

- On NFS, the main user `atheweb` and the more restricted `web` user (daemon)
  will often fight for ownership of the `.venv` directory.
- My strategy right now is to have only the `atheweb` user
  do any `uv` operations.
- Thus, web scripts will always run `uv run --no-sync`
  to avoid writing to the virtualenv.

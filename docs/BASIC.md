# Basic operations from local device

- `git pull` and `git push` sync code to and from the public GitHub
  - The public GitHub is for collaboration and hosting the source code.
    It is not directly connected to the production server.
- `git push production main` pushes code from your device to the live server.
  When this happens, a post-receive hook reloads the web server.
  - This should be used for routine updates.
  - `./deploy.sh` can do this too and run some automatic checks,
    but it assumes you're using a Linux machine.
- If you need to log into the machine directly,
  `ssh username@ssh.nyc1.nearlyfreespeech.net`.
  - This is not for routine updates, instead for big changes or if things go wrong
    and you need to diagnose.

![figure.svg](figure.svg)

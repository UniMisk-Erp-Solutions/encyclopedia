# Change: Version control with Git and GitHub

## Purpose

Keep a history of the project and a copy of it at
<https://github.com/UniMisk-Erp-Solutions/encyclopedia>.

## What is committed

The source code, platform folders, tests and documents. Build output, caches,
`android/local.properties` and signing keys are excluded by the `.gitignore`
files that Flutter created.

## Implementation steps

1. `git init -b main` in the `nal_sarovar_kiosk` folder.
2. `git remote add origin <repository address>`.
3. Commit, then `git push -u origin main`.

## Later changes

```powershell
git add -A
```

```powershell
git commit -m "Describe the change"
```

```powershell
git push
```

Never commit passwords, SSH keys or signing keys. A public repository can be read
by anyone.

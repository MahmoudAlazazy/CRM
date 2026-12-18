# Shorebird code push

Shorebird ships Dart-only fixes to an app already on a device, without a store
review. A **release** is the baseline you upload to the store; a **patch** is a
Dart change pushed on top of that release.

What a patch can carry: Dart code and (on Flutter 3.50.2 and newer, Android and
iOS) changed Flutter assets. What it cannot carry: native code, new font
families, launcher icons, splash screens, or a different Flutter version. Those
need a new release and a store upload.

## 1. Install and sign in (once, on the build machine)

PowerShell, in order:

```powershell
Set-ExecutionPolicy RemoteSigned -scope CurrentUser
```

```powershell
irm https://shorebird.dev/install.ps1 | iex
```

Close the terminal and open a new PowerShell window, then:

```powershell
shorebird --version
```

```powershell
shorebird login
```

`shorebird login` opens the browser; sign in with Google or Microsoft. There is
no email-and-password sign-in, and the account keeps the method it first used.

```powershell
shorebird doctor
```

## 2. Initialise this project (once)

From the repository root, where `pubspec.yaml` lives:

```powershell
shorebird init
```

It creates the app on Shorebird, writes the real `app_id` into
`shorebird.yaml` (already committed here with a placeholder), and adds that
file to `pubspec.yaml` assets (already declared). Commit what it writes.

## 3. Make a release

```powershell
shorebird release android
```

This builds the app and uploads the Dart artifacts as the patch baseline. Then
upload the generated `.aab` (`build/app/outputs/bundle/release/`) to Play as
usual. **Only builds made by `shorebird release` can receive patches** — a
`flutter build` upload cannot.

To preview on a device without the store:

```powershell
shorebird preview
```

## 4. Push a patch

Change Dart only, then:

```powershell
shorebird patch android
```

The patch is built with the same Flutter revision and build flags as the
release. Devices pick it up on the next launch.

Check what is out there:

```powershell
shorebird releases list
```

```powershell
shorebird patches list
```

## What this repository already does

- `android/app/src/main/AndroidManifest.xml` declares `INTERNET`, so the app can
  reach Shorebird on launch.
- `pubspec.yaml` lists `shorebird.yaml` as an asset.
- `shorebird.yaml` is committed with a placeholder `app_id`.

## What needs the account owner

`shorebird login`, `shorebird init` (it creates the app and the real `app_id`)
and every `release`/`patch` upload run against the Shorebird account. Nothing in
this repository can do those without that sign-in.

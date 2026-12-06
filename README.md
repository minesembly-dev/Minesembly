# Minesembly

Minecraft launcher written in x64 MASM (Win32/GDI).

idea:horizon | dev:khangchamcomchamacong(tiktok)

Not affiliated with Mojang AB or Minecraft.

## Features
- Profiles: Assembly, Java, Fabric (3rd party)
- Online: Microsoft sign-in, missing game files (version 26.3, libraries, assets, Fabric loader) are downloaded from Mojang/Fabric servers into `%APPDATA%\.minecraft`
- Offline: runs only if `%APPDATA%\.minecraft` already has `assets`, `libraries` and `versions\26.3`

## Build
Open "x64 Native Tools Command Prompt for VS", then run `build.bat`.
Run `Minesembly.exe` from its own folder together with `launch.ps1` and `ms_login.ps1`.

## Microsoft sign-in
Register an Azure app (public client, "Mobile and desktop", device code flow enabled), then put its client id in `client_id.txt` or the `MINESEMBLY_CLIENT_ID` environment variable. Tokens are stored only in the local `session.ini`.

## Settings
Optional `settings.json`: `{"java":"C:\\path\\java.exe","ram":"4G","jvm":["-XX:+UseG1GC"]}`

## License
MIT

## Microsoft sign-in in builds from source
Building from source yourself gives a build with no Microsoft sign-in (Offline mode still works with game files already in `.minecraft`). Only the official release artifact, built by this repo's own CI with a private `MINESEMBLY_CLIENT_ID` secret, has sign-in enabled. To enable it in your own build, register your own Azure app (see the earlier instructions in this chat / Mojang's `aka.ms/mce-reviewappid`) and put its client id in `client_id.txt` next to the scripts.

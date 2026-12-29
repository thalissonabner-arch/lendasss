# Street Legends — Android Cloud Build (Alpha 0.1)

This is a Godot 4.4.1 Android prototype prepared for a cloud build. It is designed so the project can be uploaded to GitHub from an Android phone and compiled by GitHub Actions. No PC is needed for the upload/build workflow, but a GitHub account and internet access are required.

## Included in Alpha 0.1
- 3D R34-inspired placeholder car made from primitive meshes (not an official Nissan model).
- Basic rigid-body driving physics.
- Third-person follow camera.
- Procedural test loop, ground, guardrails and low-poly roadside trees.
- Touch accelerator, brake, left/right steering buttons.
- Switchable virtual steering pad.
- Speed, RPM and gear HUD.
- Editor keyboard fallback is not included in this Godot version; intended for Android touch testing.

## Build the APK using only your phone
1. Download and extract this ZIP on your Android phone.
2. Open https://github.com in your browser and create/sign in to a GitHub account.
3. Create a new repository named `street-legends`.
4. Upload the **contents** of this folder (not the outer folder) to the repository. Make sure `.github/workflows/android-apk.yml` is included. GitHub's website may hide dot-folders in some mobile file pickers; if so, use GitHub's web upload or create the workflow file separately.
5. Open the repository's **Actions** tab.
6. Select **Build Street Legends Android APK** and tap **Run workflow**. A push to `main` also starts a build.
7. Wait for the workflow to finish. Open the completed run, scroll to **Artifacts**, and download `StreetLegends-Android-Alpha01`.
8. Extract the downloaded artifact ZIP; it contains `StreetLegends-Android-debug.apk`. Tap it to install. Android may ask permission to install unknown apps for your browser/files app.

## Important
- This is a debug/test APK, not a Play Store release.
- The cloud workflow has been provided but not executed from this chat. If the GitHub build fails, send me the error log or a screenshot and I can adjust the project.
- Android export depends on matching Godot export templates, Java 17 and Android SDK setup. The workflow installs/configures these tools in its runner.
- The prototype is a first driving foundation. It does not yet include real Skyline assets, licensed car audio, detailed engine simulation, campaign, license tests, rally, drag, or multiplayer.
- No real car brand/model assets or recordings are bundled. The prototype vehicle is an original placeholder inspired by the proportions of a Japanese sports coupe.

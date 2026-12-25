# OfTech Driving – இனியன்

This repository is configured for a GitHub Actions cloud build of a **debug Android APK**. The build is intended to run on GitHub's server; you do not need to install Godot or Android Studio locally.

## 1. Create the GitHub repository
1. Download and extract this ZIP.
2. Visit https://github.com/new and sign in.
3. Repository name: `oftech-driving`.
4. Choose Public or Private, then click **Create repository**.

## 2. Upload the project files
1. In the new repository, choose **Add file → Upload files**.
2. Upload the CONTENTS of the extracted folder, not the ZIP file itself.
3. Make sure the hidden `.github` folder is included. It contains `workflows/build-apk.yml`.
4. Confirm the repository root contains `project.godot`, `export_presets.cfg`, `assets/`, `scenes/`, `scripts/`, and `.github/workflows/build-apk.yml`.
5. Click **Commit changes**.

## 3. Start the APK build
1. Open the repository's **Actions** tab.
2. If GitHub asks to enable workflows, approve it.
3. Select **Build OfTech Driving APK** from the workflow list on the left.
4. Click **Run workflow**, keep branch `main`, and click the green **Run workflow** button.
5. Wait until the run completes. A green check means success; a red cross means failure.

A commit pushed to `main` also starts a build automatically.

## 4. Download the APK
1. Open the successful workflow run.
2. Scroll to **Artifacts**.
3. Download **OfTech-Driving-APK**.
4. Extract the downloaded artifact ZIP; it contains `OfTechDriving.apk`.
5. Copy the APK to your Android phone and install it. If Android blocks it, allow installation from the app used to open the APK.

## If the build fails
Open the failed run, select the failed **Export Android APK** job, and inspect the first red error. A failed workflow does not create an APK. Share that error text or a screenshot to troubleshoot it.

## Current project scope and limitations
This is an early 3D prototype, not a finished simulator. It contains a sample straight road, basic placeholder car/bus models, simple touch controls, the supplied full photo on the start screen and a roadside welcome banner, and a face crop on roadside banners. It does **not** yet contain a geographically accurate Trichy–Thanjavur/Kumbakonam route, realistic traffic, full vehicle physics, or polished production-quality controls. Those features need further development and testing.

The workflow creates a debug/test APK, not a Play Store release package.

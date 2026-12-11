# Publishing the iPhone and iPad app

The same Flutter app as the Android one, built for iOS and uploaded to Apple
through App Store Connect. The build has to happen on a Mac; everything that
could be prepared without one is already in the repo (11 Dec 2026), so the Mac
side is a pull, one click in Xcode the first time, and one command.

**The iOS app has not been run yet.** Nobody had a Mac when this was set up, so
the first build is also the first test. Put it on a real iPhone through
TestFlight (step 4) before sending it for review.

## What is already set up

| What | Where | Note |
| --- | --- | --- |
| Bundle ID `com.mannarubber.stockmaster` | `mobile/ios/Runner.xcodeproj/project.pbxproj` | The same as the Android application ID. **Permanent once the first build is uploaded** - to change it, change the three `PRODUCT_BUNDLE_IDENTIFIER = com.mannarubber.stockmaster;` lines before then. |
| Name under the icon: `CMMS` | `CFBundleDisplayName` in `mobile/ios/Runner/Info.plist` | The name on the store listing is separate and is typed into App Store Connect. |
| Version and build number | `version:` in `mobile/pubspec.yaml` | `1.1.0+11` is version 1.1.0, build 11. Apple refuses a build number it has already seen. |
| Minimum iOS 15.0 | `project.pbxproj` | The Firebase plugins will not build for anything older. |
| App icon | `mobile/ios/Runner/Assets.xcassets/AppIcon.appiconset` | The Manna Group logo on white, as on Android. No transparency - Apple refuses an icon that has any. |
| Launch screen | `LaunchScreen.storyboard`, `LaunchImage.imageset` | Orange with the white CMMS mark, as on Android. |
| Permission wording | `Info.plist` | Camera, photo library, location while in use, local network. Apple's reviewer reads these. |
| Export compliance | `ITSAppUsesNonExemptEncryption` = false in `Info.plist` | The app only uses the https built into iOS, so the encryption question is answered for good. |
| Privacy manifest | `mobile/ios/Runner/PrivacyInfo.xcprivacy` | Must agree with the App Privacy answers below. |
| No in-app updater on iOS | `UpdateService.storeManaged` | The App Store updates the app. The `update/version.json` check and the **Check for Updates** button are Android only. |
| Build command | `mobile/tool/build_ipa.sh` | See step 3. |

Plugins come in through Swift Package Manager, which Flutter now uses by
default, so there is no `Podfile` and no `pod install`.

## 1. Apple's side, once

These need the company's Apple Developer account and cannot be done from the
repo.

1. **Apple Developer Program** membership for the company (paid, yearly). The
   person building needs to be on the team with the *App Manager* or *Admin*
   role.
2. **Decide how the app is distributed**, before creating it. Apple's reviewers
   regularly turn down an app that only one company's staff can sign in to when
   it is submitted to the public App Store (review guideline 3.2), and point to
   **Custom Apps**: the app is private to the company and handed out through
   Apple Business Manager. It is built, uploaded and reviewed exactly the same
   way; the difference is one choice under *Pricing and Availability → App
   Distribution Methods* in App Store Connect, and the company needs an Apple
   Business Manager account to receive it. Changing this after the app record
   exists is awkward, so settle it first.
3. **Create the app** in [App Store Connect](https://appstoreconnect.apple.com)
   → *Apps* → **+** → *New App*: platform iOS, bundle ID
   `com.mannarubber.stockmaster`, a SKU of your choosing, and the store name.
   `CMMS` alone will be taken; `Manna CMMS` is the obvious one.

   The bundle ID is only in that list once it is registered. Xcode registers
   it in section 2, step 4 - so do that first, then come back here.

## 2. The Mac, once

1. Install **Xcode** from the Mac App Store and open it once so it finishes
   setting up. Apple only accepts uploads from a recent Xcode.
2. Install **Flutter**, 3.50 or newer (this was prepared with 3.50.1), and run
   `flutter doctor` until the Xcode line is green.
3. Clone or pull this repo.
4. Open `mobile/ios/Runner.xcworkspace` in Xcode → select **Runner** in the
   left column → target **Runner** → **Signing & Capabilities** → tick
   *Automatically manage signing* and pick the company under **Team**. Xcode
   registers the bundle ID and makes the certificates itself.

   This writes a `DEVELOPMENT_TEAM` line into `project.pbxproj`. Commit it and
   the step never has to be done again.

## 3. Every release

From `mobile/`:

```sh
sh tool/build_ipa.sh
```

It cleans, fetches packages and runs `flutter build ipa --release`. The upload
file lands in `mobile/build/ios/ipa/`. The first build is slow - it downloads
the Firebase iOS SDK.

For a second upload of the same version, raise the build number - either in
`pubspec.yaml` (`1.1.0+11` → `1.1.0+12`) or for one build only:

```sh
sh tool/build_ipa.sh --build-number 12
```

Build with the script rather than Xcode's *Archive* button. The script sets
`BYPASS_PERMISSION_LOCATION_ALWAYS=1`, which keeps the location plugin from
compiling in a request for "Always" location that the app never makes and
Apple would ask about.

**Upload** with the free **Transporter** app from the Mac App Store: sign in,
drag the `.ipa` in, **Deliver**. Ten minutes or so later the build shows under
*TestFlight* in App Store Connect.

Apple may then email a warning, **ITMS-90078: Missing Push Notification
Entitlement**. It is expected and does not block anything: the push plugin is
linked into the app, and push is not switched on for iOS (see the end).

## 4. Try it before review

In App Store Connect → *TestFlight*, add yourself as an internal tester and
install the build with the TestFlight app on an iPhone, and on an iPad if one
is to hand. Worth checking, since none of it has run on iOS before:

- signing in, and that the lists load;
- a photo from the camera and one from the library (breakdown, product);
- an attendance punch, which asks for location the first time;
- the iPad in landscape.

## 5. What App Store Connect asks for

- **Screenshots**: iPhone 6.9-inch and iPad 13-inch. The iPad set is required
  because the app runs on iPad. Taken from the simulator (`Cmd+S`) they come
  out at the right size.
- **Description, keywords, support URL**, and a **privacy policy URL** - Apple
  requires one for every app, and it has to be a page on the public web.
- **Age rating**: a short questionnaire; nothing in it applies to this app.
- **Export compliance**: not asked, `Info.plist` answers it.
- **App Privacy**: the answers below.
- **App Review Information**: see the next section. This is where most
  rejections of an app like this come from.

### App Privacy answers

*Data Collection* → "Yes, we collect data from this app", then:

| Apple's data type | Linked to the user | Used for tracking | Purpose |
| --- | --- | --- | --- |
| Identifiers → User ID (the sign-in name) | Yes | No | App Functionality |
| Location → Precise Location (attendance punch) | Yes | No | App Functionality |
| User Content → Photos or Videos | Yes | No | App Functionality |
| User Content → Other User Content (requests, breakdown reports, notes) | Yes | No | App Functionality |

This is read off what the app sends to the server as of 11 Dec 2026, and it is
what `PrivacyInfo.xcprivacy` declares. It is a statement on the company's
behalf, so have whoever answers for its data confirm it - and if the app
starts sending something new, change both.

### App Review Information

The reviewer is a person at Apple who installs the app and tries it.

- **A sign-in they can use.** Tick *Sign-in required* and give a name and
  4-digit PIN. Without one the review stops at the login screen and the app is
  rejected. Make an account for this rather than lending a real one: the
  reviewer sees whatever that account can see, and it is the live system.
- **The server must answer.** The Render instance sleeps when idle and takes
  most of a minute to wake. A reviewer who meets a sleeping server sees an app
  that does not work. Keep it awake while the app is in review.
- **Notes.** Say what it is, in a couple of lines: the maintenance and stores
  app for Manna Group's plants, used by its own staff, accounts issued by the
  company (there is no sign-up in the app), location used only at an
  attendance punch.

Then **Add for Review** → **Submit**. A first review usually takes a day or
two.

## What the iOS app does not do yet

**Notifications.** On Android the Maintenance Manager's phone rings for a new
breakdown or request (`docs/push-notifications.md`). On iOS nothing rings: the
queue is the same and refreshes every 20 seconds while the app is open, but
there is no alert, and nothing at all while it is closed. The notification
code is switched off outside Android (`IncomingAlerts.supported`).

Turning it on is its own piece of work, not a setting:

- an APNs key from the Apple Developer account, uploaded to the Firebase
  project, and an iOS app added there to get `GoogleService-Info.plist`;
- the Push Notifications capability and an entitlements file in the Xcode
  project;
- the app asking for notification permission on iOS and drawing the alert;
- the server sending an alert payload to iPhones - today it sends data-only
  messages, which Android wakes the app for and iOS does not reliably deliver
  to a closed app.

**Its own updates.** By design - see the table at the top.

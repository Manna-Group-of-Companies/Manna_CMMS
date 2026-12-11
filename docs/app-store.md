# Publishing the iPhone and iPad app

The same Flutter app as the Android one, built for iOS and uploaded to Apple
through App Store Connect. The build has to happen on a Mac; everything that
could be prepared without one is already in the repo (11 Dec 2026), so the Mac
side is a pull, one look at Xcode's signing panel the first time, and one
command.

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
| Apple team `CT6759P8PB` | `DEVELOPMENT_TEAM` in `project.pbxproj` | The team the other Manna apps are signed by. Not a secret - it is inside every app Apple ships. |
| Build command | `mobile/tool/build_ipa.sh` | See step 3. |

Plugins come in through Swift Package Manager, which Flutter now uses by
default, so there is no `Podfile` and no `pod install`.

## 1. Apple's side, once

The company already has the membership: Manna HR, Manna Field Sales and Manna
Fleet Manager are on the App Store under it. What was found in the account on
11 Dec 2026:

- **It is an individual membership**, in the account holder's own name. Apple
  gives signing and bundle IDs to the account holder alone. Everybody else on
  the App Store Connect user list, Admins included, can work in App Store
  Connect and nothing more - Apple's developer site answers them *Access
  Unavailable*.
- **The App Store Connect API is not switched on** (only the account holder
  can ask for it), so the build-on-GitHub route written up in the HR and
  field-sales repositories has no key to run with. Builds come from the Mac.
- The team ID is `CT6759P8PB`, read from Manna HR's latest build. It is in the
  Xcode project already.

So, in this order:

1. **Register the bundle ID - the account holder.** Either
   - at [developer.apple.com/account](https://developer.apple.com/account) →
     *Certificates, Identifiers & Profiles* → *Identifiers* → **+** → *App IDs*
     → *App*: description `Manna CMMS`, bundle ID *Explicit*
     `com.mannarubber.stockmaster`, no capabilities ticked → *Register*; or
   - on the Mac, by Xcode (section 2, step 4), which is how the other three
     apps' IDs were made.
2. **Create the app - any Admin.**
   [App Store Connect](https://appstoreconnect.apple.com) → *Apps* → **+** →
   *New App*: platform iOS, name `Manna CMMS`, primary language English
   (U.K.), bundle ID `com.mannarubber.stockmaster`, SKU `manna-cmms`, full
   access. The bundle ID is only in that list once step 1 is done.
3. **Distribution: public**, like the other three. It is the default under
   *Pricing and Availability → App Distribution Methods* and cannot be changed
   once the app is approved. Apple's reviewers do sometimes turn down an app
   only one company's staff can sign in to (review guideline 3.2). Manna HR
   got through by saying plainly what it is in the review notes and giving a
   working test sign-in; the notes in section 5 do the same.

## 2. The Mac, once

1. Install **Xcode** from the Mac App Store and open it once so it finishes
   setting up. Apple only accepts uploads from a recent Xcode.
2. Install **Flutter**, 3.50 or newer (this was prepared with 3.50.1), and run
   `flutter doctor` until the Xcode line is green.
3. Clone or pull this repo.
4. Xcode → *Settings* → *Accounts* must show **the account holder's Apple ID**
   (section 1 says why nobody else's will sign). On the Mac the other three
   apps are built on, it is there already.

   Then open `mobile/ios/Runner.xcworkspace` → select **Runner** in the left
   column → target **Runner** → **Signing & Capabilities**. *Automatically
   manage signing* should be ticked and **Team** already filled in - the team
   ID is in `project.pbxproj` (`DEVELOPMENT_TEAM = CT6759P8PB`). If the bundle
   ID was not registered by hand, Xcode registers it here. Wait until the
   panel shows no red error before building.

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
  requires one for every app, and it has to be a page on the public web. The
  draft text is under *Store listing* below.
- **Age rating**: a short questionnaire; nothing in it applies to this app
  (Manna HR came out at 4+).
- **Export compliance**: not asked, `Info.plist` answers it.
- **App Privacy**: the answers below.
- **App Review Information**: see the next section. This is where most
  rejections of an app like this come from.

### Store listing

A draft, written 11 Dec 2026 to match how Manna HR is listed. Nothing here is
in App Store Connect yet - the app record cannot be made until the bundle ID
is registered (section 1).

| Field | Value |
| --- | --- |
| Name (30 characters at most) | `Manna CMMS` |
| Subtitle (30 at most) | `Plant maintenance and stores` |
| Primary language | English (U.K.) |
| Category | Business, then Productivity |
| SKU | `manna-cmms` |
| Copyright | `2026 Manna Rubber Products Pvt. Ltd.` |
| Support URL | `https://www.mannarubber.com/contact` |
| Privacy policy URL | `https://mannagroupcmms.pages.dev/privacy-policy` - live once `client/public/privacy-policy.html` is on `main` |
| Keywords (100 at most) | `maintenance,breakdown,CMMS,stores,stock,spares,purchase,attendance,leave,plant,Manna` |

Promotional text (170 at most):

> Report a breakdown from the shop floor, look up spares, follow requests and
> purchases, and punch your attendance, all from the Manna CMMS system.

Description:

> Manna CMMS is the maintenance and stores app for the plants of the Manna
> Group of Companies. You sign in with the email and password the company gives
> you.
>
> MAINTENANCE
> • Report a machine breakdown from the shop floor, with a photo.
> • Follow each breakdown and maintenance request through its stages until it
>   is closed.
>
> STORES
> • Look up spares and stock, with photos.
> • Raise requests, and see what has been issued and returned.
> • Stock and requests between branches.
>
> PURCHASING
> • Record small purchases and follow them to approval.
>
> ATTENDANCE AND LEAVE
> • Punch in and out. A punch records where you are at that moment.
> • See your attendance calendar and apply for leave.
>
> PRIVACY
> Your location is read only when you punch. The camera and photo library are
> used only for photos you choose to attach. Nothing is used for advertising or
> tracking.
>
> This app is for Manna Group staff only. Accounts are created by the company;
> there is no public sign-up.

### App Privacy answers

*Data Collection* → "Yes, we collect data from this app", then:

| Apple's data type | Linked to the user | Used for tracking | Purpose |
| --- | --- | --- | --- |
| Contact Info → Email Address (what you sign in with) | Yes | No | App Functionality |
| Identifiers → User ID (the account behind it) | Yes | No | App Functionality |
| Location → Precise Location (attendance punch) | Yes | No | App Functionality |
| User Content → Photos or Videos | Yes | No | App Functionality |
| User Content → Other User Content (requests, breakdown reports, notes) | Yes | No | App Functionality |

This is read off what the app sends to the server as of 11 Dec 2026, and it is
what `PrivacyInfo.xcprivacy` declares. It is a statement on the company's
behalf, so have whoever answers for its data confirm it - and if the app
starts sending something new, change both.

### App Review Information

The reviewer is a person at Apple who installs the app and tries it.

- **A sign-in they can use.** Tick *Sign-in required* and give an email and
  password. Without one the review stops at the login screen and the app is
  rejected. People sign in with their ERPNext login, so this is a test user
  made in ERPNext. Make an account for this rather than lending a real one: the
  reviewer sees whatever that account can see, and it is the live system.
- **The server must answer.** The Render instance sleeps when idle and takes
  most of a minute to wake. A reviewer who meets a sleeping server sees an app
  that does not work. Keep it awake while the app is in review.
- **Notes.** Say plainly what it is. A draft, after the notes Manna HR was
  approved with:

  > Manna CMMS is an internal app for staff of the Manna Group of Companies
  > (India): maintenance, stores and attendance at its plants. Accounts are
  > created by the company; there is no public sign-up, and no account
  > deletion in the app because accounts are managed by the employer.
  >
  > SIGN-IN: use the demo account above. It is a test account, not a real
  > person.
  >
  > PERMISSIONS: camera and photo library (a photo attached to a product, a
  > breakdown report or a purchase), location while in use (read once, at an
  > attendance punch), local network (the app looks for the company's server
  > on the plant Wi-Fi only when the hosted server cannot be reached).
  >
  > NOTIFICATIONS: this version sends no push notifications on iOS and does
  > not ask for the permission.
  >
  > The app talks only to the company's own server. No third-party analytics
  > or advertising.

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

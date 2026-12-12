# Verification record - updated source

Updated on 11 December 2026. Developed with Flutter 3.47.9 / Dart 3.13.7.

## Automated checks observed

- Eight tests passed after the weather loading-state fix; `flutter analyze --no-pub` reported no issues.
- The schedule disk test covers reopen persistence, account keys, Saturday-first ordering and time within a day.
- Weather service tests cover Alexandria coordinates, parsing and service/network/unexpected-data errors.
- The new weather widget regression test first reproduced the missing Refresh indicator, then passed after checking connectionState before old snapshot data. It also covers Retry loading and final success.
- Earlier web and demo Android builds succeeded. Those build artifacts predate later source changes and are not proof that the current real-mode Android source has run.

## Web checks performed and confirmed by the user in this chat

- Firebase CLI login and FlutterFire Android/Web configuration completed for the team's project. Email/Password was enabled and both database rules were published.
- Real registration and UID/profile-document match; fields name, email, photoUrl, createdAt; login session after page reload; logout; wrong password and duplicate email.
- Profile name persisted in app/Firestore; direct photo displayed; empty/failed image fallback; invalid name/URL rejection; dark theme persisted across reload.
- Schedule add/edit/delete and cancel/confirm; persistence after reload; Saturday-first/time ordering; operations with network disconnected in a loaded browser page; separate schedules for two accounts; required-field checks.
- Announcements add/edit/delete from Console appeared without refreshing the app. A mistaken String child was diagnosed and replaced by an Object.
- Alexandria weather, Refresh, offline error, recovery with Retry and visible loading under throttled network.
- Layout reviewed at 360 x 800 with no overlap/cut-off reported.

## Rules simulation evidence

Firestore Rules Playground: owner read allowed, a different UID denied, unauthenticated read denied. These are simulator checks of the rules, not a claim of exhaustive authorization tests or direct cross-user network testing.

## Remaining

- Run the current configured Android app on a phone or emulator.
- Check session after fully closing/reopening it.
- Check schedule CRUD and persistence in airplane mode after closure/reopen.
- Check device font scaling across screens/forms.
- Add actual team names/contributions, capture final configured screenshots and publish the public GitHub repository for submission.

The source ZIP includes the updated code/configuration, the two redesigned team PDFs and handover instructions. It excludes build caches and the superseded report files. No new APK was built during the report redesign.

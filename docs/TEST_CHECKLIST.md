# Acceptance checklist

The web/manual results below were performed and reported by the user in this chat on 11 December 2026. Automated checks are recorded separately. A passing web check does not replace the pending Android run.

| Check | Current result | Evidence boundary |
| --- | --- | --- |
| Registration + initial profile | Passed on web | User confirmed Auth UID equals Firestore document ID and all four fields |
| Wrong password + duplicate email | Passed on web | Correct error and no unintended navigation |
| Session after browser reload | Passed | Full Android process restart pending |
| Logout | Passed on web | Returned to login |
| Profile edits + photo + fallback | Passed on web | Saved name; working direct image; empty/broken fallback |
| Invalid profile inputs | Passed on web | Empty name and invalid URL rejected |
| Theme | Passed on web | Persisted after reload |
| Schedule CRUD and cancellation | Passed on web | Changes persisted after reload |
| Day/time order | Passed on web and automated | Saturday first; earlier time within day |
| Schedule network disconnection | Passed in loaded web app | Add/edit/delete confirmed; Android airplane-mode restart pending |
| Two-account schedule separation | Passed on web and automated | No list mixing |
| Class required fields | Passed on web | Empty course/room rejected |
| Announcement add/edit/delete | Passed live on web | User saw changes without Refresh |
| Weather success/error/retry/loading | Passed live on web and automated | Alexandria; loading regression fixed |
| Narrow viewport | Passed at 360 x 800 | Device font scaling pending |
| Firestore owner/other/anonymous reads | Passed in Rules Playground | Allowed / denied / denied |
| Android session/airplane-mode/font checks | Pending | Do before final discussion |

For each remaining Android check, record device, app mode, steps and actual result. Do not label the older demo APK as the current configured build.

![NoteRise poster](poster.svg)

# NoteRise

A Flutter app where students share course notes by week with photos, rate them, and the best notes rise to the top.

## Demo

[![Watch the demo](https://drive.google.com/thumbnail?id=1Lu9wiSEBsLykMgACMOD3fc8SIEZsT0as&sz=w1000)](https://drive.google.com/file/d/1Lu9wiSEBsLykMgACMOD3fc8SIEZsT0as/view?usp=sharing)

[Watch the demo video](https://drive.google.com/file/d/1Lu9wiSEBsLykMgACMOD3fc8SIEZsT0as/view?usp=sharing)

## Download

Get the latest build from [GitHub Releases](https://github.com/Mugara250/notes_sharing/releases/latest): download `app-release.apk` and install it on an Android phone (allow installs from unknown sources when asked).

## Features

- Accounts with email and password
- Courses, added by any signed-in student
- Share notes per course and week (1-20) with text and up to 5 photos
- Rate a note 1-5 stars, once per person (you can change your rating)
- Fair ranking that accounts for the number of ratings: `score = (v/(v+5))*avg + (5/(v+5))*C`, where `v` is the note's rating count, `avg` its average and `C` the global average of all ratings (3.5 if there are none)
- Report a note as wrong; 3 reports hide it for everyone
- Live updates from Firestore streams
- Search notes by title and text
- Points for sharers (10 per note) and a Top contributors leaderboard
- Loading, error with Retry, and empty states on every screen
- Light and dark theme, with a System / Light / Dark switch in Profile

## Screenshots

| | | |
|---|---|---|
| ![Login](screenshots/01-login.jpeg) | ![Courses](screenshots/02-courses.jpeg) | ![Add course](screenshots/03-add-course.jpeg) |
| Login | Courses and search | Add a course |
| ![Course notes](screenshots/04-course-notes.jpeg) | ![Note detail](screenshots/05-note-detail.jpeg) | ![Top notes search](screenshots/06-top-notes-search.jpeg) |
| Notes in a course, filtered by week | Note detail and rating | Top Notes with search |
| ![Profile in dark mode](screenshots/07-profile-dark.jpeg) | | |
| Profile in dark mode | | |

## How it's built

Flutter with Provider for state management, Firebase Auth (email/password), Cloud Firestore with live streams, and Cloudinary (unsigned uploads) for photos.

Code in `lib/` is split into four layers plus shared UI:

- `models`: plain data classes
- `repositories`: the only code that talks to Firebase and Cloudinary
- `state`: `ChangeNotifier` classes that use repositories and compute ratings, ranking and points
- `screens`: UI that talks to state
- `widgets` and `theme`: shared components and the Material 3 theme

Firestore data:

- `users/{uid}`: displayName, email
- `courses/{id}`: code, name
- `notes/{id}`: courseId, authorId, authorName, week, title, body, imageUrls, createdAt
- `ratings/{noteId_uid}`: noteId, userId, stars
- `reports/{noteId_uid}`: noteId, userId, reason

Ratings and reports use the document id `noteId_uid`, so each person can rate or report a note only once. Averages, scores, hidden status and points are computed in the app and never stored. Security rules are in [`firestore.rules`](firestore.rules).

## Run it yourself

1. Clone the repo and run `flutter pub get`.
2. Create your own Firebase project and put its `google-services.json` in `android/app/` (the file is gitignored).
3. Enable Email/Password sign-in and Cloud Firestore in the Firebase console.
4. Publish the rules from `firestore.rules`.
5. Create an unsigned upload preset in Cloudinary, then set `cloudName` and `uploadPreset` at the top of `lib/repositories/photo_repository.dart`.
6. Run `flutter run`.

## Author

Mbonyumugara Mushi, student ID 27906, Group A.

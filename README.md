<div align="center">

# Social Mate

**A full-featured social media app built with Flutter and Supabase.**

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?logo=supabase&logoColor=white)
![Platforms](https://img.shields.io/badge/Platforms-Android%20%7C%20iOS-lightgrey)

<!-- TODO (step 4): uncomment after adding the video link
[▶ Watch the demo](PASTE_YOUR_VIDEO_LINK_HERE)
-->

</div>

---

## Overview

Social Mate is a mobile social network where people share posts and photos, post 24-hour stories, follow each other, and discover new people. It is built with a clean, feature-first architecture on top of Supabase (Auth, Postgres, Storage), with security enforced in the database through Row Level Security.

<!-- TODO (step 4): uncomment after adding the screenshots to docs/screenshots/
## Screenshots

| Home | Stories | Comments |
| :---: | :---: | :---: |
| <img src="docs/screenshots/home.png" width="220" /> | <img src="docs/screenshots/stories.png" width="220" /> | <img src="docs/screenshots/comments.png" width="220" /> |

| Discover | Profile | Edit profile |
| :---: | :---: | :---: |
| <img src="docs/screenshots/discover.png" width="220" /> | <img src="docs/screenshots/profile.png" width="220" /> | <img src="docs/screenshots/edit-profile.png" width="220" /> |
-->

## Features

**Authentication**
- Email and password sign up and sign in, with a persisted session
- Route guard: the app redirects automatically when the user signs in or out
- The user profile is created by a database trigger on sign up
- Sign out from the profile screen

**Feed and posts**
- Create posts with text, an image (camera or gallery) and an attachment
- Images keep their real aspect ratio (within limits) and open full-screen with pinch-to-zoom
- Likes with optimistic updates, plus a list of who liked a post
- Comments in a bottom sheet, with a live comment counter
- Relative timestamps ("5 min ago", "Yesterday at 9:36 PM")

**Stories**
- Stories expire automatically after 24 hours
- Full-screen viewer: progress bars, tap to skip, hold to pause, swipe between users
- Seen and unseen rings in the tray
- Authors can see who viewed their story

**Discover and follow**
- Browse people, follow and unfollow with instant feedback
- Real follower and following counters
- Open any user's profile

**Profile**
- Cover photo and avatar (upload from camera or gallery)
- Posts, followers and following stats
- Edit name, title, avatar and cover

**Experience**
- Light and dark themes
- Responsive layout: bottom navigation on phones, navigation rail on larger screens

## Tech stack

| Area | Choice |
| --- | --- |
| Framework | Flutter (Dart) |
| State management | `flutter_bloc` (Cubit) |
| Navigation | `go_router` (stateful shell routes, auth redirect) |
| Backend | Supabase: Auth, Postgres, Storage, `pg_cron` |
| Images | `cached_network_image`, `image_picker` |
| Files | `file_picker` |
| Utilities | `equatable`, `intl` |

## Architecture

The project is organized by feature. Each feature keeps its own UI, state and data layers, and shared code lives in `core`.

```mermaid
flowchart LR
    UI["Widgets"] --> Cubit["Cubits<br/>(state)"] --> Services["Services<br/>(data logic)"] --> Supabase[("Supabase<br/>Auth, Postgres, Storage")]
```

```
lib/
├── core/            # theme, router, shared services, widgets, utils, constants
└── features/
    ├── auth/        # sign in, sign up, session
    ├── home/        # feed screen, create post
    ├── posts/       # posts, likes, comments
    ├── stories/     # 24h stories, viewer, viewers list
    ├── discover/    # people discovery
    ├── follow/      # follow system
    └── profile/     # profile, edit profile
```

### Key technical decisions

- **Database-first security.** Row Level Security is enabled on every table, and columns like `author_id` and `user_id` are filled by the database from `auth.uid()`, so the client can never write on behalf of someone else.
- **No N+1 queries.** Authors, like counts and comment counts come back in a single joined query.
- **Optimistic UI.** Likes and follows update instantly and roll back if the request fails.
- **Stories expire in the database.** An `expires_at` column plus an RLS policy hide expired stories immediately, and a scheduled `pg_cron` job deletes them.
- **Clean error handling.** A `DatabaseServices` abstraction maps Postgres errors to an app-level exception, so UI code never depends on Supabase types.
- **No layout jumps.** Image dimensions are stored with each post, so the feed reserves the right space before the image loads.
- **Safe uploads.** Files uploaded for an action that fails are removed, so no orphan files are left in Storage.
- **Dependency injection through constructors**, which keeps services easy to swap or mock.

## Database

| Table | Purpose |
| --- | --- |
| `profiles` | User profile (name, title, avatar, cover), created by a trigger on sign up |
| `posts` | Posts with optional image (and its dimensions) and attachment |
| `post_likes` | One row per like |
| `post_comments` | Comments on posts |
| `stories` | Stories with an `expires_at` timestamp |
| `story_views` | Who viewed which story |
| `follows` | Follow relationships |

Storage buckets: `post-media`, `avatars`, `covers`, `stories`.

## Getting started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (the version required by `pubspec.yaml`)
- A free [Supabase](https://supabase.com) project

### 1. Clone and install

```bash
git clone https://github.com/ahmed-h-abdelkawy/social_media_app.git
cd social_media_app
flutter pub get
```

### 2. Set up Supabase

1. Create a new Supabase project.
2. Enable the `pg_cron` extension: **Database → Extensions**.
3. Open the **SQL Editor** and run [`supabase/schema.sql`](supabase/schema.sql). It creates the tables, policies, trigger, storage buckets and the scheduled cleanup job.
4. *(Optional, for development)* In **Authentication → Providers → Email**, turn off **Confirm email** to sign up without verifying the address.

### 3. Add your keys

Copy the example file and fill in your project values:

```bash
cp env.example.json env.json
```

<!-- TODO: confirm the key names below match lib/main.dart -->
```json
{
  "SUPABASE_URL": "https://YOUR-PROJECT.supabase.co",
  "SUPABASE_ANON_KEY": "YOUR-ANON-KEY"
}
```

`env.json` is git-ignored. Never commit it, and never put the `service_role` key in the app.

### 4. Run

```bash
flutter run --dart-define-from-file=env.json
```

## Roadmap

- [ ] Sign in with Google, Facebook and Apple (the buttons exist but are not connected yet)
- [ ] Forgot password flow
- [ ] Show attached files inside posts
- [ ] Edit and delete posts and stories
- [ ] Search and notifications
- [ ] Feed pagination
- [ ] Automated tests and localization

## Author

**Ahmed Hossam Abdelkawy**, Flutter Mobile Developer

[GitHub](https://github.com/ahmed-h-abdelkawy)

<!-- TODO (step 5): add LinkedIn or email here, and a License section once you choose one -->

# Working notes for `una_social`

**Una Social** is a fictional social network built entirely from
[`una`](https://github.com/serverpod/una) widgets: one of the example apps
that show the package in a real product. It deploys to
<https://social.unakit.dev/> on every push to `main`.

`una`'s own `CLAUDE.md` is the reference for the package — theme
architecture, motion, glass, overlays, Flutter gotchas, test habits. Una
Cowork, Una Banking, Una Dating and Una Scaffolding are sibling apps set
up the same way.

## Depending on una

- `pubspec.yaml` takes `una` from git (`main`); `pubspec.lock` pins the
  commit. Move it with `flutter pub upgrade una` and commit the lock.
- A **gitignored** `pubspec_overrides.yaml` points it at a local checkout.
  With it in place the lock records a path: never commit that lock.
- Only the public barrel (`package:una/una.dart`); no Material.

## The app

- `main.dart` builds the themes once per (brightness, Liquid Glass) pair:
  the default style on `UnaColorScheme.fromSeed(brandSeed, neutral:
  brandNeutral)`, text in Plus Jakarta Sans through a static
  `GoogleFonts` tear-off (never `getFont`). On the web it disables the
  browser's own context menu.
- `app_state.dart` holds the settings signals (theme mode, Liquid Glass,
  text scale); `navigation.dart` the `Destination` enum, its provider and
  `goTo`/`leaveTo`/`pushPage`; `session.dart` the `SocialSession`, a
  `ChangeNotifier` with everything the user changes that more than one
  screen shows (reactions, comments, posts, friendships, groups, RSVPs,
  saved things, notifications, chats and their replies). `context.social`
  reaches it.
- `shell.dart` is a `UnaNavigationScaffold`: the top bar from 1024 wide
  (`SocialShell.topBarFrom`), otherwise the phone's app bar and the
  floating bottom bar — a tablet held upright gets the bottom bar too.
  Profiles, groups, listings, search, settings, saved, memories, photos,
  stories and (on a phone) conversations are pages pushed over the shell.
- The desktop Home has three columns that scroll on their own, under the
  bar, so the side columns stay put while the feed moves.
- `data.dart` is all the content. People are `People.*`; images are
  `assets/images/*.webp`, credited in `assets/images/README.md`.

## Rules the screens follow

- Copy theme text styles (`theme.textTheme.small.copyWith(...)`), never a
  bare `TextStyle(fontWeight:)` for a whole text — inside a `TextSpan` of a
  styled `Text` is fine.
- Nothing is a dead end: a control with nowhere to go answers with a toast.
- **The keyboard is una's job; a screen only has to scroll** (una's
  keyboard guide). A phone's conversation is a `UnaScaffold` with
  `ThreadMessages` as its body and `ThreadComposer` as its `footer`,
  which rides the keyboard; the `UnaChatList` has a padding of its own,
  which replaces its insets for the bars laid over a scaffold's body, so
  `underBars` adds their heights to it. The story viewer has no scaffold: its reply row is in a
  `KeyboardAvoider` and the picture stays put. Nothing reads
  `MediaQuery.viewInsets`.
- **A sheet is as tall as what it holds**: no `detents` unless it has a
  reason to stand at a size of its own. The post composer's had
  `UnaSheetDetent.fraction(.92)` and stood most of a screen tall over a
  form a third of it; without, it ends under its button and grows when
  the photo library opens (`interactions_test.dart`).
- **Photographs are `UnaRevealImage`s** (`Photo` is one): a placeholder,
  then the exposure reveal. What the app can see coming is precached
  (`precachePhotos`) so it is simply there: the feed's photos and the
  stories while Home's skeletons show, the next two stories in the
  viewer, every page of the photo viewer. The viewer itself keeps
  `Image.asset`: its first photo was just on screen as a thumbnail. The
  faces in a `UnaAvatarGroup` stay plain images.

## Tests

- `test/screens_test.dart` builds every destination and page at a phone's,
  a tablet's and a desktop's size, light and dark; an overflow fails it.
  Tests set text in the test font, which is wider than the real one, so a
  layout that passes there has room to spare.
- `test/interactions_test.dart` reacts, comments, posts, confirms and
  adds friends, joins a group, answers an event, chats and marks
  notifications read. A post's buttons are below the fold at 1440 × 900:
  `reveal` scrolls them to the middle first (at the top they would be
  under the bar).
- `test/account_menu_test.dart` opens the desktop account menu.
- `test/chrome_test.dart` holds the desktop top bar to Home's width on a
  wide window, and the comment field, the message composer and their
  focus rings to pills.
- `test/keyboard_test.dart` gives a phone (390 × 844) a keyboard and
  types in every text field of every screen that has one: the feed's
  comment fields, the post composer's sheet, the three search fields, the
  search page, a conversation and a story's reply. Each field has to end
  above the keys with nothing overflowing (`expectFieldsClearTheKeyboard`,
  from una's keyboard guide). A new screen with a text field gets a test
  there.
- `test/app_icons_test.dart` paints the logo mark;
  `UPDATE_APP_ICONS=1 flutter test test/app_icons_test.dart` writes the
  web icons from it.
- `test/support.dart` has the shared helpers: window sizes, `pumpApp`,
  `settle`, `goTo`, `push`.
- `pumpAndSettle` never returns here (skeletons, stories, typing); pump
  fixed frames with `settle`.

# Product

<!-- impeccable:product-schema 1 -->

## Platform

adaptive

## Users

Two audiences with equal weight:

- **Lecturer grading the UTS** (Pemrograman Mobile 2, TIF K 24A). Their job is to confirm that the app meets the six rubric points and looks "menarik, interaktif, dan responsif". They open the APK or the web build and look for each required widget and feature.
- **Peers, classmates, or recruiters looking up the student.** Their job is to learn quickly who the student is (name, NIM, major), get in touch (email, phone), and gauge skills and interests. They are often on an Android phone, sometimes on a laptop browser.

## Product Purpose

A single-page "kartu nama digital" (digital business card) for one real student, built in Flutter. It shows identity, contact, skills, and hobbies, and lets the viewer change a few things in place (status, hobbies, theme). It succeeds when a first-time viewer can find the name, NIM, major, and contact in under 10 seconds and discovers the interactive features without being told (see `docs/USER_RESEARCH.md`). For grading, it also has to satisfy every rubric item listed in `docs/PRD.md`.

## Positioning

The profile is built around an interactive 3D Kartu Tanda Mahasiswa (KTM): you drag to tilt it and tap to flip it. The back shows the bio and a NIM barcode. It is the student's own ID card made tangible, not a generic profile header.

## Operating Context

- Take-home UTS submission. It is reviewed as source code plus a running build: an Android release APK and web/desktop.
- Responsive layout: one column on phones (~390 px) and two columns at ≥ 900 px, with the profile on the left and the content on the right. Both light and dark themes are checked.
- A usability test with 5 participants (at least 2 non-IT) is planned with tasks T1–T7 in `docs/USER_RESEARCH.md`. Its findings feed the UTS report.

## Capabilities and Constraints

- Features F1–F9 from `docs/PRD.md`:
  - 3D KTM header
  - Number summary
  - Copy contact to clipboard
  - Skill grid with category filter and "Tampilkan semua"
  - Horizontal hobby list
  - Responsive layout
  - Light/dark toggle via `setState`
  - Status change via bottom sheet (Cubit)
  - Add hobby, and delete hobby with long-press + Urungkan (Cubit)
- **Rubric structure is binding.** Future work keeps:
  - the folders `models/`, `widgets/`, `pages/`;
  - `main.dart` and `profil_page.dart`;
  - the custom widgets InfoCard, SkillItem, and HobbyItem;
  - Stack, ListView.builder, and GridView.builder;
  - the `Profile` model with the `StatusMahasiswa` enum;
  - a global ThemeData with a custom font;
  - StatefulWidget usage, the `setState` theme toggle, and `ProfileCubit`.
- **The 3D KTM card stays** as the signature element.
- **Single page, no backend.** No login, no persistence, no multiple pages (PRD non-goals). The initial data lives in `lib/data/profile_data.dart`.
- Packages: `font_awesome_flutter` and `flutter_bloc`. The font is bundled locally.
- Release build needs `--no-tree-shake-icons` because the long Windows path exceeds MAX_PATH.
- Done means: `flutter analyze` is clean and `flutter test` passes (unit, widget, accessibility, and regression tests).

## Brand Commitments

- Name is real (Hilvan Yadhisnata); NIM, email and phone are dummy data (NIM 24552010001), Teknik Informatika, Universitas Teknologi Bandung. The UTB logo is at `assets/images/logo_utb.png`.
- Interface language is Bahasa Indonesia.

## Evidence on Hand

- Dummy profile data and bio are in `lib/data/profile_data.dart`. Skills come from the student's CV, and their levels are self-estimated.
- University logo: `assets/images/logo_utb.png`.
- Never invent skills, achievements, testimonials, or contact details, and never swap real data for placeholders unless the user asks. The exception is a public-repo privacy swap, which the README describes.
- Usability test results do not exist yet. Do not cite findings until they are recorded.

## Product Principles

1. **Identity first.** Name, NIM, major, and contact must be readable within seconds, before any flourish.
2. **Interactions must be discoverable.** Every tappable or long-pressable element needs a visible cue. A feature the viewer can't find doesn't count as interactive.
3. **Rubric compliance is never traded for style.** Every visual change keeps the required widgets and structure intact and easy to point to.
4. **Truthful content.** Show only real data about the real student.
5. **Works everywhere it is graded.** Phone and wide screen, light and dark, with large text all render correctly.

## Accessibility & Inclusion

Target is WCAG 2.1 AA, enforced by `test/accessibility_test.dart`. It covers:

- text contrast;
- text scaling without clipping (1.4.4);
- semantics actions for tap and long-press, with a custom-action alternative to long-press;
- visible keyboard focus (2.4.7).

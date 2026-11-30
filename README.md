# Deep Dive

A goal app shaped like a dive. Each goal is a dive, each step is a bubble, and each milestone is a starfish on the sea floor. Pop a bubble and your submarine sinks a little deeper. Reach the bottom and you collect the starfish.

It runs in any phone or computer browser and installs to your home screen like an app. No App Store needed.

## What's inside

**Dive** (main screen). Your goals, milestones (starfish) and steps (bubbles). Tap a bubble to pop it. After each pop you can say how long it really took, which teaches the estimates.

**Sonar**. Two things:
- *How long things will take.* Typical times come from outside sources, so you don't type details in:
  - Books ("Read Project Hail Mary"): page count from [Open Library](https://openlibrary.org), times an average adult reading pace.
  - TV shows ("Watch Severance"): episode count and runtimes from [TVMaze](https://www.tvmaze.com).
  - Everything else: a built-in table of typical times for common tasks.

  Then your own history adjusts it. If a 400-page book usually takes you 4 hours instead of 6, your next book of similar length is estimated from your pace. Each estimate shows a likely range (4 in 5 tasks land inside it), which narrows as you log more.
- *Best next bubble.* Ranks open steps. Practical needs (health, money, paperwork) beat hobbies, so "Schedule doctor's appointment" comes before "Sew a quilt". Tasks set up by something you just finished get a boost: finish your design portfolio and "Apply to UX jobs" jumps up, marked as more likely to land.

**Circle**. Connect with your partner and friends with a 6-letter invite code. You see each other's goals, milestones and depth (bubble names stay private, and you can hide any goal). Anyone can send a cheer. Cheers are deliberately vague: "you hit a milestone!".

## Use it on your phone

1. Open the app's web address in Safari (iPhone) or Chrome (Android).
2. iPhone: tap Share, then **Add to Home Screen**. Android: tap the menu, then **Install app** or **Add to Home screen**.

It works offline; your data is saved on the device, and synced to your account when you sign in.

## Put it online (GitHub Pages)

1. Put these files in a GitHub repository.
2. In the repository, go to **Settings > Pages**, set **Source** to *Deploy from a branch*, pick `main` and `/ (root)`, and save.
3. After a minute the app is live at `https://<your-username>.github.io/<repo-name>/`.

## Turn on live circles (free Supabase account, about 10 minutes)

Without this, the app still works and circles fall back to share links. With it, circles update on their own and cheers arrive instantly.

1. Create a free account at [supabase.com](https://supabase.com) and make a new project (any name, any region).
2. Open **SQL Editor**, paste all of [`supabase/schema.sql`](supabase/schema.sql), and press **Run**.
3. Open **Authentication > URL Configuration**. Set **Site URL** to your app address (for example `https://yourname.github.io/deep-dive/`) and add the same address under **Redirect URLs**.
4. Open **Project Settings > API** (or **Connect**). Copy the **Project URL** and the **anon public** key into [`config.js`](config.js) and commit it.

The anon key is meant to be public. The database rules in `schema.sql` make sure people can only read their own data and the dives of people in their circle, and can only cheer people in their circle.

Sign in on the Circle tab with your email (you get a link, no password). Then share your invite code.

## Privacy

- Goals live on your device. If you sign in, they're also stored in your Supabase project so they sync across devices; only you can read them.
- Your circle sees goal names, milestone names, bubble counts and depth. Never bubble names.
- Book and show titles are sent to Open Library and TVMaze to look them up. Nothing else leaves your device.

## Files

| File | What it is |
| --- | --- |
| `index.html` | The whole app |
| `config.js` | Your Supabase keys (optional) |
| `supabase/schema.sql` | Database tables and rules for live circles |
| `manifest.webmanifest`, `sw.js`, `icon*` | Lets it install to your home screen and work offline |

## License

MIT

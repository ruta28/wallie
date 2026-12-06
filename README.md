# Wallie --- Personal Finance, Made Personal

Wallie is a simple, colourful personal finance tracker built to make
everyday money management feel less intimidating.

## A little about the project

Wallie started as a **passion project**, something I made because I
felt the need for it in my own daily life.

I wanted one place where I could keep track of the money coming in,
understand where it was going, set money aside for things I was saving
for, and make better sense of my spending. I also wanted the experience
to feel approachable and enjoyable, rather than like another complicated
finance tool.

Instead of waiting/searching for an app that matched the way I wanted to manage my
money, I decided to build one myself. Wallie grew from that everyday
personal need into a practical project that I could keep improving and
share with family and friends.

It is designed around real-life habits: recording transactions, planning
monthly or stipend-cycle budgets, and keeping savings goals separate
from day-to-day spending.

## Features

### Overview

-   View income, expenses, available balance and savings at a glance.
-   See recent transactions and savings-pocket summaries.
-   Switch between stipend-cycle and calendar-month cash-flow views.

### Transactions

-   Record income and expenses in INR (₹).
-   Add a title, category, date and optional description.
-   Edit or delete transactions.
-   Search and filter by text, month, type and category.
-   Export transaction records as CSV.

### Savings pockets

-   Create named savings pockets for goals such as trips, gifts or
    general savings.
-   Set an optional target amount and choose a pocket colour.
-   Add money, withdraw money or transfer funds between pockets.
-   Record an expense directly against a pocket using **Spend from
    pocket**.
-   View pocket-specific expense history, totals and remaining balance.

Pocket allocations and transfers are movements between available funds
and savings, not additional income or expenses. An expense paid from a
pocket is still recorded in the main transaction history and analytics,
while the pocket balance is reduced for that expense.

### Budgets and analytics

-   Set category-based budgets by calendar month or stipend cycle.
-   Track budget usage.
-   Review category-wise spending and income/expense trends.
-   Switch between stipend-cycle and calendar-month analytics.

### Accounts and cloud sync

-   Sign up and sign in using Supabase Authentication.
-   Store each signed-in user's finance data in Supabase.
-   Separate user data using `user_id` and Supabase Row Level Security
    (RLS).
-   Start new accounts with empty finance data rather than copying
    another user's local browser data.
-   Retain a local browser copy as a convenience/fallback.

## Stipend-cycle tracking

In addition to calendar months, Wallie supports a stipend-cycle view. An
income entry can be marked as the start of a new stipend cycle.
Transactions from that date are grouped into that cycle until the next
cycle-start income entry.

By default, Wallie can recognise an income entry in the
`Salary / Stipend` category or with "stipend" in its title as a cycle
start. The cycle-start option can also be set explicitly when recording
income.

## Project architecture

Wallie is a lightweight single-page application with a single-file
frontend.

``` text
wallie/
├── index.html       # UI, styles, application logic and Supabase integration
├── favicon.png     # Optional browser-tab icon
└── README.md        # Project documentation
```

### Frontend

-   **HTML** provides the application structure and views.
-   **CSS** is embedded in `index.html` and controls the responsive
    layout and visual theme.
-   **Vanilla JavaScript** manages application state, rendering, forms,
    calculations, filters, pocket operations and CSV export.
-   No frontend framework or build step is required.

### Authentication and persistence

-   **Supabase Auth** manages registration, login and sessions.
-   **Supabase PostgreSQL** stores each user's finance state in the
    `finance_data` table.
-   Each row contains a `user_id`, a JSON `payload` and an `updated_at`
    timestamp.
-   The frontend reads and writes the signed-in user's row. Cloud writes
    use an upsert keyed by `user_id`.
-   Browser `localStorage` is also used for local persistence and
    caching.

### Data flow

``` text
User
  |
  v
Wallie frontend (index.html)
  |
  +---- Supabase Auth
  |       Sign up / Sign in / Sign out
  |
  +---- Supabase Database
  |       finance_data
  |       user_id + payload + updated_at
  |
  +---- Browser localStorage
          Local copy / cache
```

Supabase RLS is essential. Database policies must ensure that an
authenticated user can only read, insert or update the row whose
`user_id` matches their own authenticated user ID.

## Technology stack

-   HTML5
-   CSS3
-   Vanilla JavaScript
-   Supabase Authentication
-   Supabase PostgreSQL
-   Browser localStorage
-   Netlify for static hosting
-   GitHub for source-code hosting and version control

## Getting started

### 1. Clone or download the repository

``` bash
git clone https://github.com/YOUR-USERNAME/YOUR-REPOSITORY.git
cd YOUR-REPOSITORY
```

You can also download the repository as a ZIP and extract it.

### 2. Run locally

Wallie is a static frontend. You can open `index.html` directly in a
browser.

Alternatively, use the VS Code Live Server extension or run:

``` bash
python -m http.server 8000
```

Then visit `http://localhost:8000`.

### 3. Create and configure Supabase

1.  Create a project at [Supabase](https://supabase.com/).
2.  Open the project's API settings.
3.  Copy the Project URL and the **publishable key** (or legacy `anon`
    key, if that is what the project provides).
4.  Locate the Supabase configuration in `index.html` and replace its
    placeholders.

The configuration will look similar to:

``` javascript
const SUPABASE_URL = 'YOUR_SUPABASE_PROJECT_URL';
const SUPABASE_PUBLISHABLE_KEY = 'YOUR_SUPABASE_PUBLISHABLE_KEY';
```

Use the exact variable names and formatting in your copy of `index.html`
if they differ.

The Project URL and publishable/anon key are intended for browser use.
**Never put a Supabase service-role key or secret key in frontend code,
GitHub or a deployed static site.**

### 4. Set up the database

The app expects a table named `finance_data` with these columns:

  Column         Suggested type   Purpose
  -------------- ---------------- --------------------------------------
  `user_id`      `uuid`           Authenticated user's ID; primary key
  `payload`      `jsonb`          The user's Wallie finance data
  `updated_at`   `timestamptz`    Last update timestamp

For a **new Supabase project only**, a compatible starting SQL
definition is:

``` sql
create table public.finance_data (
  user_id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.finance_data enable row level security;

create policy "Users can read their own finance data"
on public.finance_data
for select
to authenticated
using (auth.uid() = user_id);

create policy "Users can create their own finance data"
on public.finance_data
for insert
to authenticated
with check (auth.uid() = user_id);

create policy "Users can update their own finance data"
on public.finance_data
for update
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);
```

**Important:** If connecting to an existing Wallie database, inspect the
existing table and RLS policies first. Do not recreate, reset, truncate
or overwrite a table containing personal finance data.

### 5. Configure authentication

1.  In Supabase, open **Authentication** and configure the Email
    provider.
2.  Choose whether email confirmation should be required.
3.  If confirmation emails are enabled, configure an email provider/SMTP
    service for reliable delivery.
4.  Add local and deployed app URLs to Supabase's allowed redirect/site
    URL settings as appropriate.

For a small private app shared with trusted family and friends, email
confirmation may be disabled if that is an intentional choice. This
means Supabase will not verify that a person owns the email address they
register with. Password-reset flows still depend on email delivery.

### 6. Test the app

1.  Open Wallie and create a test account or sign in.
2.  Add a small test income and expense.
3.  Create a savings pocket and test adding, withdrawing and
    transferring money.
4.  Record an expense using **Spend from pocket** and check the pocket
    balance and transaction history.
5.  Test budgets, analytics, filters and CSV export.
6.  Sign out and sign in with a second test account. Confirm that it
    starts with empty data and cannot see the first account's records.

Use test data while validating the setup.

## Deploying with Netlify

### Manual deployment

1.  Keep the site's files together in one folder.
2.  Include `index.html`.
3.  If using a favicon, include `favicon.png` in the same deployed
    folder and ensure the `<link rel="icon">` path in the HTML matches
    its filename.
4.  Drag the complete folder (or a ZIP containing the site files at its
    root) into Netlify's manual deploy area.

Each manual deployment should contain the complete set of files the site
needs. Uploading only `index.html` will not include a separate favicon
or other external assets.

### GitHub-connected deployment

1.  Push the project files to a GitHub repository.
2.  In Netlify, choose **Add new site → Import an existing project**.
3.  Connect GitHub and select the repository.
4.  Leave the build command empty for this plain HTML/CSS/JavaScript
    project.
5.  Set the publish directory to the repository root (or the folder
    containing `index.html`).
6.  Deploy. Future pushes to the connected branch can trigger new
    deployments.

## Privacy and security

-   A public GitHub repository makes its source code visible. Do not
    commit passwords, private keys, finance exports or private user
    data.
-   The Supabase Project URL and publishable/anon key can be present in
    browser code when database access is correctly protected by RLS.
-   Never expose the Supabase service-role key or any secret key.
-   Enable RLS and test that each user can access only their own
    records.
-   Do not rely on hiding the Netlify URL as access control. Anyone with
    the URL may be able to open the app; authentication and database
    policies protect account data.
-   Disabling email confirmation is convenient for a small trusted group
    but removes email ownership verification.
-   Keep backups of important data and test changes with non-production
    accounts before deploying.

## Scope and possible future improvements

Wallie is a personal-use project that is evolving with its needs. The
current implementation is a single HTML file with embedded CSS and
JavaScript, and stores each user's finance state as a JSON payload. This
keeps setup simple, but Wallie is not intended to be a full accounting
system or a replacement for professional financial advice.

Possible future improvements: - More granular database tables and
reporting. - Recurring transaction support. - More detailed data import
and backup/restore tools. - Customisable categories and additional
reporting. - Further accessibility and mobile usability refinements.

## A note from the creator

Wallie wasn't built to solve everyone's financial planning needs. It
began with a much smaller, more personal thought: *I wish I had a simple
place to manage my own everyday money.*

So I made one.

The features, workflows and little details come from things I wanted in
my own daily routine. Building Wallie has been a way to turn that
everyday need into something useful, and hopefully something that
other people close to me can enjoy using too.

If it helps someone feel a little more organised and a little more in
control of their money, that's a lovely bonus.

------------------------------------------------------------------------

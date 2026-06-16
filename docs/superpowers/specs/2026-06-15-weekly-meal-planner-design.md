# Weekly Meal Planner — Design Spec

**Date:** 2026-06-15
**Platform:** iOS (SwiftUI), iPhone-first, runs on iPad
**Status:** Approved design, pre-implementation

## 1. Purpose

A simple app for planning **dinner only**, one meal per day, across a Monday–Sunday
week. The user can add a meal (title, notes, tappable link), mark a day as takeout
(Seamless) or eating-out (Resy), drag meals between days, glance at the whole week,
and export the week to a PDF for emailing, AirDrop, or printing.

Non-goals: breakfast/lunch, multiple meals per day, recipes/shopping lists,
multi-user sharing, accounts. Days never reorder.

## 2. Architecture

- **Pattern:** MVVM with SwiftUI.
- **Persistence abstraction:** all reads/writes go through a `MealPlanRepository`
  protocol. The initial implementation is `LocalMealPlanRepository` backed by
  **SwiftData**. A future `FirebaseMealPlanRepository` can replace it with no UI
  changes. This is the key forward-looking decision: the UI and view models depend
  only on the protocol.
- **Scope of data in memory:** only three weeks exist at any time — **last week,
  this week, next week** — derived from today's date.

## 3. Data Model

### WeekPlan
- Keyed by `weekStart: Date` (the Monday, normalized to start-of-day).
- Holds 7 `DayPlan`s (Mon–Sun, fixed order, never reordered).
- Holds `unassigned: [Meal]` — the Unassigned tray for this week.

### DayPlan
- `weekday: Weekday` (`.monday` … `.sunday`) — fixed identity, drives position.
- `content: DayContent` — exactly one of:
  - `.empty`
  - `.meal(Meal)`
  - `.takeout(note: String?)` — Seamless quick action
  - `.diningOut(note: String?)` — Resy quick action

### Meal
- `id: UUID`
- `title: String` (required)
- `notes: String` (optional, may be empty)
- `link: URL?` (optional tappable link, e.g. a recipe)

The Unassigned tray holds `Meal` values only (quick-action states are not stored
there — see §4).

## 4. Interactions

### Add / edit a meal
- Tapping an `.empty` day, or an existing `.meal` day, opens **`MealEditorView`** as
  a sheet with fields: title, notes, link.
- Saving sets that day's content to `.meal(Meal)`.

### Quick actions
- Each day card exposes **Takeout** and **Eating out** quick actions (e.g. via a
  menu or buttons on the card).
- Takeout sets content to `.takeout`; Eating out sets `.diningOut`. Each may carry
  an optional short note.

### Drag and drop
- Only `.meal` content is **draggable** — between days, and to/from the Unassigned
  tray. Days themselves never reorder.
- **Drop onto an occupied day (bump rule):**
  - If the target day holds a `.meal`, that meal is **bumped to the Unassigned
    tray**; the dragged meal takes the slot.
  - If the target day holds a quick action (`.takeout`/`.diningOut`), it is simply
    **cleared** (set the dragged meal as content). Quick actions are one tap to
    redo, so they are not preserved in the tray.
- Dragging a tray meal onto a day follows the same bump rule. Dragging a day's meal
  to the tray leaves that day `.empty`.

### Week navigation
- Switch between last / this / next week via a segmented control (and/or horizontal
  swipe). The 7 weekday rows stay in fixed Mon–Sun order in every week.

### Deep links
- A meal's `link` opens in the browser when tapped.
- **Takeout** day → open Seamless: try the native app URL scheme first, fall back to
  the Seamless website if the app is not installed.
- **Eating out** day → open Resy: try the native app URL scheme first, fall back to
  the Resy website.
- Centralized in a **`DeepLinkLauncher`** helper.

## 5. PDF Export

- Exports the **currently viewed week**.
- Renders the week layout to PDF via `ImageRenderer` / a PDF renderer.
- Presents the iOS **share sheet**, which provides email, AirDrop, and print for
  free.
- Encapsulated in a **`PDFExporter`** helper.

## 6. Visual Design

- White background, black text.
- Calming **light-blue** accents on cards, primary buttons, and drag-highlight
  states.
- Clean, glanceable week view: each weekday is a labeled card showing its content
  (meal title, or a takeout/dining badge, or an empty add affordance).

## 7. Components

| Component | Responsibility |
|---|---|
| `WeekPlannerView` | Top-level week view; week navigation; hosts day cards + tray |
| `DayCardView` | Renders one weekday's content; add/quick-action affordances; drag source/target |
| `UnassignedTrayView` | Shows bumped/staged meals; drag source/target |
| `MealEditorView` | Sheet for creating/editing a meal (title, notes, link) |
| `PDFExporter` | Renders the current week to PDF and presents the share sheet |
| `DeepLinkLauncher` | Opens meal links and Seamless/Resy with app→web fallback |
| `MealPlanRepository` | Protocol for load/save of weeks; `LocalMealPlanRepository` (SwiftData) is the first impl |
| `WeekPlannerViewModel` | Holds the active week, applies edits/drag rules, talks to the repository |

## 8. Future Work (out of scope for v1)

- `FirebaseMealPlanRepository` for cloud persistence / cross-device sync.
- Weeks beyond the last/this/next window.

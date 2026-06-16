# Weekly Meal Planner Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a SwiftUI iOS app to plan one dinner per day across last/this/next week, with draggable meals, takeout/dining quick actions, deep links, and PDF export via the share sheet.

**Architecture:** MVVM. Pure-Swift domain layer (models + mutation rules + date math) is unit-tested in isolation. UI depends only on a `MealPlanRepository` protocol; the v1 impl is SwiftData-backed. XcodeGen generates the project from `project.yml`.

**Tech Stack:** Swift 6.3, SwiftUI, SwiftData, XcodeGen, XCTest, iOS 18+ simulator.

---

### Task 1: Scaffold the Xcode project

**Files:**
- Create: `project.yml`
- Create: `Sources/MealPlannerApp.swift`
- Create: `Sources/ContentPlaceholderView.swift`
- Create: `Resources/Info.plist` (via XcodeGen defaults)

- [ ] **Step 1: Write `project.yml`** defining a single iOS app target `MealPlanner` (bundle id `com.gemma.mealplanner`), deployment target 18.0, sources `Sources/`, plus a unit-test target `MealPlannerTests` with sources `Tests/`. Include `LSApplicationQueriesSchemes` for `seamless` and `resy`.
- [ ] **Step 2:** Minimal `@main` App rendering a placeholder view.
- [ ] **Step 3: Generate + build.** Run `xcodegen generate` then `xcodebuild -project MealPlanner.xcodeproj -scheme MealPlanner -destination 'platform=iOS Simulator,name=iPhone 16' build`. Expected: BUILD SUCCEEDED.
- [ ] **Step 4: Commit.**

---

### Task 2: Domain models + week date math

**Files:**
- Create: `Sources/Domain/Weekday.swift`, `Meal.swift`, `DayContent.swift`, `DayPlan.swift`, `WeekPlan.swift`, `WeekProvider.swift`
- Test: `Tests/WeekProviderTests.swift`

- [ ] **Step 1: Failing tests** — `WeekProvider.weekStart(for:)` returns the Monday 00:00 for any date; `relativeWeeks(around:)` returns 3 week-start dates (last, this, next) 7 days apart with `this` = Monday of the given date's week.
- [ ] **Step 2:** Run tests, verify fail.
- [ ] **Step 3:** Implement models:
  - `enum Weekday: Int, CaseIterable, Codable { case monday…sunday; var label: String }`
  - `struct Meal: Identifiable, Codable, Equatable { id: UUID = UUID(); title; notes; link: URL? }`
  - `enum DayContent: Codable, Equatable { case empty; case meal(Meal); case takeout(note: String?); case diningOut(note: String?) }`
  - `struct DayPlan: Codable, Equatable { weekday: Weekday; content: DayContent }`
  - `struct WeekPlan: Codable, Equatable { weekStart: Date; days: [DayPlan] (7, Mon–Sun); unassigned: [Meal]; static func empty(weekStart:) }`
  - `WeekProvider` using a `Calendar` with `firstWeekday = 2` (Monday).
- [ ] **Step 4:** Run tests, verify pass. **Step 5:** Commit.

---

### Task 3: Mutation rules (add, quick actions, drag/bump)

**Files:**
- Create: `Sources/Domain/WeekPlanMutations.swift` (methods on `WeekPlan`)
- Test: `Tests/WeekPlanMutationsTests.swift`

- [ ] **Step 1: Failing tests** covering:
  - `setMeal(_:on:)` sets `.meal` on a weekday.
  - `setTakeout(note:on:)` / `setDiningOut(note:on:)` set quick actions.
  - `clear(_ weekday:)` → `.empty`.
  - `moveMeal(from:to:)` between two weekdays: if target holds `.meal`, target meal is appended to `unassigned`; if target holds a quick action, it is dropped (not preserved); source becomes `.empty`.
  - `moveMealFromTray(mealID:to:)`: removes from `unassigned`, applies same bump rule.
  - `moveMealToTray(from weekday:)`: appends source meal to `unassigned`, source `.empty`.
- [ ] **Step 2:** Run, fail. **Step 3:** Implement (`mutating` funcs, value semantics). **Step 4:** Run, pass. **Step 5:** Commit.

---

### Task 4: Repository protocol + SwiftData local store

**Files:**
- Create: `Sources/Data/MealPlanRepository.swift` (protocol: `func week(starting: Date) -> WeekPlan`, `func save(_ week: WeekPlan)`)
- Create: `Sources/Data/LocalMealPlanRepository.swift` (SwiftData `@Model WeekPlanRecord` storing `weekStart` + JSON-encoded payload; encode/decode `WeekPlan`)
- Test: `Tests/LocalMealPlanRepositoryTests.swift` (in-memory `ModelContainer`, round-trip save/load)

- [ ] **Step 1:** Failing round-trip test using `ModelContainer(for:configurations: isStoredInMemoryOnly: true)`. Save a week with a meal, load it, assert equal. Loading an absent week returns `WeekPlan.empty`.
- [ ] **Step 2:** Fail. **Step 3:** Implement. **Step 4:** Pass. **Step 5:** Commit.

---

### Task 5: DeepLinkLauncher

**Files:**
- Create: `Sources/Services/DeepLinkLauncher.swift`
- Test: `Tests/DeepLinkLauncherTests.swift`

- [ ] **Step 1: Failing tests** for pure URL resolution (no UIApplication): `appURL(for: .seamless) == URL("seamless://")`, `webURL(for: .seamless) == URL("https://www.seamless.com")`, same for `.resy` (`resy://`, `https://resy.com`). A `target` enum `{ seamless, resy }`.
- [ ] **Step 2:** Fail. **Step 3:** Implement resolver + an `open(_:)` that tries `UIApplication.shared.open(appURL)` with completion fallback to `webURL`. **Step 4:** Pass. **Step 5:** Commit.

---

### Task 6: ViewModel

**Files:**
- Create: `Sources/ViewModels/WeekPlannerViewModel.swift` (`@Observable`)
- Test: `Tests/WeekPlannerViewModelTests.swift` (inject a fake in-memory repository)

- [ ] **Step 1: Failing tests:** init loads `this` week; `selectWeek(.last/.this/.next)` swaps the active `WeekPlan`; editing routes through mutations and persists via the injected repository (assert repository received a save). Use a `FakeRepository` conforming to the protocol.
- [ ] **Step 2:** Fail. **Step 3:** Implement: holds `weeks: [Date]` (3), `selectedIndex`, `activeWeek`, wraps mutation funcs + saves. **Step 4:** Pass. **Step 5:** Commit.

---

### Task 7: Theme + UI views (build-verified)

**Files:**
- Create: `Sources/UI/Theme.swift` (light-blue accents, white bg, black text)
- Create: `Sources/UI/MealEditorView.swift`, `DayCardView.swift`, `UnassignedTrayView.swift`, `WeekPlannerView.swift`
- Modify: `Sources/MealPlannerApp.swift` to host `WeekPlannerView` with the SwiftData container.

- [ ] **Step 1:** `Theme` constants (`Color.accentBlue` ~ `#AED9F0`/system blue tint, card background, etc.).
- [ ] **Step 2:** `MealEditorView` sheet (title/notes/link `TextField`s; Save/Cancel).
- [ ] **Step 3:** `DayCardView`: weekday label + content rendering (meal title/notes, takeout/dining badge with deep-link button, or empty add affordance); context menu with Add / Takeout / Eating out / Clear; `draggable`/`dropDestination` for meals.
- [ ] **Step 4:** `UnassignedTrayView`: horizontal list of tray meals, drag source + drop destination.
- [ ] **Step 5:** `WeekPlannerView`: segmented week picker (Last/This/Next), vertical list of 7 `DayCardView`s, tray, toolbar Export (PDF) button.
- [ ] **Step 6: Build** for simulator. Expected BUILD SUCCEEDED. **Step 7:** Commit.

---

### Task 8: PDF export + share sheet

**Files:**
- Create: `Sources/Services/PDFExporter.swift` (render a SwiftUI week summary via `ImageRenderer` → PDF `Data`/temp URL)
- Create: `Sources/UI/ShareSheet.swift` (`UIViewControllerRepresentable` over `UIActivityViewController`)
- Modify: `WeekPlannerView` to present the share sheet with the exported PDF.

- [ ] **Step 1:** `PDFExporter.makePDF(for: WeekPlan) -> URL` rendering a print-friendly week view to a paged PDF in the temp dir.
- [ ] **Step 2:** Wire the toolbar Export button → generate PDF → present `ShareSheet` (email/AirDrop/print).
- [ ] **Step 3: Build** for simulator. Expected BUILD SUCCEEDED. **Step 4:** Commit.

---

### Task 9: Full test + smoke run

- [ ] **Step 1:** `xcodebuild test -project MealPlanner.xcodeproj -scheme MealPlanner -destination 'platform=iOS Simulator,name=iPhone 16'`. Expected: all tests pass.
- [ ] **Step 2:** Launch in the booted simulator, confirm the week renders. **Step 3:** Commit any fixes.

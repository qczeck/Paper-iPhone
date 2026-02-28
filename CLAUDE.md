# Paper iPhone - Execution Plan

> A printable Paper Phone for iOS that helps you take a break from your digital world.
> Recreating Google's experimental Paper Phone Android app for 2026 and iOS.

## Project Overview

Paper iPhone generates a personalized, printable PDF booklet containing the key information you need for the day — contacts, calendar events, maps, weather, tasks, notes, photos, and fun "paper apps." Users select what to include, the app renders a foldable A4 booklet, and they print it via AirPrint or save as PDF. The goal: encourage intentional time away from screens.

## Reference

- **Original Android app**: [github.com/specialprojects-experiments/paperphone](https://github.com/specialprojects-experiments/paperphone)
- **Project website**: [specialprojects.studio/project/paper-phone](https://specialprojects.studio/project/paper-phone/)
- **Original stack**: Kotlin, MVVM, Room, Google APIs, Android PrintManager
- **Original layout**: A4 landscape, 300 DPI, 8 module grid per page, foldable booklet

---

## Tech Stack (iOS 2026)

| Layer | Technology |
|-------|-----------|
| UI Framework | SwiftUI (iOS 17+) |
| Architecture | MVVM with @Observable |
| PDF Generation | Core Graphics / UIGraphicsPDFRenderer |
| Calendar | EventKit |
| Contacts | Contacts framework |
| Maps | MapKit + MKMapSnapshotter |
| Weather | WeatherKit |
| Location | Core Location |
| Tasks/Reminders | EventKit (Reminders) |
| Photos | PhotosUI (PHPickerViewController) |
| Printing | UIPrintInteractionController (AirPrint) |
| Persistence | SwiftData or UserDefaults |
| Networking | URLSession (minimal, mainly for maps) |

---

## Architecture

```
PaperPhone/
├── App/
│   ├── PaperPhoneApp.swift              # @main App entry
│   └── AppState.swift                    # Global observable state
├── Models/
│   ├── Contact.swift                     # Contact model
│   ├── CalendarEvent.swift               # Calendar event model
│   ├── TaskItem.swift                    # Task/reminder model
│   ├── WeatherForecast.swift             # Weather data model
│   ├── MapRoute.swift                    # Map/directions model
│   └── PaperApp.swift                    # Paper app type enum
├── Services/
│   ├── CalendarService.swift             # EventKit calendar access
│   ├── ContactsService.swift             # Contacts framework access
│   ├── RemindersService.swift            # EventKit reminders access
│   ├── WeatherService.swift              # WeatherKit integration
│   ├── LocationService.swift             # Core Location
│   ├── MapSnapshotService.swift          # MKMapSnapshotter
│   └── PhotoService.swift               # Photo picker handling
├── PDF/
│   ├── PDFGenerator.swift                # Main PDF orchestrator
│   ├── PDFLayout.swift                   # Page layout constants & grid
│   ├── PDFModule.swift                   # Protocol for all modules
│   ├── Modules/
│   │   ├── FrontModule.swift             # Cover page "{NAME}'S PHONE"
│   │   ├── CalendarModule.swift          # Today's events
│   │   ├── ContactsModule.swift          # Selected contacts + numbers
│   │   ├── TasksModule.swift             # Reminders with checkboxes
│   │   ├── WeatherModule.swift           # Weather forecast
│   │   ├── MapModule.swift               # Directions map
│   │   ├── PhotoModule.swift             # Selected photo (grayscale)
│   │   ├── NotesModule.swift             # Dot grid notepad
│   │   └── PaperAppModule.swift          # Selected paper app artwork
│   └── FoldingGuide.swift                # Folding instruction marks
├── Views/
│   ├── HomeView.swift                    # Main module selection screen
│   ├── Components/
│   │   ├── ModuleCard.swift              # Toggleable module card
│   │   └── SectionHeader.swift           # Section header
│   ├── ModuleViews/
│   │   ├── ContactPickerView.swift       # Contact selection
│   │   ├── CalendarPickerView.swift      # Calendar selection
│   │   ├── TaskPickerView.swift          # Reminder list selection
│   │   ├── MapInputView.swift            # Origin/destination input
│   │   ├── PhotoPickerView.swift         # Photo selection
│   │   └── PaperAppPickerView.swift      # Paper app selection
│   ├── PreviewView.swift                 # PDF preview before print
│   ├── PrintView.swift                   # Print/save options
│   ├── OnboardingView.swift              # First-launch onboarding
│   ├── SettingsView.swift                # Name, preferences
│   └── FoldingInstructionsView.swift     # How to fold the booklet
├── Resources/
│   ├── Assets.xcassets/                  # App icons, images
│   ├── Fonts/                            # Varela Regular (or similar)
│   ├── PaperApps/                        # Paper app artwork assets
│   └── Lottie/                           # Animations (optional)
└── Extensions/
    ├── Color+Extensions.swift
    ├── Canvas+Extensions.swift           # Drawing helpers
    └── Date+Extensions.swift
```

---

## Modules (Matching Original)

### Core Information Modules
1. **Front Cover** — "{NAME}'S PHONE" + date. Always included.
2. **Calendar** — Today's events from selected calendars (up to 6). Rotated 180°.
3. **Contacts** — Selected favorite contacts with phone numbers. Rotated 180°.
4. **Tasks** — Reminders/to-dos with checkboxes (up to 9). Not rotated.
5. **Weather** — 3-slot forecast (morning/afternoon/evening). Not rotated.
6. **Maps** — Static map image with directions A→B. Full page 2. Rotated 180°.
7. **Photos** — User-selected photo, rendered grayscale. Not rotated.
8. **Notes** — Dot grid notepad for handwriting. Not rotated.

### Paper Apps (Choose One)
- Origami patterns (pigeon, etc.)
- Recipes template
- Phrasebook template
- Conversion charts
- Puzzle/game pages

### Special
- **Contactless card slot** — Dashed fold lines for inserting a payment card.

---

## PDF Layout Specification

### Page 1: Module Grid (A4 Landscape)
```
┌─────────────┬─────────────┬─────────────┬─────────────┐
│             │             │             │             │
│  Module 0   │  Module 1   │  Module 2   │  Module 3   │
│  (Front)    │  (Calendar) │  (Contacts) │  (Weather)  │
│             │             │             │             │
├─────────────┼─────────────┼─────────────┼─────────────┤
│             │             │             │             │
│  Module 4   │  Module 5   │  Module 6   │  Module 7   │
│  (Tasks)    │  (Photo)    │  (Notes)    │  (PaperApp) │
│             │             │             │             │
└─────────────┴─────────────┴─────────────┴─────────────┘
```

- Module cell: ~154 × 242 points at 300 DPI
- Page margins: 28pt all sides
- Folding hint markers at fold lines
- Modules 1, 2 rotated 180° (readable when folded)

### Page 2 (Optional): Map
- Full half-page map with directions
- Rotated 180° for folding

### Page 3 (Optional): Contactless
- Dashed fold lines indicating card slot

### Folding
The printed sheet folds accordion-style into a pocket booklet. Each panel becomes a "page" of the paper phone. Fold marks guide the user.

---

## Execution Phases

### Phase 0: Project Setup ✅
- [x] Initialize Xcode project structure
- [x] Set up git repo (git@github.com:qczeck/Paper-iPhone.git)
- [x] Create CLAUDE.md plan
- [x] Initial commit

### Phase 1: Core App Shell
- [ ] Create SwiftUI app entry point
- [ ] Build HomeView with module grid (9 toggleable cards)
- [ ] Implement AppState (@Observable) for module selection
- [ ] Add navigation structure
- [ ] Build ModuleCard component (toggleable, with icon and label)
- [ ] Settings screen (user name input)
- [ ] Onboarding flow (name entry, permissions explanation)

### Phase 2: Data Services
- [ ] CalendarService — request permission, fetch today's events via EventKit
- [ ] ContactsService — request permission, fetch contacts via Contacts framework
- [ ] RemindersService — request permission, fetch reminders via EventKit
- [ ] WeatherService — fetch forecast via WeatherKit
- [ ] LocationService — current location via Core Location
- [ ] MapSnapshotService — generate static map via MKMapSnapshotter
- [ ] PhotoService — photo picker integration

### Phase 3: Module Selection UIs
- [ ] CalendarPickerView — select which calendars to include
- [ ] ContactPickerView — search and select favorite contacts
- [ ] TaskPickerView — select reminder lists
- [ ] MapInputView — enter origin and destination
- [ ] PhotoPickerView — select a photo from library
- [ ] PaperAppPickerView — browse and select paper app

### Phase 4: PDF Generation Engine
- [ ] Define PDFModule protocol (draw, isRotated, setupData)
- [ ] Implement PDFLayout constants (A4, margins, grid positions)
- [ ] Implement PDFGenerator (orchestrate modules → PDF pages)
- [ ] Implement each module's PDF rendering:
  - [ ] FrontModule (name + date)
  - [ ] CalendarModule (events list)
  - [ ] ContactsModule (names + phone numbers)
  - [ ] TasksModule (checklist with checkboxes)
  - [ ] WeatherModule (forecast slots with icons)
  - [ ] MapModule (static map image)
  - [ ] PhotoModule (grayscale photo)
  - [ ] NotesModule (dot grid)
  - [ ] PaperAppModule (artwork from assets)
  - [ ] PlaceholderModule (empty dot grid for deselected)
- [ ] Add folding guide markers
- [ ] Contactless card slot rendering (dashed lines)

### Phase 5: Preview & Print
- [ ] PDFPreviewView — render PDF pages in a scrollable preview
- [ ] Print via UIPrintInteractionController (AirPrint)
- [ ] Save as PDF to Files app (UIDocumentPickerViewController)
- [ ] Share sheet integration

### Phase 6: Polish & Paper Apps
- [ ] Paper app artwork assets (origami, recipes, etc.)
- [ ] Folding instructions view (step-by-step visual guide)
- [ ] App icon design
- [ ] Launch screen
- [ ] Haptic feedback on interactions
- [ ] Smooth animations for module toggles
- [ ] Dark mode support for the app UI
- [ ] Accessibility (VoiceOver labels, Dynamic Type)

### Phase 7: Testing & Refinement
- [ ] Test on real printer (verify fold alignment)
- [ ] Test all permission flows (denied, restricted, authorized)
- [ ] Test with no data (empty calendars, no contacts)
- [ ] Edge cases (long names, many events, no weather data)
- [ ] Performance testing (PDF generation speed)
- [ ] Memory usage (photo handling)

---

## Key Implementation Notes

### PDF Rendering Approach
Use `UIGraphicsPDFRenderer` with A4 page size (595.28 × 841.89 points). Each module draws into its designated grid cell using Core Graphics context. Modules that need rotation apply `CGContext.rotate(by:)` transforms.

### Permissions Strategy
Request permissions lazily — only when the user enables a module that requires them. Use iOS permission dialogs with clear usage descriptions. Gracefully handle denied permissions by showing inline messages.

### Data Flow
```
User toggles module ON
  → Service requests permission (if needed)
  → Service fetches data
  → User customizes selection (e.g., picks contacts)
  → AppState stores selection
  → PDFGenerator reads AppState
  → Each module's setupData() prepares content
  → Each module's draw() renders to PDF canvas
  → Preview shows result
  → User prints or saves
```

### Fonts
The original uses Varela Regular. We'll bundle it or use a similar system font (SF Pro Rounded as fallback). All text rendered in grayscale for optimal print quality.

### Grayscale
All content renders in grayscale (black, white, grays) for clean printing on any printer. Photos get a saturation-zero color filter.

---

## Commit Strategy
- Phase 0: "Initial project setup with execution plan"
- Phase 1: "Add core app shell with home view and navigation"
- Phase 2: "Add data services (calendar, contacts, weather, etc.)"
- Phase 3: "Add module selection UIs"
- Phase 4: "Implement PDF generation engine with all modules"
- Phase 5: "Add PDF preview, print, and share functionality"
- Phase 6: "Add paper apps, polish, and folding instructions"
- Phase 7: "Testing and refinement"

Smaller commits within phases as appropriate.

---

## Open Questions / Decisions
- **Tasks source**: Use iOS Reminders (EventKit) since there's no Google Tasks on iOS. Could also add Apple Notes integration.
- **Maps**: MKMapSnapshotter for static map images. May need to investigate directions overlay rendering.
- **WeatherKit**: Requires Apple Developer Program membership and entitlement. Fallback to a free weather API if needed.
- **Paper app artwork**: Need to create or source foldable paper app designs. Original used origami patterns.
- **Contactless card slot**: May be less relevant in iOS ecosystem (Apple Pay). Consider replacing with Apple Wallet QR code.

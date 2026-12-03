# Plan

## Approach

I will build the Catinder app using UIKit, MVC, and SnapKit.

- **Model:** use the existing `Cat`, `CatService`, and `FixtureCatService`. I will keep the supplied fixture interfaces, data, and behaviour unchanged. I will create a `FavoritesStore` to manage saved cats and use `UserDefaults` with `Codable` for persistence.
- **View:** use UIKit components such as `UIImageView`, `UILabel`, `UIButton`, `UIActivityIndicatorView`, and `UITableView`. SnapKit will be used for layout constraints.
- **Controller:** use `DiscoveryViewController` and `FavoritesViewController` to manage screen states, user interactions, and navigation through `UITabBarController`.

One shared `FavoritesStore` instance will be passed to both screens so the app uses the same data source. `SceneDelegate` will configure the dependencies, create a new fixture service for each app launch, and handle the `CATINDER_SCENARIO` and `CATINDER_RESET` environment variables. Favorites will only be cleared on an explicit reset, not on a normal relaunch.

The app will launch on the Discovery screen and load the first cat using `async/await`. The screen will support loading, success, and error states. While loading, cat content will be hidden, action buttons will be disabled as appropriate, and navigation will remain available. I will prevent overlapping requests and keep UI updates on the main actor. Next and Retry will use the same service instance, and returning to Discovery will not start a new request.

The Favorites screen will display saved cats in a table view, preserve their insertion order, prevent duplicate IDs, and allow removal. Removing and saving a cat again will append it to the end of the list. I will persist the complete saved cat data and restore it after relaunch.

For accessibility, I will add the required identifiers, accessibility values, meaningful labels, and Dynamic Type-compatible text. I will keep the existing Xcode project, scheme, and test targets unchanged in structure and reserve the `HW4GradingTests` filename and class for the grader.

## Milestones

- [x] Create and clone the repository, verify the Xcode environment, and run the starter tests.
- [ ] Configure SnapKit and create the Discovery and Favorites screens with tab bar navigation.
- [ ] Implement Discovery loading, success, and error states.
- [ ] Implement asynchronous cat loading, Next, and Retry using the existing fixture service.
- [ ] Create a shared `FavoritesStore` with duplicate prevention, insertion order, and removal.
- [ ] Build the Favorites screen using `UITableView`, including an empty state and removal buttons.
- [ ] Implement local persistence and handle the launch environment variables.
- [ ] Add all required accessibility identifiers and values.
- [ ] Add meaningful unit and UI tests, including failure recovery and persistence cases.
- [ ] Implement the optional breed filtering functionality after the base requirements are complete.
- [ ] Run local verification and review GitHub Actions results.
- [ ] Review the final Git diff, documentation, and submission evidence.
- [ ] Complete `AGENT_WORKLOG.md` with AI tool usage, reviewed recommendations, local test results, and GitHub Actions evidence.

## Verification Plan

I will test the following:

1. The app launches on Discovery, shows the loading indicator, hides cat content, and disables the relevant actions while a request is pending. Navigation remains available.
2. The first successful request displays Milo and the corresponding fixture image. Next cycles through Luna, Leo, and Milo.
3. The `fail-first` scenario displays an error, and Retry successfully loads Milo using the same service instance. Overlapping requests are prevented.
4. Favorites displays an empty state, prevents duplicates, preserves insertion order, and supports removal and re-adding. Switching screens preserves the current cat and favorites without starting another request.
5. Saved cats and their displayed data survive relaunch. Removed cats remain removed, and `CATINDER_RESET=1` clears persisted favorites.
6. The required accessibility identifiers and values match the grading contract, and available controls are hittable.
7. If the bonus is implemented, breed filtering returns the correct sequence for All, Tabby, and Siamese. Next and Retry respect the active filter, the selection survives relaunch, reset restores All, and filtering does not change favorites.

I will keep the existing starter tests unchanged and add my own meaningful unit and UI tests.

The initial verification was completed on 3 December 2026 using Xcode 26.3 and the iPhone 17 simulator with iOS 26.3. Both starter tests (`testStarterApplicationLaunches` and `testFixtureCyclesOffline`) passed with zero failures.

The final verification command will be:

```bash
xcodebuild \
  -project Catinder.xcodeproj \
  -scheme Catinder \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  -derivedDataPath /tmp/catinder-derived \
  -parallel-testing-enabled NO \
  test
```

Then I will confirm that the GitHub Actions run for the pushed commit is green.

## Scope

My first priority is to complete all 12 base points with a simple and maintainable implementation. The optional breed filtering bonus (4 points) will be considered afterwards. The app will work offline using the provided fixture service without requiring a live API.

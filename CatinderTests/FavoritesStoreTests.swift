import XCTest
@testable import Catinder

final class FavoritesStoreTests: XCTestCase {
    @MainActor
    func testNewStoreIsEmpty() async {
        let store = FavoritesStore()
        XCTAssertTrue(store.cats.isEmpty)
    }

    @MainActor
    func testAddingCatsPreservesInsertionOrderAndCompleteData() async {
        let store = FavoritesStore()
        let cats = FixtureCatService.cats
        store.add(cats[2])
        store.add(cats[0])
        store.add(cats[1])
        XCTAssertEqual(store.cats, [cats[2], cats[0], cats[1]])
    }

    @MainActor
    func testAddingDuplicateIDDoesNotReplaceOrReorderOriginalCat() async {
        let store = FavoritesStore()
        let cats = FixtureCatService.cats
        let duplicate = Cat(
            id: cats[0].id,
            breedID: cats[1].breedID,
            breedName: cats[1].breedName,
            imageName: cats[1].imageName
        )
        store.add(cats[0])
        store.add(cats[1])
        store.add(duplicate)
        store.add(cats[0])
        XCTAssertEqual(store.cats, [cats[0], cats[1]])
    }

    @MainActor
    func testRemovingAndReaddingAppendsCatAndUnknownRemovalIsHarmless() async {
        let store = FavoritesStore()
        let cats = FixtureCatService.cats
        cats.forEach { store.add($0) }
        store.remove(id: "unknown")
        XCTAssertEqual(store.cats, cats)
        store.remove(id: cats[1].id)
        XCTAssertEqual(store.cats, [cats[0], cats[2]])
        store.add(cats[1])
        XCTAssertEqual(store.cats, [cats[0], cats[2], cats[1]])
    }
}

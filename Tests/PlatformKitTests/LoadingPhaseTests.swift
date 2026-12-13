import PlatformKit
import Testing

@Suite("LoadingPhase")
struct LoadingPhaseTests {
    @Test func exposesLoadingAndLoadedPredicates() {
        #expect(LoadingPhase.loading.isLoading)
        #expect(!LoadingPhase.loaded.isLoading)
        #expect(LoadingPhase.loaded.isLoaded)
        #expect(!LoadingPhase.idle.isLoaded)
    }

    @Test func exposesErrorMessageOnlyForErrorPhase() {
        #expect(LoadingPhase.error("No route").errorMessage == "No route")
        #expect(LoadingPhase.idle.errorMessage == nil)
    }
}

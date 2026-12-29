import WidgetKit
import SwiftUI

@main
struct TrackMyWorkoutsWidgetsBundle: WidgetBundle {
    var body: some Widget {
        ReadinessWidget()
        WeeklyLoadWidget()
        NextWorkoutWidget()
#if !targetEnvironment(macCatalyst)
        WorkoutDynamicIslandLiveActivity()
#endif
    }
}

import WidgetKit
import SwiftUI

/// The widget extension entry point. Bundles the glanceable home-screen widget, the two dedicated
/// lock-screen widgets (circular recovery ring + rectangular recovery/RHR/HRV), and the live-HR
/// Live Activity.
@main
struct NOOPWidgetBundle: WidgetBundle {
    var body: some Widget {
        NOOPWidget()
        NOOPCircularWidget()
        NOOPRectangularWidget()
        NOOPLiveActivity()
    }
}

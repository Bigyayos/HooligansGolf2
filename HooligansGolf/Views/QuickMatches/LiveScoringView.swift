import SwiftUI

struct LiveScoringView: View {
    @State var localMatch: QuickMatch
    var onFinish: (QuickMatch) -> Void
    
    var body: some View {
        let mode = localMatch.gameMode?.name.lowercased().replacingOccurrences(of: "_", with: "-") ?? ""
        switch mode {
        case "fourball":
            AnyView(LiveScoringFourballView(match: localMatch, onFinish: onFinish))
        case "foursome":
            AnyView(LiveScoringFoursomeView(match: localMatch, onFinish: onFinish))
        case "greensome":
            AnyView(LiveScoringGreensomeView(localMatch: $localMatch, onFinish: onFinish))
        case "greensome-chapman", "chapman", "greensomechapman":
            AnyView(LiveScoringGreensomeChapmanView(localMatch: $localMatch, onFinish: onFinish))
        case "scramble":
            AnyView(LiveScoringScrambleView(localMatch: $localMatch, onFinish: onFinish))
        default:
            AnyView(LiveScoringIndividualView(match: localMatch, onFinish: onFinish))
        }
    }

    init(match: QuickMatch, onFinish: @escaping (QuickMatch) -> Void) {
        self.onFinish = onFinish
        _localMatch = State(initialValue: match)
    }
}


import SwiftUI

let size = CGSize(width: 860, height: 430)
let model = Model()
let texts = ["Meet at 14:30, room 2", "npm run build -- --watch", "https://example.com/spring-launch", "#1A6DFF"]
let clips = texts.map { Clip(text: $0) }

struct Keys: View {
    let pressed: Double
    var body: some View {
        HStack(spacing: 8) {
            ForEach(["⌃", "⌘", "V"], id: \.self) { key in
                Text(key).font(.system(size: 24, weight: .semibold)).foregroundStyle(paper)
                    .frame(width: 54, height: 54).background(ink, in: .rect(cornerRadius: 12)).scaleEffect(1 - 0.1 * pressed)
            }
        }
    }
}

MainActor.assumeIsolated {
    renderCard("Clipbar", "Find what you copied\nfive copies ago.")
    render(size: size, seconds: 9.5, still: 3, to: CommandLine.arguments[1]) { t in
        let open = ramp(t, 1.8, 0.25) * (1 - ramp(t, 6.7, 0.25))
        let query = "launch"
        model.clips = clips
        model.search = String(query.prefix(max(0, Int((t - 3.9) / 0.14))))
        if t > 7.2 { model.search = "" }
        var scene = Scene(size: size)
        scene.icons = [BarIcon(symbol: "list.clipboard", active: open > 0.1), BarIcon(symbol: "wifi"), BarIcon(symbol: "battery.75percent")]
        scene.say([(0, "Copied it.\nLost it?"), (1.8, "It's still\nhere."), (3.7, "Type to\nfind it."), (5.4, "Click.\nPaste."), (7.6, "Never saved\nto disk.")], at: t)
        scene.panel = AnyView(Panel(model: model) {})
        scene.panelX = 484
        scene.panelOpacity = open
        let row = CGPoint(x: 484 + 150, y: 46 + 126)
        scene.move([(0, CGPoint(x: 420, y: 380)), (3, CGPoint(x: 460, y: 330)), (5.2, CGPoint(x: 460, y: 330)), (6.4, row), (9, CGPoint(x: 420, y: 380))],
                   clicks: [6.55], at: t)
        let keys = ramp(t, 0.9, 0.2) * (1 - ramp(t, 2.3, 0.2))
        scene.keys = AnyView(Keys(pressed: ramp(t, 1.6, 0.1) * (1 - ramp(t, 1.9, 0.2))).opacity(keys).offset(x: 44, y: 320))
        return scene
    }
}

// BatteryView.swift
// Demonstration-only iOS-style Battery settings and usage screens.
// All battery statistics below are fictional UI demo data, not device telemetry.

import SwiftUI

private enum BatteryPalette {
    static let background = Color.black
    static let card = Color(red: 0.115, green: 0.115, blue: 0.125)
    static let muted = Color(red: 0.56, green: 0.56, blue: 0.59)
    static let blue = Color(red: 0.02, green: 0.57, blue: 1.0)
    static let green = Color(red: 0.20, green: 0.82, blue: 0.39)
    static let yellow = Color(red: 1.0, green: 0.82, blue: 0.02)
    static let separator = Color.white.opacity(0.13)
}

private struct BatteryDemoApp: Identifiable {
    let id: String
    let name: String
    let asset: String
    let percent: Int
    let screen: String
    let background: String?

    static let all: [BatteryDemoApp] = [
        .init(id: "pubg", name: "PUBG MOBILE", asset: "BatteryAppPUBG", percent: 68, screen: "4h 32m", background: "12m"),
        .init(id: "tiktok", name: "TikTok", asset: "BatteryAppTikTok", percent: 17, screen: "1h 18m", background: "8m"),
        .init(id: "swiftgram", name: "Swiftgram", asset: "BatteryAppSwiftgram", percent: 9, screen: "42m", background: "6m"),
        .init(id: "safari", name: "Safari", asset: "BatteryAppSafari", percent: 6, screen: "31m", background: nil),
        .init(id: "happ", name: "Happ", asset: "BatteryAppHapp", percent: 11, screen: "24m", background: "2h 10m"),
        .init(id: "whatsapp", name: "WhatsApp", asset: "BatteryAppWhatsApp", percent: 5, screen: "26m", background: "9m"),
        .init(id: "Files", name: "Files", asset: "BatteryAppFiles", percent: 3, screen: "12m", background: "1m")
    ]
}

private enum BatteryWeek {
    static let values: [CGFloat] = [266, 191, 258, 241, 196, 228, 225, 183]
    static func date(_ i: Int) -> Date { Calendar.current.date(byAdding: .day, value: i - 7, to: .now) ?? .now }
    static func text(_ i: Int, _ format: String) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_GB")
        f.dateFormat = format
        return f.string(from: date(i))
    }
}

private struct BatteryCard<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 12) { content }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(BatteryPalette.card, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
            .padding(.horizontal, 16)
    }
}

private var batteryChevron: some View {
    Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Color(.tertiaryLabel))
}

private var batteryLine: some View {
    Rectangle().fill(BatteryPalette.separator).frame(height: 0.7)
}

struct BatteryView: View {
    @AppStorage("batteryPercentage") private var batteryPercentage = true
    @AppStorage("lastChargeLevel") private var lastLevel = 0
    @AppStorage("lastChargeTime") private var lastTime = 0.0
    @State private var lowPowerMode = false
    @State private var level = 0

    private func refresh() {
        UIDevice.current.isBatteryMonitoringEnabled = true
        let raw = UIDevice.current.batteryLevel
        if raw >= 0 { level = Int((raw * 100).rounded()) }
        if [.charging, .full].contains(UIDevice.current.batteryState) {
            lastLevel = level
            lastTime = Date.now.timeIntervalSince1970
        }
    }

    private func ago(_ now: Date) -> String {
        let m = max(0, Int((now.timeIntervalSince1970 - lastTime) / 60))
        return m < 60 ? "\(m)m ago" : "\(m / 60)h \(m % 60)m ago"
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            TimelineView(.periodic(from: .now, by: 60)) { context in
                VStack(alignment: .leading, spacing: 34) {
                    levelCard(context.date)
                    BatteryCard {
                        HStack(spacing: 13) {
                            IconView("com.apple.graphic-icon.display")
                            Text("Auto-Brightness")
                            Spacer()
                            batteryChevron
                        }
                        VStack(alignment: .leading, spacing: 10) {
                            batteryLine
                            Text("Auto-Brightness is currently turned off. You can save battery by turning it on.")
                                .font(.subheadline).foregroundStyle(BatteryPalette.muted)
                        }
                        .padding(.leading, 42)
                    }
                    usage(context.date)
                    settings
                }
                .padding(.vertical, 16)
            }
        }
        .background(BatteryPalette.background.ignoresSafeArea())
        .navigationTitle("Battery")
        .navigationBarTitleDisplayMode(.inline)
        .preferredColorScheme(.dark)
        .onAppear(perform: refresh)
        .onReceive(NotificationCenter.default.publisher(for: UIDevice.batteryLevelDidChangeNotification)) { _ in refresh() }
        .onReceive(NotificationCenter.default.publisher(for: UIDevice.batteryStateDidChangeNotification)) { _ in refresh() }
    }

    private func levelCard(_ now: Date) -> some View {
        BatteryCard {
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text("\(level)").font(.system(size: 34, weight: .medium))
                Text("%").font(.body.weight(.medium))
                Spacer()
                Image(systemName: "info.circle.fill").foregroundStyle(BatteryPalette.muted)
            }
            if lastTime > 0 {
                (Text("Last Charged to \(lastLevel)%: ").bold() + Text(ago(now)).foregroundColor(BatteryPalette.muted))
                    .font(.subheadline)
            } else {
                Text("Battery Level").font(.subheadline.bold())
            }
            ProgressView(value: Double(level), total: 100)
                .tint(Color(white: 0.6))
                .scaleEffect(y: 2.4)
        }
    }

    private func usage(_ now: Date) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Daily Usage").font(.headline).foregroundStyle(BatteryPalette.muted).padding(.horizontal, 32)
            BatteryCard {
                Text("You’re using a similar amount of battery today as you usually do by \(now.formatted(date: .omitted, time: .shortened)).")
                    .font(.subheadline.weight(.semibold))
                batteryLine
                HStack(spacing: 40) {
                    stat("Average", "221", BatteryPalette.muted)
                    stat("Today", "183", BatteryPalette.blue)
                }
                BatteryOverviewWeekChart().frame(height: 130)
                HStack(spacing: 6) {
                    Circle().frame(width: 8, height: 8).opacity(0.5)
                    Text("All Day")
                    Circle().frame(width: 8, height: 8)
                    Text("Daily by \(now.formatted(date: .omitted, time: .shortened))")
                }
                .font(.footnote).foregroundStyle(BatteryPalette.muted)
                Text("App and System Activity")
                    .font(.subheadline.weight(.semibold)).foregroundStyle(BatteryPalette.muted).padding(.top, 8)
                ForEach(Array(BatteryDemoApp.all.prefix(3))) { app in
                    batteryLine
                    NavigationLink { BatteryAppDetailView(app: app) } label: { BatteryAppRow(app: app, compact: true) }
                        .buttonStyle(.plain)
                }
                batteryLine
                NavigationLink { BatteryUsageDetailView() } label: {
                    HStack { Text("View All Battery Usage"); Spacer(); batteryChevron }
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func stat(_ title: String, _ value: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.subheadline.weight(.semibold))
            (Text(value).font(.title2) + Text("%").font(.footnote))
        }
        .foregroundStyle(color)
    }

    private var settings: some View {
        VStack(alignment: .leading, spacing: 10) {
            BatteryCard {
                NavigationLink { BatteryHealthDetailView() } label: {
                    HStack {
                        Text("Battery Health & Charging")
                        Spacer()
                        Text("Service").foregroundStyle(BatteryPalette.muted)
                        batteryChevron
                    }
                }
                .buttonStyle(.plain)
                batteryLine
                Toggle("Battery Percentage", isOn: $batteryPercentage)
                batteryLine
                Toggle("Low Power Mode", isOn: $lowPowerMode)
            }
            Text("iPhone will temporarily reduce some background activities, processing speed, and display refresh rate and brightness, and limit certain features such as 5G, iCloud syncing, mail fetch and more.\n\nUsage charts and health details are demo data.")
                .font(.footnote).foregroundStyle(BatteryPalette.muted).padding(.horizontal, 32)
        }
    }
}

private struct BatteryOverviewWeekChart: View {
    var body: some View {
        ZStack(alignment: .top) {
            HStack(alignment: .bottom) {
                ForEach(0..<8, id: \.self) { i in
                    VStack(spacing: 8) {
                        Capsule()
                            .fill(i == 7 ? BatteryPalette.blue : Color(white: 0.33))
                            .frame(width: 9, height: BatteryWeek.values[i] * 0.38)
                        Text(BatteryWeek.text(i, "EEEEE"))
                            .font(.footnote)
                            .foregroundStyle(i == 7 ? BatteryPalette.blue : BatteryPalette.muted)
                    }
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    Spacer(minLength: 0)
                }
                Text("Average").font(.footnote.weight(.semibold)).foregroundStyle(BatteryPalette.muted)
                    .frame(maxHeight: .infinity, alignment: .top)
            }
            batteryLine.padding(.top, 20)
        }
    }
}

private struct MiniWeekChart: View {
    private let values: [CGFloat] = [0.48, 0.75, 0.38, 0.64, 0.30, 0.53, 0.42]
    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .bottom) {
                VStack(spacing: 0) {
                    ForEach(0..<3, id: \.self) { _ in
                        Rectangle().fill(Color.white.opacity(0.13)).frame(height: 0.7)
                        Spacer(minLength: 0)
                    }
                }
                HStack(alignment: .bottom, spacing: 8) {
                    ForEach(Array(values.enumerated()), id: \.offset) { index, value in
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .fill(index == 6 ? BatteryPalette.blue : Color.white.opacity(0.22))
                            .frame(maxWidth: .infinity).frame(height: proxy.size.height * value)
                    }
                }
                Rectangle().fill(Color.white.opacity(0.14)).frame(height: 1)
            }
        }
    }
}

private struct BatteryUsageDetailView: View {
    @State private var showAllApps = false
    @State private var selectedDay = 7
    private let weekly: [CGFloat] = [0.68, 0.83, 0.48, 0.75, 0.45, 0.64, 0.43]

    // Each selected day has its own fictional app-usage snapshot.
    private var appsForSelectedDay: [BatteryDemoApp] {
        if selectedDay == 7 { return BatteryDemoApp.all }
        let pubgPercent = [56, 73, 64, 80, 51, 68, 76]
        let pubgScreen = ["4h 18m", "5h 42m", "4h 56m", "5h 51m", "4h 07m", "5h 16m", "5h 34m"]
        let pubgBackground = ["8m", "14m", "11m", "6m", "18m", "12m", "9m"]
        let perAppPercent = [
            [56, 73, 64, 80, 51, 68, 76],
            [17, 12, 19, 9, 21, 15, 13],
            [9, 7, 6, 4, 8, 5, 7],
            [6, 3, 5, 2, 4, 3, 2],
            [11, 8, 12, 7, 10, 9, 11],
            [5, 4, 3, 4, 3, 4, 3],
            [3, 2, 2, 1, 3, 2, 2]
        ]
        let perAppScreen = [
            pubgScreen,
            ["1h 18m", "54m", "1h 32m", "42m", "1h 46m", "1h 09m", "58m"],
            ["42m", "35m", "51m", "28m", "46m", "39m", "44m"],
            ["31m", "22m", "36m", "18m", "29m", "25m", "21m"],
            ["24m", "31m", "19m", "37m", "28m", "34m", "26m"],
            ["26m", "18m", "23m", "20m", "31m", "24m", "19m"],
            ["12m", "9m", "14m", "7m", "16m", "11m", "10m"]
        ]
        let perAppBackground: [[String?]] = [
            pubgBackground,
            ["8m", "12m", "6m", "15m", "9m", "11m", "7m"],
            ["6m", "4m", "8m", "5m", "7m", "6m", "4m"],
            [nil, nil, nil, nil, nil, nil, nil],
            ["2h 10m", "1h 42m", "2h 26m", "1h 55m", "2h 34m", "2h 02m", "1h 48m"],
            ["9m", "7m", "11m", "8m", "12m", "10m", "6m"],
            ["1m", "2m", "1m", "3m", "1m", "2m", "1m"]
        ]
        return BatteryDemoApp.all.enumerated().map { index, app in
            BatteryDemoApp(
                id: app.id,
                name: app.name,
                asset: app.asset,
                percent: perAppPercent[index][selectedDay],
                screen: perAppScreen[index][selectedDay],
                background: perAppBackground[index][selectedDay]
            )
        }
    }
    private let screenOn = ["11h 48m", "6h 58m", "10h 05m", "10h 12m", "8h 24m", "10h 15m", "10h 38m", "8h 30m"]
    private let screenOff = ["15m", "46m", "22m", "14m", "1h 12m", "31m", "44m", "35m"]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                Text("Daily Usage").font(.headline).foregroundStyle(BatteryPalette.muted).padding(.horizontal, 32)
                BatteryCard {
                    Text(selectedDay == 7
                         ? "You’re using a similar amount of battery today as you usually do by \(Date.now.formatted(date: .omitted, time: .shortened))"
                         : "You used \(selectedDay == 1 ? "less" : "a similar amount of") battery on \(BatteryWeek.text(selectedDay, "EEEE")) \(selectedDay == 1 ? "than you usually do." : "as you usually do.")")
                        .font(.subheadline.weight(.semibold))
                    batteryLine
                    WeeklyUsageColumns(selectedDay: $selectedDay).frame(height: 230)
                    HStack(spacing: 6) {
                        Circle().frame(width: 8, height: 8).opacity(0.5)
                        Text("All Day")
                        Circle().frame(width: 8, height: 8)
                        Text(selectedDay == 7 ? "Daily by \(Date.now.formatted(date: .omitted, time: .shortened))" : "Usage by End of Day")
                    }
                    .font(.footnote).foregroundStyle(BatteryPalette.muted)
                    BatteryTimelineChart(day: selectedDay).frame(height: 160)
                    batteryLine
                    HStack(spacing: 50) {
                        time("Screen On", screenOn[selectedDay])
                        time("Screen Off", screenOff[selectedDay])
                    }
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("App and System Activity Usage").font(.headline)
                    Text("Get an idea of how much the battery is used by app and system activity throughout the day.")
                        .font(.subheadline).foregroundStyle(BatteryPalette.muted)
                }
                .padding(.horizontal, 32)
                BatteryCard {
                    Text("Battery Usage by App").font(.subheadline).foregroundStyle(BatteryPalette.muted)
                    ForEach(showAllApps ? appsForSelectedDay : Array(appsForSelectedDay.prefix(4))) { app in
                        batteryLine
                        NavigationLink { BatteryAppDetailView(app: app, date: BatteryWeek.text(selectedDay, "d MMM yyyy")) } label: { BatteryAppRow(app: app, compact: true) }
                            .buttonStyle(.plain)
                    }
                    batteryLine
                    Button(showAllApps ? "Show Less" : "Show More") { showAllApps.toggle() }
                }
                Text("Demonstration statistics only.").font(.footnote).foregroundStyle(BatteryPalette.muted).padding(.horizontal, 32)
            }
            .padding(.vertical, 12)
        }
        .background(BatteryPalette.background.ignoresSafeArea())
        .navigationTitle("Battery Usage").navigationBarTitleDisplayMode(.inline).preferredColorScheme(.dark)
    }

    private func time(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.subheadline).foregroundStyle(BatteryPalette.muted)
            Text(value).font(.title3.weight(.medium))
        }
    }
}

private struct WeeklyUsageColumns: View {
    @Binding var selectedDay: Int

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width - 40
            let step = width / 8
            let x = step * (CGFloat(selectedDay) + 0.5)
            let right = selectedDay > 3
            ZStack(alignment: .topLeading) {
                ForEach(0..<3, id: \.self) { i in
                    let y = 80 + CGFloat(i) * 57
                    batteryLine.frame(width: width).offset(y: y)
                    Text(["300%", "150%", "0%"][i]).font(.caption).foregroundStyle(BatteryPalette.muted).offset(x: width + 6, y: y - 7)
                }
                Rectangle().fill(BatteryPalette.blue).frame(width: 1, height: 194 - BatteryWeek.values[selectedDay] * 0.38)
                    .offset(x: x)
                VStack(alignment: right ? .trailing : .leading, spacing: 0) {
                    Text("\(Int(BatteryWeek.values[selectedDay]))%").font(.title).foregroundStyle(BatteryPalette.blue)
                    Text(BatteryWeek.text(selectedDay, "d MMM yyyy")).font(.subheadline).foregroundStyle(BatteryPalette.muted)
                }
                .frame(width: 140, alignment: right ? .trailing : .leading)
                .offset(x: right ? x - 146 : x + 6)
                ForEach(0..<8, id: \.self) { i in
                    let h = BatteryWeek.values[i] * 0.38
                    Button { selectedDay = i } label: {
                        UnevenRoundedRectangle(topLeadingRadius: 5, topTrailingRadius: 5)
                            .fill(i == selectedDay ? BatteryPalette.blue : Color(white: 0.32))
                            .frame(width: step - 5, height: h)
                    }
                    .offset(x: step * CGFloat(i) + 2.5, y: 194 - h)
                    Text(BatteryWeek.text(i, "EEEEE")).font(.caption)
                        .foregroundStyle(i == selectedDay ? BatteryPalette.blue : BatteryPalette.muted)
                        .frame(width: step).offset(x: step * CGFloat(i), y: 199)
                }
                Text(BatteryWeek.text(0, "d/MM")).font(.caption).foregroundStyle(BatteryPalette.muted).offset(x: 2, y: 214)
            }
        }
    }
}

private struct BatteryTimelineChart: View {
    let day: Int
    // One token per hour: height and color (n gray, g green, r red, y yellow); "+" means charging.
    private static let days = [
        "28n 11r 0n 0n 0n 0n 23g+ 45g+ 63n 37n 17g+ 57g+ 67n 44n 19g+ 5g+ 76n 63n 47n 23n 0n 6g+ 33n 18r",
        "5g+ 80g+ 100g+ 100g+ 100g+ 100g+ 100g+ 100g+ 100g+ 100g+ 85n 57n 46n 24n 5r 5r 4g 23g+ 82g+ 71n 50n 40n 27g+ 8g+",
        "30n 22n 15n 14r 13r 12r 11r 10r 9r 25g+ 60g+ 80g+ 70n 55n 40n 30n 20n 35g+ 65g+ 50n 45n 38n 25n 15r",
        "73n 48n 27n 27n 25n 24n 22n 20r 19r 18r 17r 16g+ 40n 22n 5g+ 57n 41n 19r 9g+ 23g+ 56g+ 36n 15r 4g+",
        "44n 36n 33n 27n 15r 15r 14r 12r 8r 8r 6r 6g+ 55n 39n 18g+ 28g+ 70n 51n 24g+ 18g+ 37g+ 26g+ 73g+ 0n",
        "80n 65n 42n 23n 12r 11r 10r 6r 6r 5r 5r 5r 5r 6r 23g+ 46g+ 83n 53n 39n 19g+ 51g+ 57n 38n 21g+",
        "23g+ 31n 15g+ 63n 42n 23n 19r 19r 18r 17r 17r 16r 15r 14g+ 22g+ 22n 6g 31g+ 62g+ 57n 33n 29n 9g+ 49g+",
        "28n 4g+ 18g+ 12g+ 36y 14r 14r 13r 13r 12r 11r 6r 6r 6g+ 22g+ 29y 16r 7g+ 67y 57y 40y 27g+ 24g+ 29y"
    ]

    var body: some View {
        let limit = day == 7 ? Calendar.current.component(.hour, from: .now) : 23
        let hours = Self.days[day].split(separator: " ").map(String.init)
        VStack(spacing: 4) {
            HStack(alignment: .bottom, spacing: 2) {
                ForEach(0..<24, id: \.self) { i in
                    let t = hours[i]
                    let charging = i <= limit && t.hasSuffix("+")
                    let value = CGFloat(Double(t.prefix(while: \.isNumber)) ?? 0)
                    let code = t.first(where: \.isLetter)
                    let color: Color = code == "g" ? BatteryPalette.green : code == "r" ? .red : code == "y" ? BatteryPalette.yellow : Color(white: 0.3)
                    ZStack(alignment: .bottom) {
                        if charging { Rectangle().fill(BatteryPalette.green.opacity(0.18)).padding(.horizontal, -1) }
                        UnevenRoundedRectangle(topLeadingRadius: 2, topTrailingRadius: 2)
                            .fill(color).frame(height: i <= limit ? value : 0)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 112, alignment: .bottom)
                    .overlay(alignment: .top) {
                        if charging {
                            ZStack {
                                Rectangle().fill(BatteryPalette.green).frame(height: 4).padding(.horizontal, -1)
                                if i > 0 && hours[i - 1].hasSuffix("+") && (i < 2 || !hours[i - 2].hasSuffix("+")) {
                                    Image(systemName: "bolt.fill").font(.footnote).foregroundStyle(BatteryPalette.green)
                                }
                            }
                            .frame(height: 12).offset(y: -6)
                        }
                    }
                }
            }
            HStack(spacing: 0) {
                ForEach(["00", "06", "12", "18"], id: \.self) { Text($0).frame(maxWidth: .infinity, alignment: .leading) }
            }
            .font(.caption).foregroundStyle(BatteryPalette.muted)
        }
        .padding(.top, 8)
    }
}

private struct BatteryAppRow: View {
    let app: BatteryDemoApp
    let compact: Bool
    var body: some View {
        HStack(spacing: 13) {
            Group {
                if app.asset.isEmpty {
                    Image(systemName: "iphone").resizable().scaledToFit().padding(8).foregroundStyle(BatteryPalette.blue).background(Color.black, in: RoundedRectangle(cornerRadius: 10))
                } else {
                    Image(app.asset).resizable().scaledToFit().clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous)).overlay(RoundedRectangle(cornerRadius: 11).stroke(Color.white.opacity(0.16), lineWidth: 0.7))
                }
            }.frame(width: compact ? 28 : 48, height: compact ? 28 : 48)
                
            VStack(alignment: .leading, spacing: 3) {
                Text(app.name).font(.system(size: compact ? 16 : 17)).foregroundStyle(.white)
                Text("On screen: \(app.screen)").font(.system(size: compact ? 13 : 14)).foregroundStyle(BatteryPalette.muted)
                if let background = app.background { Text("Background: \(background)").font(.system(size: compact ? 13 : 14)).foregroundStyle(BatteryPalette.muted) }
            }
            Spacer(minLength: 4)
            Text("\(app.percent)%").font(.system(size: compact ? 14 : 17)).foregroundStyle(BatteryPalette.muted)
            Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.white.opacity(0.35))
        }.padding(.leading, 0).padding(.vertical, compact ? 0 : 17)
    }
}

private struct BatteryHealthDetailView: View {
    @State private var optimizedCharging = true

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Important Battery Message").font(.headline)
                    Text("Your battery’s health is significantly degraded. An Apple Authorised Service Provider can replace the battery to restore full performance and capacity.")
                        .font(.subheadline)
                }
                Button("Find Your Service Options") {}
            }
            Section { LabeledContent("Maximum Capacity", value: "73%") } footer: {
                Text("This is a measure of battery capacity relative to when it was new. Lower capacity may result in fewer hours of usage between charges.")
            }
            Section { Text("Peak Performance Capability") } footer: {
                Text("Built-in dynamic software and hardware systems will help counter performance impacts that may be noticed as your iPhone battery chemically ages.")
            }
            Section { Toggle("Optimised Battery Charging", isOn: $optimizedCharging) } footer: {
                Text("To reduce battery ageing, iPhone learns from your daily charging routine so it can wait to finish charging past 80% until you need to use it.\n\nDemo health values.")
            }
        }
        .navigationTitle("Battery Health & Charging")
        .navigationBarTitleDisplayMode(.inline)
        .preferredColorScheme(.dark)
    }
}

private struct BatteryAppDetailView: View {
    let app: BatteryDemoApp
    var date: String = BatteryWeek.text(7, "d MMM yyyy")
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) { Text("\(app.percent)%").font(.system(size: 32)).foregroundStyle(BatteryPalette.blue); Text(date).font(.system(size: 15)).foregroundStyle(BatteryPalette.muted) }
                        Spacer()
                    }
                    MiniWeekChart().frame(height: 95)
                    HStack { Text("M       T       W       T       F       S       S"); Spacer() }.font(.system(size: 10)).foregroundStyle(BatteryPalette.muted)
                }.padding(18).background(BatteryPalette.card, in: RoundedRectangle(cornerRadius: 22))
                VStack(alignment: .leading, spacing: 16) {
                    Text("Activity").font(.system(size: 19, weight: .semibold)).foregroundStyle(.white)
                    HStack { VStack(alignment: .leading, spacing: 5) { Text("On Screen").foregroundStyle(BatteryPalette.muted); Text(app.screen).font(.system(size: 25)).foregroundStyle(.white) }; Spacer(); VStack(alignment: .leading, spacing: 5) { Text("Background").foregroundStyle(BatteryPalette.muted); Text(app.background ?? "0m").font(.system(size: 25)).foregroundStyle(.white) } }
                    Rectangle().fill(BatteryPalette.separator).frame(height: 1)
                    Text("About Activity").font(.system(size: 16, weight: .semibold)).foregroundStyle(.white)
                    Text("On Screen is the amount of time the app was active on screen. Background is the amount of time the app was active while not on screen.")
                        .font(.system(size: 13)).foregroundStyle(BatteryPalette.muted)
                    Text("These usage values are fictional demonstration data.").font(.system(size: 12)).foregroundStyle(BatteryPalette.muted)
                }.padding(18).background(BatteryPalette.card, in: RoundedRectangle(cornerRadius: 22))
            }.padding(20)
        }.background(BatteryPalette.background.ignoresSafeArea()).navigationTitle(app.name).navigationBarTitleDisplayMode(.inline).preferredColorScheme(.dark)
    }
}

#Preview {
    NavigationStack { BatteryView() }
        .preferredColorScheme(.dark)
}

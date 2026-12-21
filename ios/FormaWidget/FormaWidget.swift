import SwiftUI
import WidgetKit

private struct Look: Decodable {
  let gym, color, ink, nextClass, emptyTitle, emptyHint, startStreak: String
  let rtl: Bool
}

private struct BookedClass: Decodable {
  let name, when: String
  let until: Double
}

private struct Streak: Decodable {
  var text: String?
  var until: Double?
}

/// What the widget shows at one moment, in finished words.
struct FormaEntry: TimelineEntry {
  let date: Date
  var head = "Forma"
  var title: String
  var detail: String
  var streak = ""
  var color = Color(red: 0x14 / 255, green: 0x28 / 255, blue: 0x43 / 255)
  var ink = Color.white
  var rtl: Bool
  fileprivate var hasClass = false

  /// For the widget gallery.
  init(sampleAt date: Date) {
    self.date = date
    let arabic = phoneIsArabic
    rtl = arabic
    head = arabic ? "الحصة القادمة" : "Next class"
    title = arabic ? "تمارين القوة" : "Strength"
    detail = arabic ? "الأربعاء · 6:30 م" : "Wed · 6:30 PM"
    streak = arabic ? "4 أسابيع ورا بعض" : "4 Weeks in a row"
    hasClass = true
  }

  /// Signed out, or the app was never opened.
  init(signedOutAt date: Date) {
    self.date = date
    let arabic = Locale.preferredLanguages.first?.hasPrefix("ar") == true
    rtl = arabic
    title = arabic ? "الحصة القادمة" : "Next class"
    detail =
      arabic
      ? "افتح Forma وسجّل الدخول لترى حصتك القادمة." : "Open Forma and sign in to see your next class."
  }

  fileprivate init(at date: Date, look: Look, classes: [BookedClass], streak saved: Streak) {
    self.date = date
    let now = date.timeIntervalSince1970 * 1000
    let next = classes.first { $0.until > now }
    head = next == nil ? look.gym : "\(look.nextClass) · \(look.gym)"
    title = next?.name ?? look.emptyTitle
    hasClass = next != nil
    detail = next?.when ?? look.emptyHint
    streak = (saved.until ?? 0) > now ? saved.text ?? "" : look.startStreak
    color = Color(hex: look.color)
    ink = Color(hex: look.ink)
    rtl = look.rtl
  }
}

struct FormaProvider: TimelineProvider {
  func placeholder(in context: Context) -> FormaEntry { FormaEntry(sampleAt: Date()) }

  /// The widget gallery shows a sample until the member's own is there.
  func getSnapshot(in context: Context, completion: @escaping (FormaEntry) -> Void) {
    let entry = entries()[0]
    completion(context.isPreview && !entry.hasClass ? FormaEntry(sampleAt: Date()) : entry)
  }

  /// One entry now and one each time a class or the streak ends; the app reloads it on every change.
  func getTimeline(in context: Context, completion: @escaping (Timeline<FormaEntry>) -> Void) {
    completion(Timeline(entries: entries(), policy: .never))
  }

  private func entries() -> [FormaEntry] {
    let now = Date()
    guard let look: Look = read("look") else { return [FormaEntry(signedOutAt: now)] }
    let classes: [BookedClass] = read("classes") ?? []
    let streak: Streak = read("streak") ?? Streak()
    let changes = (classes.map(\.until) + [streak.until ?? 0])
      .map { Date(timeIntervalSince1970: $0 / 1000) }
      .filter { $0 > now }
      .sorted()
    return ([now] + changes).map { FormaEntry(at: $0, look: look, classes: classes, streak: streak) }
  }

}

/// One saved part; nil when signed out or not loaded yet.
private func read<T: Decodable>(_ key: String) -> T? {
  guard let text = PhoneWidgetStore.defaults?.string(forKey: key) else { return nil }
  return try? JSONDecoder().decode(T.self, from: Data(text.utf8))
}

struct FormaWidgetView: View {
  let entry: FormaEntry

  var body: some View {
    let content = VStack(alignment: .leading, spacing: 4) {
      Text(entry.head).font(.caption).lineLimit(1)
      Text(entry.title).font(.title3.bold()).lineLimit(2).minimumScaleFactor(0.8)
      Text(entry.detail).font(.footnote).lineLimit(3).minimumScaleFactor(0.8)
      Spacer(minLength: 0)
      if !entry.streak.isEmpty {
        HStack(spacing: 5) {
          Image(systemName: "flame.fill").accessibilityHidden(true)
          Text(entry.streak).lineLimit(2).minimumScaleFactor(0.8)
        }
        .font(.caption.bold())
      }
    }
    .foregroundColor(entry.ink)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    // The app's language can differ from the phone's.
    .environment(\.layoutDirection, entry.rtl ? .rightToLeft : .leftToRight)

    content.card(entry.color)
  }
}

extension View {
  /// The widget's background, the way each iOS version wants it.
  @ViewBuilder fileprivate func card<Fill: ShapeStyle>(_ fill: Fill) -> some View {
    if #available(iOS 17.0, *) {
      containerBackground(fill, for: .widget)
    } else {
      padding().background(fill)
    }
  }

  /// The Lock Screen has no card; iOS 17 still asks for a background.
  @ViewBuilder fileprivate func noCard() -> some View {
    if #available(iOS 17.0, *) {
      containerBackground(Color.clear, for: .widget)
    } else {
      self
    }
  }
}

@main
struct FormaWidgets: WidgetBundle {
  var body: some Widget {
    FormaWidget()
    PassWidget()
    MonthWidget()
    PackageWidget()
    WorkoutWidget()
    ActionsWidget()
  }
}

struct FormaWidget: Widget {
  var body: some WidgetConfiguration {
    let signedOut = FormaEntry(signedOutAt: Date())
    return StaticConfiguration(kind: "FormaWidget", provider: FormaProvider()) { entry in
      ByPlace(home: FormaWidgetView(entry: entry), lock: ClassLock(entry: entry))
    }
      .configurationDisplayName(signedOut.title)
      .description(signedOut.rtl ? "حصتك القادمة وأسابيعك ورا بعض." : "Your next class and your weeks in a row.")
      .supportedFamilies(families([.systemSmall, .systemMedium], lock: .lines, .inline))
  }
}

// MARK: Lock Screen

private enum LockPlace { case circle, lines, inline }

/// The Lock Screen came to widgets with iOS 16.
private func families(_ home: [WidgetFamily], lock: LockPlace...) -> [WidgetFamily] {
  guard #available(iOS 16.0, *) else { return home }
  return home
    + lock.map { place -> WidgetFamily in
      switch place {
      case .circle: return .accessoryCircular
      case .lines: return .accessoryRectangular
      case .inline: return .accessoryInline
      }
    }
}

/// One widget, drawn for the Home Screen or for the Lock Screen.
private struct ByPlace<Home: View, Lock: View>: View {
  @Environment(\.widgetFamily) private var family
  let home: Home
  let lock: Lock

  init(home: Home, lock: Lock) {
    self.home = home
    self.lock = lock
  }

  var body: some View {
    switch family {
    case .systemSmall, .systemMedium, .systemLarge, .systemExtraLarge: home
    default: lock.noCard()
    }
  }
}

/// Up to three short lines; iOS colours them.
private struct LockLines: View {
  let head, title, detail: String
  let rtl: Bool

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      if !head.isEmpty { Text(head).font(.caption2) }
      Text(title).font(.headline).minimumScaleFactor(0.8)
      Text(detail).font(.caption).minimumScaleFactor(0.8)
    }
    .lineLimit(1)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    .environment(\.layoutDirection, rtl ? .rightToLeft : .leftToRight)
  }
}

/// A ring with a number, or an icon when `text` is nil.
private struct LockRing: View {
  let full: Double
  let text: String?
  let icon: String

  var body: some View {
    if #available(iOS 16.0, *) {
      Gauge(value: min(1, max(0, full))) {
        Image(systemName: icon)
      } currentValueLabel: {
        if let text = text {
          Text(text).minimumScaleFactor(0.5).environment(\.layoutDirection, .leftToRight)
        } else {
          Image(systemName: icon)
        }
      }
      .gaugeStyle(.accessoryCircularCapacity)
    }
  }
}

private struct ClassLock: View {
  @Environment(\.widgetFamily) private var family
  let entry: FormaEntry

  init(entry: FormaEntry) { self.entry = entry }

  var body: some View {
    // A gym without class booking has no title: its name stands in.
    let title = entry.title.isEmpty ? entry.head : entry.title
    if #available(iOS 16.0, *), family == .accessoryInline {
      Label(entry.detail.isEmpty ? title : "\(title) · \(entry.detail)", systemImage: "calendar")
    } else {
      LockLines(
        head: entry.title.isEmpty ? "" : entry.head, title: title,
        detail: entry.detail.isEmpty ? entry.streak : entry.detail, rtl: entry.rtl)
    }
  }
}

/// Opens the full-screen QR: the Lock Screen draws in one faint colour, which scanners can't read.
private struct PassLock: View {
  var body: some View {
    ZStack {
      if #available(iOS 16.0, *) { AccessoryWidgetBackground() }
      Image(systemName: "qrcode").font(.title.bold())
    }
    .accessibilityLabel(phoneIsArabic ? "كود الدخول" : "Check-in QR")
    .widgetURL(URL(string: "forma-widget://qr"))
  }
}

private struct MonthLock: View {
  let entry: PartEntry

  var body: some View {
    let count = entry.month.count
    let goal = entry.month.goal
    let shown = entry.message == nil
    LockRing(
      full: !shown ? 0 : goal == 0 ? 1 : Double(count) / Double(goal), text: shown ? "\(count)" : nil, icon: "calendar")
      .accessibilityElement(children: .ignore)
      .accessibilityLabel(entry.message ?? "\(count) \(entry.part?.label ?? "")")
  }
}

private struct WorkoutLock: View {
  @Environment(\.widgetFamily) private var family
  let entry: PartEntry

  init(entry: PartEntry) { self.entry = entry }

  var body: some View {
    let day = entry.days.first
    let total = day?.total ?? 0
    let done = day?.done ?? 0
    let sets = "\(done)/\(total)"
    let message = entry.message ?? entry.part?.stale ?? ""
    Group {
      if #available(iOS 16.0, *), family == .accessoryCircular {
        LockRing(
          full: Double(done) / Double(max(1, total)), text: total > 0 && done < total ? sets : nil,
          icon: day?.icon ?? "flame.fill")
          .accessibilityElement(children: .ignore)
          .accessibilityLabel(
            day.map { total > 0 ? "\($0.name), \(sets) \(entry.part?.setsLabel ?? "")" : $0.name } ?? message)
      } else {
        LockLines(
          head: day == nil ? "" : entry.part?.label ?? "",
          title: day?.name ?? (entry.rtl ? "تمرين النهارده" : "Today's workout"),
          // The marks keep "2/6" left to right in Arabic.
          detail: day.map { total > 0 ? "\u{2066}\(sets)\u{2069} \(entry.part?.setsLabel ?? "")" : $0.detail } ?? message,
          rtl: entry.rtl)
      }
    }
    .widgetURL(URL(string: "forma-widget://workout"))
  }
}

// MARK: Check-in QR, this month, package, workout, quick buttons

/// What the app saved for one of these widgets. Either `empty` (why there is nothing to show) or its own fields.
private struct Part: Decodable {
  var empty, color, ink, accent: String?
  // pass
  var code: String?
  var rows: [String]?
  // pass and month
  var label: String?
  // month
  var count, goal: Int?
  var until: Double?
  // package
  var name, detail, leftLabel, daysLabel: String?
  var left, limit: Int?
  var start, end: Double?
  // workout
  var glow, setsLabel, stale: String?
  var days: [PlanDay]?
  // actions
  var onAccent: String?
  var items: [Action]?
}

private struct Action: Decodable {
  let section, label: String

  var icon: String {
    switch section {
    case "qr": return "qrcode"
    case "scan": return "qrcode.viewfinder"
    case "schedule": return "calendar.badge.plus"
    default: return "flame.fill"
    }
  }
}

private struct PlanDay: Decodable {
  let name, detail, day: String
  let done, total: Int
  let rest: Bool
  let until: Double

  /// Stands in the ring when there are no sets left to count.
  var icon: String { rest ? "moon.fill" : total > 0 && done == total ? "checkmark" : "flame.fill" }
}

private struct PartEntry: TimelineEntry {
  let date: Date
  let part: Part?
  let rtl: Bool

  /// Why there is nothing to show; nil when there is.
  var message: String? {
    if let part = part { return part.empty }
    return rtl ? "افتح Forma وسجّل الدخول عشان تظهر بياناتك هنا." : "Open Forma and sign in to fill this in."
  }

  var now: Double { date.timeIntervalSince1970 * 1000 }

  /// Visits and goal. 0 visits once a new month started since the app was last open; goal 0: unlimited check-ins.
  var month: (count: Int, goal: Int) { ((part?.until ?? 0) > now ? part?.count ?? 0 : 0, part?.goal ?? 0) }

  /// The plan from this entry's day on.
  var days: [PlanDay] { part?.days?.filter { $0.until > now } ?? [] }

  func color(_ hex: String?, or fallback: String) -> Color { Color(hex: hex ?? fallback) }
}

private let phoneIsArabic = Locale.preferredLanguages.first?.hasPrefix("ar") == true

/// Made-up content for the widget gallery, in the phone's language.
private func samplePart(_ key: String) -> Part {
  let arabic = phoneIsArabic
  let later = Date().addingTimeInterval(21 * 24 * 3600).timeIntervalSince1970 * 1000
  var part = Part()
  switch key {
  case "pass":
    part.code = "#1024"
    part.rows = [
      "111111101100101111111",
      "100000100100101000001",
      "101110101010101011101",
      "101110101001001011101",
      "101110101110001011101",
      "100000100000001000001",
      "111111101010101111111",
      "000000000110000000000",
      "111100101010010011101",
      "000010000000100100011",
      "010001110000111110000",
      "011101000010110000101",
      "010011101001010010001",
      "000000001000010101100",
      "111111100100011010111",
      "100000100011111001101",
      "101110100101001000001",
      "101110101010010010010",
      "101110101001010010100",
      "100000101011101011000",
      "111111101011100100010",
    ]
  case "month":
    part.label = arabic ? "زيارات الشهر ده" : "Visits this month"
    part.count = 8
    part.goal = 12
    part.until = later
  case "package":
    part.name = arabic ? "جيم + 12 حصة" : "Gym + 12 classes"
    part.detail = arabic ? "تنتهي في 11 يناير" : "Ends 11 Jan"
    part.left = 8
    part.limit = 12
    part.leftLabel = arabic ? "حصص متبقية" : "Sessions left"
    part.daysLabel = arabic ? "أيام متبقية" : "Days left"
    part.end = later
  case "workout":
    part.label = arabic ? "تمرين النهارده" : "Today's workout"
    part.setsLabel = arabic ? "مجموعات خلصت" : "Sets done"
    part.glow = "#020024"
    let letters = arabic ? ["ن", "ث", "ر", "خ", "ج", "س", "ح"] : ["M", "T", "W", "T", "F", "S", "S"]
    part.days = letters.enumerated().map { i, letter in
      PlanDay(
        name: arabic ? "يوم الصدر والكتف" : "Push day", detail: arabic ? "5 تمارين" : "5 exercises", day: letter,
        done: 4, total: 6, rest: ![0, 2, 3, 5].contains(i), until: later)
    }
  default:
    part.items = [
      Action(section: "qr", label: arabic ? "الكود بتاعي" : "My QR"),
      Action(section: "scan", label: arabic ? "مسح الحصة" : "Scan class"),
      Action(section: "schedule", label: arabic ? "احجز" : "Book"),
      Action(section: "workout", label: arabic ? "التمرين" : "Workout"),
    ]
  }
  return part
}

private struct PartProvider: TimelineProvider {
  let key: String

  func placeholder(in context: Context) -> PartEntry { sample }

  /// The widget gallery shows a sample until the member's own is there.
  func getSnapshot(in context: Context, completion: @escaping (PartEntry) -> Void) {
    let entry = entries()[0]
    completion(context.isPreview && entry.message != nil ? sample : entry)
  }

  private var sample: PartEntry { PartEntry(date: Date(), part: samplePart(key), rtl: phoneIsArabic) }

  func getTimeline(in context: Context, completion: @escaping (Timeline<PartEntry>) -> Void) {
    completion(Timeline(entries: entries(), policy: .atEnd))
  }

  /// Now and every full hour of the next day: the days left and the month move on by themselves.
  private func entries() -> [PartEntry] {
    let part: Part? = read(key)
    let look: Look? = read("look")
    let now = Date()
    let hour = (now.timeIntervalSince1970 / 3600).rounded(.up)
    let hours = (0..<24).map { Date(timeIntervalSince1970: (hour + Double($0)) * 3600) }.filter { $0 > now }
    return ([now] + hours).map { PartEntry(date: $0, part: part, rtl: look?.rtl ?? phoneIsArabic) }
  }
}

/// An icon over the reason there is nothing to show.
private struct EmptyPart: View {
  let icon: String
  let message: String

  var body: some View {
    VStack(spacing: 8) {
      Image(systemName: icon).font(.largeTitle).accessibilityHidden(true)
      Text(message).font(.caption.bold()).multilineTextAlignment(.center).minimumScaleFactor(0.7)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}

/// The check-in QR on white in every gym, so any scanner reads it.
private struct PassView: View {
  let entry: PartEntry

  var body: some View {
    let ink = entry.color(entry.part?.ink, or: "#142843")
    Group {
      if entry.message == nil, let rows = entry.part?.rows, let code = entry.part?.code {
        VStack(spacing: 6) {
          qr(rows, ink: UIColor(ink))
          Text(code).font(.footnote.bold().monospacedDigit()).lineLimit(1)
            .environment(\.layoutDirection, .leftToRight)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(entry.part?.label ?? ""), \(code)")
      } else {
        EmptyPart(icon: "qrcode", message: entry.message ?? "")
      }
    }
    .foregroundColor(ink)
    .card(Color.white)
  }

  /// A picture with its own white, in full colour: tinted Home Screens would paint both colours the same.
  @ViewBuilder private func qr(_ rows: [String], ink: UIColor) -> some View {
    let image = Image(uiImage: picture(rows, ink: ink)).resizable().interpolation(.none)
    if #available(iOS 18.0, *) {
      image.widgetAccentedRenderingMode(.fullColor).scaledToFit()
    } else {
      image.scaledToFit()
    }
  }

  private func picture(_ rows: [String], ink: UIColor) -> UIImage {
    let dot = 8
    let side = rows.count * dot
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    return UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).image { context in
      UIColor.white.setFill()
      context.fill(CGRect(x: 0, y: 0, width: side, height: side))
      ink.setFill()
      for (y, row) in rows.enumerated() {
        for (x, module) in row.enumerated() where module == "1" {
          context.fill(CGRect(x: x * dot, y: y * dot, width: dot, height: dot))
        }
      }
    }
  }
}

private struct Ring<Middle: View>: View {
  let full: Double
  let ink, accent: Color
  @ViewBuilder let middle: Middle

  var body: some View {
    ZStack {
      Circle().stroke(ink.opacity(0.18), lineWidth: 10)
      Circle()
        .trim(from: 0, to: CGFloat(min(1, max(0, full))))
        .stroke(accent, style: StrokeStyle(lineWidth: 10, lineCap: .round))
        .rotationEffect(.degrees(-90))
      middle
    }
  }
}

/// "2/12"; just the "2" when `of` is 0.
private struct Fraction: View {
  let value, of: Int

  var body: some View {
    HStack(alignment: .firstTextBaseline, spacing: 0) {
      Text("\(value)").font(.title.bold())
      if of > 0 { Text("/\(of)").font(.footnote.bold()).opacity(0.7) }
    }
    .lineLimit(1)
    .minimumScaleFactor(0.5)
    .environment(\.layoutDirection, .leftToRight)
  }
}

/// Visits this month in a ring, on a light card.
private struct MonthView: View {
  let entry: PartEntry

  var body: some View {
    let ink = entry.color(entry.part?.ink, or: "#142843")
    Group {
      if entry.message == nil, let part = entry.part {
        let count = entry.month.count
        let goal = entry.month.goal
        VStack(spacing: 8) {
          Ring(
            full: goal == 0 ? 1 : Double(count) / Double(goal), ink: ink, accent: entry.color(part.accent, or: "#142843")
          ) {
            Fraction(value: count, of: goal).padding(14)
          }
          .padding(5)
          Text(part.label ?? "").font(.caption.bold()).lineLimit(1).minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(count) \(part.label ?? "")")
      } else {
        EmptyPart(icon: "calendar", message: entry.message ?? "")
      }
    }
    .foregroundColor(ink)
    .card(entry.color(entry.part?.color, or: "#FFFFFF"))
  }
}

/// Sessions and days left with a bar, on the app's dark bar colour.
private struct PackageView: View {
  let entry: PartEntry

  var body: some View {
    let ink = entry.color(entry.part?.ink, or: "#FFFFFF")
    Group {
      if entry.message == nil, let part = entry.part {
        let limit = part.limit ?? 0
        let millisLeft = max(0, (part.end ?? 0) - entry.now)
        VStack(alignment: .leading, spacing: 6) {
          Text(part.name ?? "").font(.subheadline.bold()).lineLimit(1)
          Spacer(minLength: 0)
          HStack(alignment: .top, spacing: 12) {
            if limit > 0 { stat("\(part.left ?? 0)/\(limit)", part.leftLabel) }
            // Whole hours, then days rounded up: the same count as daysLeft in the app.
            if part.end != nil { stat("\((Int(millisLeft / 3_600_000) + 23) / 24)", part.daysLabel) }
          }
          Spacer(minLength: 0)
          if limit > 0 {
            bar(Double(part.left ?? 0) / Double(limit), ink: ink)
          } else if let end = part.end {
            bar(millisLeft / max(1, end - (part.start ?? 0)), ink: ink)
          }
          Text(part.detail ?? "").font(.caption).lineLimit(1).minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
      } else {
        EmptyPart(icon: "creditcard", message: entry.message ?? "")
      }
    }
    .foregroundColor(ink)
    .environment(\.layoutDirection, entry.rtl ? .rightToLeft : .leftToRight)
    .card(entry.color(entry.part?.color, or: "#142843"))
  }

  private func stat(_ value: String, _ label: String?) -> some View {
    VStack(alignment: .leading, spacing: 0) {
      Text(value).font(.title2.bold().monospacedDigit()).environment(\.layoutDirection, .leftToRight)
      Text(label ?? "").font(.caption2)
    }
    .lineLimit(1)
    .minimumScaleFactor(0.6)
    .frame(maxWidth: .infinity, alignment: .leading)
    .accessibilityElement(children: .combine)
  }

  private func bar(_ full: Double, ink: Color) -> some View {
    FillBar(full: full, ink: ink, accent: entry.color(entry.part?.accent, or: "#FFFFFF"))
  }
}

private struct FillBar: View {
  let full: Double
  let ink, accent: Color

  var body: some View {
    GeometryReader { box in
      ZStack(alignment: .leading) {
        Capsule().fill(ink.opacity(0.18))
        Capsule().fill(accent).frame(width: box.size.width * CGFloat(min(1, max(0, full))))
      }
    }
    .frame(height: 6)
    .accessibilityHidden(true)
  }
}

/// Today's workout from the coach's plan: the sets done in a ring and the days ahead, on the gym's gradient. A tap opens it.
private struct WorkoutView: View {
  @Environment(\.widgetFamily) private var family
  let entry: PartEntry

  init(entry: PartEntry) { self.entry = entry }

  var body: some View {
    let ink = entry.color(entry.part?.ink, or: "#FFFFFF")
    let color = entry.color(entry.part?.color, or: "#142843")
    let days = entry.days
    Group {
      if entry.message == nil, let part = entry.part, let day = days.first {
        if family == .systemSmall {
          VStack(alignment: .leading, spacing: 8) {
            words(part, day)
            ring(part, day, ink: ink).frame(maxWidth: .infinity, maxHeight: .infinity)
          }
        } else {
          VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
              words(part, day).frame(maxWidth: .infinity, alignment: .leading)
              ring(part, day, ink: ink).frame(width: 76)
            }
            .frame(maxHeight: .infinity)
            if days.count > 1 { week(days, ink: ink, color: color) }
          }
        }
      } else {
        EmptyPart(icon: "flame.fill", message: entry.message ?? entry.part?.stale ?? "")
      }
    }
    .foregroundColor(ink)
    .environment(\.layoutDirection, entry.rtl ? .rightToLeft : .leftToRight)
    .widgetURL(URL(string: "forma-widget://workout"))
    .card(
      LinearGradient(
        colors: [color, entry.color(entry.part?.glow, or: "#142843")], startPoint: .topLeading, endPoint: .bottomTrailing))
  }

  /// The small widget has room for the name only.
  private func words(_ part: Part, _ day: PlanDay) -> some View {
    VStack(alignment: .leading, spacing: 2) {
      if family != .systemSmall { Text(part.label ?? "").font(.caption).lineLimit(1) }
      Text(day.name).font(family == .systemSmall ? .headline : .title2.bold())
        .lineLimit(family == .systemSmall ? 1 : 2).minimumScaleFactor(0.7)
      if family != .systemSmall { Text(day.detail).font(.footnote).lineLimit(2).minimumScaleFactor(0.8) }
    }
  }

  private func ring(_ part: Part, _ day: PlanDay, ink: Color) -> some View {
    VStack(spacing: 8) {
      Ring(
        full: Double(day.done) / Double(max(1, day.total)), ink: ink, accent: entry.color(part.accent, or: "#FFFFFF")
      ) {
        if day.total > 0 && day.done < day.total {
          Fraction(value: day.done, of: day.total).padding(12)
        } else {
          Image(systemName: day.icon).font(.title2.bold())
        }
      }
      .padding(5)
      if day.total > 0 { Text(part.setsLabel ?? "").font(.caption2.bold()).lineLimit(1).minimumScaleFactor(0.7) }
    }
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(day.total > 0 ? "\(day.done)/\(day.total) \(part.setsLabel ?? "")" : "")
  }

  /// A circle per day from today on: today solid, training days tinted, rest days just the letter.
  private func week(_ days: [PlanDay], ink: Color, color: Color) -> some View {
    HStack(spacing: 0) {
      ForEach(Array(days.enumerated()), id: \.offset) { i, day in
        Text(day.day).font(.caption2.bold()).foregroundColor(i == 0 ? color : ink)
          .frame(width: 24, height: 24)
          .background(Circle().fill(ink.opacity(i == 0 ? 1 : day.rest ? 0 : 0.2)))
        if i < days.count - 1 { Spacer(minLength: 0) }
      }
    }
    .accessibilityHidden(true)
  }
}

/// Buttons straight to a screen of the app: check-in QR, scan a class, book, workout.
private struct ActionsView: View {
  let entry: PartEntry

  var body: some View {
    let ink = entry.color(entry.part?.ink, or: "#142843")
    Group {
      if entry.message == nil, let part = entry.part, let items = part.items {
        HStack(spacing: 4) {
          ForEach(items, id: \.section) { item in
            Link(destination: URL(string: "forma-widget://\(item.section)")!) {
              VStack(spacing: 8) {
                Image(systemName: item.icon).font(.title2)
                  .foregroundColor(entry.color(part.onAccent, or: "#FFFFFF"))
                  .frame(width: 56, height: 56)
                  .background(Circle().fill(entry.color(part.accent, or: "#142843")))
                Text(item.label).font(.caption.bold()).lineLimit(1).minimumScaleFactor(0.7)
              }
              .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
          }
        }
      } else {
        EmptyPart(icon: "square.grid.2x2.fill", message: entry.message ?? "")
      }
    }
    .foregroundColor(ink)
    .environment(\.layoutDirection, entry.rtl ? .rightToLeft : .leftToRight)
    .card(entry.color(entry.part?.color, or: "#FFFFFF"))
  }
}

struct PassWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "PassWidget", provider: PartProvider(key: "pass")) { ByPlace(home: PassView(entry: $0), lock: PassLock()) }
      .configurationDisplayName(phoneIsArabic ? "كود الدخول" : "Check-in QR")
      .description(phoneIsArabic ? "كود الدخول بتاعك جاهز للاستقبال." : "Your check-in code, ready for reception.")
      .supportedFamilies(families([.systemSmall, .systemLarge], lock: .circle))
  }
}

struct MonthWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "MonthWidget", provider: PartProvider(key: "month")) { entry in
      ByPlace(home: MonthView(entry: entry), lock: MonthLock(entry: entry))
    }
      .configurationDisplayName(phoneIsArabic ? "الشهر ده" : "This month")
      .description(phoneIsArabic ? "زياراتك الشهر ده في دايرة." : "Your visits this month in a ring.")
      .supportedFamilies(families([.systemSmall], lock: .circle))
  }
}

struct PackageWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "PackageWidget", provider: PartProvider(key: "package")) { PackageView(entry: $0) }
      .configurationDisplayName(phoneIsArabic ? "باقتي" : "My package")
      .description(phoneIsArabic ? "الحصص والأيام الباقية في باقتك." : "Sessions and days left in your package.")
      .supportedFamilies([.systemSmall, .systemMedium])
  }
}

struct WorkoutWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "WorkoutWidget", provider: PartProvider(key: "workout")) { entry in
      ByPlace(home: WorkoutView(entry: entry), lock: WorkoutLock(entry: entry))
    }
      .configurationDisplayName(phoneIsArabic ? "تمرين النهارده" : "Today's workout")
      .description(
        phoneIsArabic ? "خطة الكوتش للنهارده والمجموعات اللي خلصتها." : "Your coach's plan for today and the sets you've done.")
      .supportedFamilies(families([.systemSmall, .systemMedium], lock: .lines, .circle))
  }
}

struct ActionsWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "ActionsWidget", provider: PartProvider(key: "actions")) { ActionsView(entry: $0) }
      .configurationDisplayName(phoneIsArabic ? "أزرار سريعة" : "Quick buttons")
      .description(
        phoneIsArabic
          ? "الكود بتاعك، مسح الحصة، الحجز وتمرين النهارده بلمسة واحدة."
          : "Your QR, scan a class, book and today's workout, one tap away.")
      // The small size can only open one thing.
      .supportedFamilies([.systemMedium])
  }
}

extension Color {
  /// "#RRGGBB".
  fileprivate init(hex: String) {
    let rgb = Int(hex.dropFirst(), radix: 16) ?? 0
    self.init(
      red: Double(rgb >> 16 & 0xFF) / 255, green: Double(rgb >> 8 & 0xFF) / 255, blue: Double(rgb & 0xFF) / 255)
  }
}

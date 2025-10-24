import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    @State private var showToast = false
    @State private var toastMessage = ""
    @State private var savedSermon: Sermon?

    var body: some View {
        ZStack {
            TabView(selection: $selectedTab) {
                HomeView()
                    .tabItem {
                        Label("Home", systemImage: "house.fill")
                    }
                    .tag(0)

                NewSermonView(
                    onSermonSaved: { sermon in
                        savedSermon = sermon
                        toastMessage = "Sermon saved successfully!"
                        showToast = true
                        selectedTab = 0 // Switch to home tab
                    }
                )
                .tabItem {
                    Label("Add New", systemImage: "plus.circle.fill")
                }
                .tag(1)

                BrowseView()
                    .tabItem {
                        Label("Browse", systemImage: "square.grid.2x2.fill")
                    }
                    .tag(2)
            }
            .accentColor(.purple)

            // Toast notification
            if showToast {
                VStack {
                    Spacer()
                    ToastView(
                        message: toastMessage,
                        sermon: savedSermon,
                        isShowing: $showToast
                    )
                    .padding(.bottom, 100)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(1)
            }
        }
        .animation(.spring(), value: showToast)
    }
}

// MARK: - Home View (Simplified)
struct HomeView: View {
    @Environment(SermonStore.self) private var sermonStore
    @State private var showAllSermons = false
    @State private var showScriptureSermons = false
    @State private var showLocationSermons = false
    @State private var dailyScripture = "For God so loved the world that he gave his one and only Son, that whoever believes in him shall not perish but have eternal life. - John 3:16"

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Sticky Header
                VStack(alignment: .leading, spacing: 8) {
                    Text("My Sermon Notes")
                        .font(.system(size: 34, weight: .bold))
                    Text("\(sermonStore.sermons.count) sermons")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
                .padding(.vertical, 16)
                #if os(macOS)
                .background(Color(NSColor.windowBackgroundColor))
                #else
                .background(Color(UIColor.systemBackground))
                #endif

                Divider()

                // Scrollable Content
                ScrollView {
                    VStack(spacing: 24) {
                        // Recent Sermons
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Recent")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                Spacer()
                                Button(action: {
                                    showAllSermons = true
                                }) {
                                    Text("View All")
                                        .font(.subheadline)
                                        .foregroundColor(.purple)
                                }
                            }
                            .padding(.horizontal)

                            ForEach(sermonStore.sermons.prefix(3)) { sermon in
                                NavigationLink(destination: SermonDetailView(sermon: sermon)) {
                                    CompactSermonRow(sermon: sermon)
                                }
                                .buttonStyle(PlainButtonStyle())
                                .padding(.horizontal)
                            }
                        }
                        .padding(.top, 16)

                        // Browse Entry Point Carousel
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Browse")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .padding(.horizontal)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 16) {
                                    BrowseEntryCard(
                                        title: "By Scripture",
                                        color: .purple,
                                        count: sermonStore.bookGroups.count,
                                        imageSeed: "scripture"
                                    ) {
                                        showScriptureSermons = true
                                    }

                                    BrowseEntryCard(
                                        title: "By Location",
                                        color: .blue,
                                        count: sermonStore.locationGroups.count,
                                        imageSeed: "location"
                                    ) {
                                        showLocationSermons = true
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }

                        // Bottom spacing to allow overscroll
                        Spacer(minLength: 100)
                    }

                    // Scripture at bottom - appears on overscroll
                    VStack(spacing: 8) {
                        Text(dailyScripture)
                            .font(.system(size: 14))
                            .multilineTextAlignment(.center)
                            .foregroundColor(Color(hex: "666666"))
                            .italic()
                            .padding(.horizontal, 24)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 60)
                }
            }
            #if os(iOS)
            .navigationBarHidden(true)
            #else
            .toolbar(.hidden)
            #endif
            .sheet(isPresented: $showAllSermons) {
                AllSermonsSheet()
            }
            .sheet(isPresented: $showScriptureSermons) {
                BrowseByCategorySheet(mode: .scripture)
            }
            .sheet(isPresented: $showLocationSermons) {
                BrowseByCategorySheet(mode: .location)
            }
        }
    }
}

// MARK: - Browse Entry Card
struct BrowseEntryCard: View {
    let title: String
    let color: Color
    let count: Int
    let imageSeed: String
    let action: () -> Void

    var thumbnailURL: URL? {
        URL(string: "https://source.unsplash.com/100x100/?church,\(imageSeed)&seed=\(imageSeed.hashValue)")
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                // Thumbnail on left
                AsyncImage(url: thumbnailURL) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 80, height: 80)
                            .clipped()
                            .cornerRadius(8)
                    default:
                        Rectangle()
                            .fill(color.opacity(0.2))
                            .frame(width: 80, height: 80)
                            .cornerRadius(8)
                    }
                }

                // Content on right
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.primary)

                    Text("\(count) \(count == 1 ? "category" : "categories")")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()
            }
            .padding()
            .frame(width: 220, height: 100)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.secondary.opacity(0.05))
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - All Sermons Sheet
struct AllSermonsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(SermonStore.self) private var sermonStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    ForEach(sermonStore.sermons) { sermon in
                        NavigationLink(destination: SermonDetailView(sermon: sermon)) {
                            CompactSermonRow(sermon: sermon)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding()
            }
            .navigationTitle("All Sermons")
            .toolbar {
                ToolbarItem(placement: {
                    #if os(iOS)
                    return .navigationBarTrailing
                    #else
                    return .automatic
                    #endif
                }()) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Browse By Category Sheet
struct BrowseByCategorySheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(SermonStore.self) private var sermonStore

    enum BrowseMode {
        case scripture
        case location
    }

    let mode: BrowseMode

    var title: String {
        mode == .scripture ? "By Scripture" : "By Location"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if mode == .scripture {
                        ForEach(sermonStore.bookGroups, id: \.book) { group in
                            VStack(alignment: .leading, spacing: 12) {
                                // Book header
                                Text(group.book)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.primary)
                                    .padding(.top, 8)

                                // Sermons for this book
                                ForEach(sermonStore.sermonsForBook(group.book)) { sermon in
                                    NavigationLink(destination: SermonDetailView(sermon: sermon)) {
                                        CompactSermonRow(sermon: sermon)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                        }
                    } else {
                        ForEach(sermonStore.locationGroups, id: \.location) { group in
                            VStack(alignment: .leading, spacing: 12) {
                                // Location header
                                Text(group.location)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.primary)
                                    .padding(.top, 8)

                                // Sermons for this location
                                ForEach(sermonStore.sermonsForLocation(group.location)) { sermon in
                                    NavigationLink(destination: SermonDetailView(sermon: sermon)) {
                                        CompactSermonRow(sermon: sermon)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle(title)
            .toolbar {
                ToolbarItem(placement: {
                    #if os(iOS)
                    return .navigationBarTrailing
                    #else
                    return .automatic
                    #endif
                }()) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Scroll Offset Preferebnce Key
struct ScrollOffsetPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

// MARK: - Content Height Preference Key
struct ContentHeightPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

// MARK: - Color Hex Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (r, g, b) = ((int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (r, g, b) = (int >> 16, int >> 8 & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (0x66, 0x66, 0x66)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: 1
        )
    }
}

// MARK: - Scripture Card
struct ScriptureCard: View {
    let scripture: String
    let count: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(scripture)
                .font(.headline)
                .foregroundColor(.primary)
                .lineLimit(2)

            Text("\(count) sermon\(count == 1 ? "" : "s")")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(width: 160, alignment: .leading)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.purple.opacity(0.1))
        )
    }
}

// MARK: - Location Card
struct LocationCard: View {
    let location: String
    let count: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(location)
                .font(.headline)
                .foregroundColor(.primary)
                .lineLimit(2)

            Text("\(count) sermon\(count == 1 ? "" : "s")")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(width: 160, alignment: .leading)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.blue.opacity(0.1))
        )
    }
}

// MARK: - Compact Sermon Row
struct CompactSermonRow: View {
    let sermon: Sermon
    @State private var showScriptureSheet = false

    var body: some View {
        HStack(spacing: 12) {
            // Content
            VStack(alignment: .leading, spacing: 4) {
                // Line 1: Date (caption/subtitle font)
                Text(sermon.serviceDate, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)

                // Line 2: Title
                Text(sermon.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                    .lineLimit(2)

                // Line 3: Scripture
                Button(action: {
                    showScriptureSheet = true
                }) {
                    Text(sermon.scripture)
                        .font(.subheadline)
                        .foregroundColor(.purple)
                }
                .buttonStyle(PlainButtonStyle())
                .sheet(isPresented: $showScriptureSheet) {
                    ScriptureDetailSheet(scriptureReference: sermon.scripture)
                }

                // Line 4: Pastor @ Church
                if !sermon.speaker.isEmpty || !sermon.location.isEmpty {
                    HStack(spacing: 4) {
                        if !sermon.speaker.isEmpty {
                            Text(sermon.speaker)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }

                        if !sermon.speaker.isEmpty && !sermon.location.isEmpty {
                            Text("@")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }

                        if !sermon.location.isEmpty {
                            Text(sermon.location)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }

            Spacer()

            // Thumbnail image from Unsplash (on the right)
            AsyncImage(url: sermon.thumbnailURL) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                        .frame(width: 80, height: 80)
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 80, height: 80)
                        .clipped()
                        .cornerRadius(8)
                case .failure:
                    Rectangle()
                        .fill(Color.purple.opacity(0.2))
                        .frame(width: 80, height: 80)
                        .cornerRadius(8)
                        .overlay(
                            Image(systemName: "book.fill")
                                .foregroundColor(.purple)
                        )
                @unknown default:
                    EmptyView()
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.secondary.opacity(0.05))
        )
    }
}

// MARK: - All Scriptures View
struct AllScripturesView: View {
    @Environment(SermonStore.self) private var sermonStore

    var body: some View {
        List {
            ForEach(sermonStore.scriptureGroups, id: \.scripture) { group in
                NavigationLink(destination: ScriptureDetailView(scripture: group.scripture)) {
                    HStack {
                        Text(group.scripture)
                            .font(.headline)
                        Spacer()
                        Text("\(group.count)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                Capsule()
                                    .fill(Color.purple.opacity(0.1))
                            )
                    }
                }
            }
        }
        .navigationTitle("All Scriptures")
    }
}

// MARK: - Scripture Detail View
struct ScriptureDetailView: View {
    @Environment(SermonStore.self) private var sermonStore
    let scripture: String

    var body: some View {
        List {
            ForEach(sermonStore.sermonsForScripture(scripture)) { sermon in
                NavigationLink(destination: SermonDetailView(sermon: sermon)) {
                    SermonRowView(sermon: sermon)
                }
            }
        }
        .navigationTitle(scripture)
    }
}

// MARK: - All Locations View
struct AllLocationsView: View {
    @Environment(SermonStore.self) private var sermonStore

    var body: some View {
        List {
            ForEach(sermonStore.locationGroups, id: \.location) { group in
                NavigationLink(destination: LocationDetailView(location: group.location)) {
                    HStack {
                        Text(group.location)
                            .font(.headline)
                        Spacer()
                        Text("\(group.count)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                Capsule()
                                    .fill(Color.blue.opacity(0.1))
                            )
                    }
                }
            }
        }
        .navigationTitle("All Locations")
    }
}

// MARK: - Location Detail View
struct LocationDetailView: View {
    @Environment(SermonStore.self) private var sermonStore
    let location: String

    var body: some View {
        List {
            ForEach(sermonStore.sermonsForLocation(location)) { sermon in
                NavigationLink(destination: SermonDetailView(sermon: sermon)) {
                    SermonRowView(sermon: sermon)
                }
            }
        }
        .navigationTitle(location)
    }
}

// MARK: - All Speakers View
struct AllSpeakersView: View {
    @Environment(SermonStore.self) private var sermonStore

    var body: some View {
        List {
            ForEach(sermonStore.speakerGroups, id: \.speaker) { group in
                NavigationLink(destination: SpeakerDetailView(speaker: group.speaker)) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(group.speaker)
                                .font(.headline)
                            if let location = group.location {
                                Text(location)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        Spacer()
                        Text("\(group.count)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                Capsule()
                                    .fill(Color.green.opacity(0.1))
                            )
                    }
                }
            }
        }
        .navigationTitle("All Speakers")
    }
}

// MARK: - Speaker Detail View
struct SpeakerDetailView: View {
    @Environment(SermonStore.self) private var sermonStore
    let speaker: String

    var body: some View {
        List {
            ForEach(sermonStore.sermonsForSpeaker(speaker)) { sermon in
                NavigationLink(destination: SermonDetailView(sermon: sermon)) {
                    SermonRowView(sermon: sermon)
                }
            }
        }
        .navigationTitle(speaker)
    }
}

// MARK: - Browse View
struct BrowseView: View {
    @Environment(SermonStore.self) private var sermonStore
    @State private var selectedSegment = 0

    enum BrowseMode: String, CaseIterable {
        case all = "View All"
        case scripture = "By Scripture"
        case location = "By Location"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Segmented Control
                Picker("Browse Mode", selection: $selectedSegment) {
                    ForEach(0..<BrowseMode.allCases.count, id: \.self) { index in
                        Text(BrowseMode.allCases[index].rawValue)
                    }
                }
                .pickerStyle(.segmented)
                .padding()

                // Content based on selected segment
                ScrollView {
                    VStack(spacing: 16) {
                        switch selectedSegment {
                        case 0:
                            viewAllContent
                        case 1:
                            byScriptureContent
                        case 2:
                            byLocationContent
                        default:
                            EmptyView()
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .navigationTitle("Browse")
        }
    }

    // MARK: - View All Content
    @ViewBuilder
    private var viewAllContent: some View {
        ForEach(sermonStore.sermons) { sermon in
            NavigationLink(destination: SermonDetailView(sermon: sermon)) {
                CompactSermonRow(sermon: sermon)
            }
            .buttonStyle(PlainButtonStyle())
        }
    }

    // MARK: - By Scripture Content
    @ViewBuilder
    private var byScriptureContent: some View {
        ForEach(sermonStore.bookGroups, id: \.book) { group in
            VStack(alignment: .leading, spacing: 12) {
                // Book header
                Text(group.book)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                    .padding(.top, 8)

                // Sermons for this book
                ForEach(sermonStore.sermonsForBook(group.book)) { sermon in
                    NavigationLink(destination: SermonDetailView(sermon: sermon)) {
                        CompactSermonRow(sermon: sermon)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
    }

    // MARK: - By Location Content
    @ViewBuilder
    private var byLocationContent: some View {
        ForEach(sermonStore.locationGroups, id: \.location) { group in
            VStack(alignment: .leading, spacing: 12) {
                // Location header
                Text(group.location)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                    .padding(.top, 8)

                // Sermons for this location
                ForEach(sermonStore.sermonsForLocation(group.location)) { sermon in
                    NavigationLink(destination: SermonDetailView(sermon: sermon)) {
                        CompactSermonRow(sermon: sermon)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
    }
}

// Continuing in next part...
import SwiftUI

// MARK: - New Sermon View with Autocomplete
struct NewSermonView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(SermonStore.self) private var sermonStore

    let onSermonSaved: (Sermon) -> Void

    @State private var title = ""
    @State private var location = ""
    @State private var speaker = ""
    @State private var scripture = ""
    @State private var outline = ""
    @State private var notes = ""
    @State private var serviceDate = Date()
    @State private var selectedReaction = ""

    @State private var showLocationSuggestions = false
    @State private var showSpeakerSuggestions = false
    @State private var scriptureValidationMessage: String?
    @FocusState private var focusedField: Field?

    enum Field {
        case title, scripture, location, speaker, outline, notes
    }

    var isScriptureValid: Bool {
        scripture.isEmpty || ScriptureValidator.isValidFormat(scripture)
    }

    let reactionEmojis = ["😊", "🙏", "❤️", "😢", "✨", "🙌", "💡", "🔥", "😇", "💪", "🌟", "🎯"]

    var locationSuggestions: [String] {
        if location.isEmpty {
            return sermonStore.recentLocations
        } else {
            return sermonStore.knownLocations.filter {
                $0.localizedCaseInsensitiveContains(location)
            }
        }
    }

    var speakerSuggestions: [String] {
        if speaker.isEmpty {
            return sermonStore.recentSpeakers
        } else {
            return sermonStore.knownSpeakers.filter {
                $0.localizedCaseInsensitiveContains(speaker)
            }
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Form {
                    Section("Basic Info") {
                        TextField("Sermon Title", text: $title)
                            .focused($focusedField, equals: .title)

                        DatePicker("Service Date", selection: $serviceDate, displayedComponents: .date)
                    }

                    // Scripture with Search Button
                    Section {
                        HStack {
                            TextField("e.g., John 3:16", text: $scripture)
                                .focused($focusedField, equals: .scripture)
                                .onChange(of: scripture) { old, new in
                                    // Validate scripture format
                                    if !new.isEmpty && !ScriptureValidator.isValidFormat(new) {
                                        scriptureValidationMessage = "Format should be like: John 3:16 or Genesis 1:1-5"
                                    } else {
                                        scriptureValidationMessage = nil
                                    }
                                }

                            if !scripture.isEmpty {
                                if isScriptureValid {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                } else {
                                    Image(systemName: "exclamationmark.circle.fill")
                                        .foregroundColor(.orange)
                                }
                            }

                            Button(action: searchScripture) {
                                Image(systemName: "magnifyingglass")
                                    .foregroundColor(.purple)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    } header: {
                        Text("Scripture (required)")
                    } footer: {
                        if let message = scriptureValidationMessage {
                            Text(message)
                                .font(.caption)
                                .foregroundColor(.orange)
                        } else {
                            Text("Tap 🔍 to search Bible Gateway for this passage")
                                .font(.caption)
                        }
                    }

                    // Location with Autocomplete
                    Section {
                        VStack(alignment: .leading, spacing: 0) {
                            TextField("Church / Location", text: $location)
                                .focused($focusedField, equals: .location)
                                .onChange(of: location) { old, new in
                                    showLocationSuggestions = !new.isEmpty || !sermonStore.recentLocations.isEmpty
                                }
                                .onTapGesture {
                                    showLocationSuggestions = true
                                }

                            if showLocationSuggestions && !locationSuggestions.isEmpty {
                                VStack(alignment: .leading, spacing: 0) {
                                    if location.isEmpty && !sermonStore.recentLocations.isEmpty {
                                        Text("Recent")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                            .padding(.horizontal, 12)
                                            .padding(.top, 8)
                                    }

                                    ForEach(locationSuggestions.prefix(5), id: \.self) { suggestion in
                                        Button(action: {
                                            location = suggestion
                                            showLocationSuggestions = false
                                            focusedField = nil
                                        }) {
                                            HStack {
                                                Image(systemName: "mappin.circle.fill")
                                                    .foregroundColor(.blue)
                                                Text(suggestion)
                                                    .foregroundColor(.primary)
                                                Spacer()
                                            }
                                            .padding(.vertical, 8)
                                            .padding(.horizontal, 12)
                                            .background(Color.secondary.opacity(0.05))
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                                .background(Color.secondary.opacity(0.1))
                                .cornerRadius(8)
                                .padding(.top, 4)
                            }
                        }
                    } header: {
                        Text("Location (optional)")
                    }

                    // Speaker with Autocomplete
                    Section {
                        VStack(alignment: .leading, spacing: 0) {
                            TextField("Pastor / Speaker", text: $speaker)
                                .focused($focusedField, equals: .speaker)
                                .onChange(of: speaker) { old, new in
                                    showSpeakerSuggestions = !new.isEmpty || !sermonStore.recentSpeakers.isEmpty
                                }
                                .onTapGesture {
                                    showSpeakerSuggestions = true
                                }

                            if showSpeakerSuggestions && !speakerSuggestions.isEmpty {
                                VStack(alignment: .leading, spacing: 0) {
                                    if speaker.isEmpty && !sermonStore.recentSpeakers.isEmpty {
                                        Text("Recent")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                            .padding(.horizontal, 12)
                                            .padding(.top, 8)
                                    }

                                    ForEach(speakerSuggestions.prefix(5), id: \.self) { suggestion in
                                        Button(action: {
                                            speaker = suggestion
                                            showSpeakerSuggestions = false
                                            focusedField = nil
                                        }) {
                                            HStack {
                                                Image(systemName: "person.fill")
                                                    .foregroundColor(.purple)
                                                Text(suggestion)
                                                    .foregroundColor(.primary)
                                                Spacer()
                                            }
                                            .padding(.vertical, 8)
                                            .padding(.horizontal, 12)
                                            .background(Color.secondary.opacity(0.05))
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                                .background(Color.secondary.opacity(0.1))
                                .cornerRadius(8)
                                .padding(.top, 4)
                            }
                        }
                    } header: {
                        Text("Speaker (optional)")
                    }

                    Section("Sermon Content") {
                        TextField("Outline", text: $outline, axis: .vertical)
                            .focused($focusedField, equals: .outline)
                            .lineLimit(5...10)
                        TextField("Notes", text: $notes, axis: .vertical)
                            .focused($focusedField, equals: .notes)
                            .lineLimit(5...10)
                    }

                    // Emoji Reaction Selector
                    Section {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("How did this sermon make you feel?")
                                .font(.subheadline)
                                .foregroundColor(.secondary)

                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 50))], spacing: 12) {
                                ForEach(reactionEmojis, id: \.self) { emoji in
                                    EmojiButton(emoji: emoji, isSelected: selectedReaction == emoji) {
                                        selectedReaction = emoji
                                    }
                                }
                            }

                            if !selectedReaction.isEmpty {
                                HStack {
                                    Text("Selected:")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Text(selectedReaction)
                                        .font(.title)
                                }
                            }
                        }
                        .padding(.vertical, 8)
                    } header: {
                        Text("Reaction (optional)")
                    }
                }

                // Sticky Save Button at Bottom
                VStack(spacing: 0) {
                    Divider()

                    Button(action: {
                        saveSermon()
                    }) {
                        Text("Save This Sermon")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                (title.isEmpty || scripture.isEmpty) ? Color.gray : Color.purple
                            )
                            .cornerRadius(12)
                            .padding(.horizontal)
                            .padding(.vertical, 12)
                    }
                    .disabled(title.isEmpty || scripture.isEmpty)
                }
                #if os(macOS)
                .background(Color(NSColor.windowBackgroundColor))
                #else
                .background(Color(UIColor.systemGroupedBackground))
                #endif
            }
            .navigationTitle("New Sermon")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .onTapGesture {
                // Dismiss keyboard and suggestions when tapping outside
                focusedField = nil
                showLocationSuggestions = false
                showSpeakerSuggestions = false
            }
        }
    }

    private func saveSermon() {
        let sermon = Sermon(
            title: title,
            scripture: scripture,
            location: location,
            speaker: speaker,
            outline: outline,
            notes: notes,
            date: Date(),
            serviceDate: serviceDate,
            reaction: selectedReaction
        )
        sermonStore.addSermon(sermon)

        // Call the completion handler with saved sermon
        onSermonSaved(sermon)

        // Clear form and dismiss
        title = ""
        scripture = ""
        location = ""
        speaker = ""
        outline = ""
        notes = ""
        serviceDate = Date()
        selectedReaction = ""
        dismiss()
    }

    private func searchScripture() {
        // Format scripture for URL (remove spaces, special characters)
        let searchQuery = scripture.replacingOccurrences(of: " ", with: "+")

        // Open Bible Gateway with the scripture
        if let url = URL(string: "https://www.biblegateway.com/passage/?search=\(searchQuery)&version=NIV") {
            #if os(macOS)
            NSWorkspace.shared.open(url)
            #else
            UIApplication.shared.open(url)
            #endif
        }
    }
}

// MARK: - Sermon Row View
struct SermonRowView: View {
    let sermon: Sermon

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(sermon.title)
                .font(.headline)
            Text(sermon.scripture)
                .font(.subheadline)
                .foregroundColor(.secondary)

            HStack(spacing: 8) {
                Text(sermon.serviceDate, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)

                if !sermon.reaction.isEmpty {
                    Text("•")
                        .foregroundColor(.secondary)
                    HStack(spacing: 4) {
                        Text("Reaction:")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(sermon.reaction)
                            .font(.caption)
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Sermon Detail View
struct SermonDetailView: View {
    @Environment(SermonStore.self) private var sermonStore
    let sermon: Sermon

    @State private var isEditing = false
    @State private var editedTitle: String
    @State private var editedScripture: String
    @State private var editedLocation: String
    @State private var editedSpeaker: String
    @State private var editedOutline: String
    @State private var editedNotes: String
    @State private var editedReaction: String
    @State private var showShareSheet = false

    init(sermon: Sermon) {
        self.sermon = sermon
        _editedTitle = State(initialValue: sermon.title)
        _editedScripture = State(initialValue: sermon.scripture)
        _editedLocation = State(initialValue: sermon.location)
        _editedSpeaker = State(initialValue: sermon.speaker)
        _editedOutline = State(initialValue: sermon.outline)
        _editedNotes = State(initialValue: sermon.notes)
        _editedReaction = State(initialValue: sermon.reaction)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header Section
                VStack(alignment: .leading, spacing: 8) {
                    if isEditing {
                        TextField("Sermon Title", text: $editedTitle)
                            .font(.system(size: 28, weight: .bold))
                    } else {
                        Text(sermon.title)
                            .font(.system(size: 28, weight: .bold))
                    }

                    if isEditing {
                        TextField("Scripture", text: $editedScripture)
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.purple)
                    } else {
                        Text(sermon.scripture)
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.purple)
                    }
                }

                // Metadata Section
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 4) {
                        Image(systemName: "calendar")
                            .font(.system(size: 14))
                        Text(sermon.serviceDate.formatted(date: .long, time: .omitted))
                            .font(.system(size: 14))
                    }
                    .foregroundColor(.secondary)

                    if isEditing || !sermon.location.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "mappin.circle.fill")
                                .font(.system(size: 14))
                            if isEditing {
                                TextField("Location", text: $editedLocation)
                                    .font(.system(size: 14))
                            } else {
                                Text(sermon.location)
                                    .font(.system(size: 14))
                            }
                        }
                        .foregroundColor(.secondary)
                    }

                    if isEditing || !sermon.speaker.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "person.fill")
                                .font(.system(size: 14))
                            if isEditing {
                                TextField("Speaker", text: $editedSpeaker)
                                    .font(.system(size: 14))
                            } else {
                                Text(sermon.speaker)
                                    .font(.system(size: 14))
                            }
                        }
                        .foregroundColor(.secondary)
                    }

                    if !sermon.reaction.isEmpty {
                        HStack(spacing: 8) {
                            Text(sermon.reaction)
                                .font(.system(size: 32))
                            Text("How this sermon made me feel")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                        }
                    }
                }

                Divider()

                // Outline Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("OUTLINE")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.secondary)

                    if isEditing {
                        TextEditor(text: $editedOutline)
                            .font(.system(size: 16))
                            .frame(minHeight: 100)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.secondary.opacity(0.3), lineWidth: 1)
                            )
                    } else {
                        Text(sermon.outline.isEmpty ? "No outline added" : sermon.outline)
                            .font(.system(size: 16))
                            .foregroundColor(sermon.outline.isEmpty ? .secondary : .primary)
                    }
                }

                Divider()

                // Notes Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("NOTES")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.secondary)

                    if isEditing {
                        TextEditor(text: $editedNotes)
                            .font(.system(size: 16))
                            .frame(minHeight: 150)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.secondary.opacity(0.3), lineWidth: 1)
                            )
                    } else {
                        Text(sermon.notes.isEmpty ? "No notes added" : sermon.notes)
                            .font(.system(size: 16))
                            .foregroundColor(sermon.notes.isEmpty ? .secondary : .primary)
                    }
                }
            }
            .padding()
        }
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            ToolbarItem(placement: {
                #if os(iOS)
                return .navigationBarTrailing
                #else
                return .automatic
                #endif
            }()) {
                HStack(spacing: 12) {
                    Button(action: {
                        showShareSheet = true
                    }) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 18))
                    }

                    if isEditing {
                        Button(action: saveChanges) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 24))
                                .foregroundColor(.purple)
                        }
                    } else {
                        Button(action: {
                            isEditing = true
                        }) {
                            Text("Edit")
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: [generateShareText()])
        }
    }

    private func saveChanges() {
        // Find and update the sermon in the store
        if let index = sermonStore.sermons.firstIndex(where: { $0.id == sermon.id }) {
            sermonStore.sermons[index].title = editedTitle
            sermonStore.sermons[index].scripture = editedScripture
            sermonStore.sermons[index].location = editedLocation
            sermonStore.sermons[index].speaker = editedSpeaker
            sermonStore.sermons[index].outline = editedOutline
            sermonStore.sermons[index].notes = editedNotes
            sermonStore.sermons[index].reaction = editedReaction
        }
        isEditing = false
    }

    private func generateShareText() -> String {
        var text = "📖 \(sermon.title)\n\n"
        text += "Scripture: \(sermon.scripture)\n"
        if !sermon.location.isEmpty {
            text += "Location: \(sermon.location)\n"
        }
        if !sermon.speaker.isEmpty {
            text += "Speaker: \(sermon.speaker)\n"
        }
        text += "Date: \(sermon.serviceDate.formatted(date: .long, time: .omitted))\n"
        if !sermon.reaction.isEmpty {
            text += "Reaction: \(sermon.reaction)\n"
        }
        text += "\n"
        if !sermon.outline.isEmpty {
            text += "OUTLINE:\n\(sermon.outline)\n\n"
        }
        if !sermon.notes.isEmpty {
            text += "NOTES:\n\(sermon.notes)\n"
        }
        return text
    }
}

struct InfoRow: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.body)
        }
    }
}

// MARK: - Emoji Button Helper
struct EmojiButton: View {
    let emoji: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(emoji)
                .font(.system(size: 32))
                .frame(width: 50, height: 50)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(isSelected ? Color.purple.opacity(0.2) : Color.secondary.opacity(0.1))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(isSelected ? Color.purple : Color.clear, lineWidth: 2)
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Bottom Refreshable ScrollView with UIRefreshControl
#if os(iOS)
import UIKit

struct BottomRefreshableScrollView<Content: View>: UIViewControllerRepresentable {
    @Binding var isRefreshing: Bool
    let scriptureReference: String
    let scriptureText: String
    let onRefresh: () -> Void
    let content: Content

    init(
        isRefreshing: Binding<Bool>,
        scriptureReference: String,
        scriptureText: String,
        onRefresh: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        self._isRefreshing = isRefreshing
        self.scriptureReference = scriptureReference
        self.scriptureText = scriptureText
        self.onRefresh = onRefresh
        self.content = content()
    }

    func makeUIViewController(context: Context) -> BottomRefreshViewController<Content> {
        let controller = BottomRefreshViewController(
            rootView: content,
            scriptureReference: scriptureReference,
            scriptureText: scriptureText,
            onRefresh: onRefresh
        )
        return controller
    }

    func updateUIViewController(_ uiViewController: BottomRefreshViewController<Content>, context: Context) {
        uiViewController.hostingController.rootView = content
    }
}

class BottomRefreshViewController<Content: View>: UIViewController, UIScrollViewDelegate {
    let hostingController: UIHostingController<Content>
    let scrollView: UIScrollView
    let refreshControl: UIRefreshControl
    let scriptureLabel: UILabel
    let referenceLabel: UILabel
    let onRefresh: () -> Void

    private var isRefreshing = false
    private var contentOffsetObservation: NSKeyValueObservation?

    init(rootView: Content, scriptureReference: String, scriptureText: String, onRefresh: @escaping () -> Void) {
        self.hostingController = UIHostingController(rootView: rootView)
        self.scrollView = UIScrollView()
        self.refreshControl = UIRefreshControl()
        self.onRefresh = onRefresh

        // Create scripture labels
        self.referenceLabel = UILabel()
        self.scriptureLabel = UILabel()

        super.init(nibName: nil, bundle: nil)

        // Configure reference label
        referenceLabel.text = scriptureReference
        referenceLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        referenceLabel.textColor = UIColor(red: 0.4, green: 0.4, blue: 0.4, alpha: 1.0) // #666
        referenceLabel.textAlignment = .center

        // Configure scripture label
        scriptureLabel.text = scriptureText
        scriptureLabel.font = UIFont.systemFont(ofSize: 14)
        scriptureLabel.textColor = UIColor(red: 0.4, green: 0.4, blue: 0.4, alpha: 1.0) // #666
        scriptureLabel.textAlignment = .center
        scriptureLabel.numberOfLines = 0

        // Configure refresh control
        refreshControl.backgroundColor = .clear
        refreshControl.tintColor = .clear // Hide spinner
        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)

        // Add scripture labels to refresh control
        let stackView = UIStackView(arrangedSubviews: [referenceLabel, scriptureLabel])
        stackView.axis = .vertical
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false
        refreshControl.addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: refreshControl.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: refreshControl.centerYAnchor),
            stackView.leadingAnchor.constraint(greaterThanOrEqualTo: refreshControl.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(lessThanOrEqualTo: refreshControl.trailingAnchor, constant: -20)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        // Setup scroll view
        scrollView.delegate = self
        scrollView.backgroundColor = .clear
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)

        // Setup hosting controller
        addChild(hostingController)
        scrollView.addSubview(hostingController.view)
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false
        hostingController.didMove(toParent: self)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            hostingController.view.topAnchor.constraint(equalTo: scrollView.topAnchor),
            hostingController.view.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            hostingController.view.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            hostingController.view.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            hostingController.view.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])

        // Observe content offset for bottom overscroll
        contentOffsetObservation = scrollView.observe(\.contentOffset, options: [.new]) { [weak self] scrollView, _ in
            self?.handleContentOffset(scrollView)
        }
    }

    private func handleContentOffset(_ scrollView: UIScrollView) {
        let contentHeight = scrollView.contentSize.height
        let scrollViewHeight = scrollView.bounds.height
        let bottomEdge = scrollView.contentOffset.y + scrollViewHeight
        let bottomOverscroll = bottomEdge - contentHeight

        // Check if overscrolling past bottom
        if bottomOverscroll > 50 && !isRefreshing {
            // Show refresh control at bottom
            if refreshControl.superview == nil {
                scrollView.addSubview(refreshControl)
                refreshControl.frame = CGRect(
                    x: 0,
                    y: contentHeight,
                    width: scrollView.bounds.width,
                    height: 60
                )
            }

            // Update position
            refreshControl.frame.origin.y = contentHeight

            // Start refreshing when dragged far enough and released
            if !scrollView.isDragging && !refreshControl.isRefreshing {
                startRefreshing()
            }
        }
    }

    private func startRefreshing() {
        guard !isRefreshing else { return }
        isRefreshing = true
        refreshControl.beginRefreshing()

        // Trigger refresh callback
        onRefresh()

        // Auto-dismiss after short delay (simulating network request)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.endRefreshing()
        }
    }

    private func endRefreshing() {
        refreshControl.endRefreshing()
        isRefreshing = false

        // Remove refresh control from view
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.refreshControl.removeFromSuperview()
        }
    }

    @objc private func handleRefresh() {
        // Handled by KVO observer
    }

    deinit {
        contentOffsetObservation?.invalidate()
    }
}
#else
// macOS fallback
struct BottomRefreshableScrollView<Content: View>: View {
    @Binding var isRefreshing: Bool
    let scriptureReference: String
    let scriptureText: String
    let onRefresh: () -> Void
    let content: Content

    init(
        isRefreshing: Binding<Bool>,
        scriptureReference: String,
        scriptureText: String,
        onRefresh: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        self._isRefreshing = isRefreshing
        self.scriptureReference = scriptureReference
        self.scriptureText = scriptureText
        self.onRefresh = onRefresh
        self.content = content()
    }

    var body: some View {
        ScrollView {
            content
        }
    }
}
#endif

// MARK: - Share Sheet for iOS
#if os(iOS)
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
    }
}
#else
// macOS placeholder
struct ShareSheet: View {
    let items: [Any]
    var body: some View {
        Text("Share not available on macOS")
    }
}
#endif

// MARK: - Toast Notification View
struct ToastView: View {
    let message: String
    let sermon: Sermon?
    @Binding var isShowing: Bool
    @State private var showSermonDetail = false

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.green)

                VStack(alignment: .leading, spacing: 4) {
                    Text(message)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.primary)

                    if sermon != nil {
                        Button(action: {
                            showSermonDetail = true
                        }) {
                            Text("View Sermon →")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.purple)
                        }
                    }
                }

                Spacer()

                Button(action: {
                    withAnimation {
                        isShowing = false
                    }
                }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    #if os(macOS)
                    .fill(Color(NSColor.windowBackgroundColor))
                    #else
                    .fill(Color(UIColor.systemBackground))
                    #endif
                    .shadow(color: Color.black.opacity(0.15), radius: 10, x: 0, y: 4)
            )
            .padding(.horizontal, 16)
        }
        .sheet(isPresented: $showSermonDetail) {
            if let sermon = sermon {
                NavigationStack {
                    SermonDetailView(sermon: sermon)
                }
            }
        }
        .onAppear {
            // Auto-dismiss after 5 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                withAnimation {
                    isShowing = false
                }
            }
        }
    }
}

// MARK: - Scripture Detail View (Bible API Integration)
struct ScriptureDetailSheet: View {
    let scriptureReference: String
    @Environment(\.dismiss) private var dismiss
    @State private var scriptureText: String = ""
    @State private var isLoading = true
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Reference header
                    Text(scriptureReference)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.purple)
                        .padding(.horizontal)
                        .padding(.top, 20)

                    if isLoading {
                        ProgressView("Loading scripture...")
                            .padding()
                    } else if let error = errorMessage {
                        VStack(spacing: 16) {
                            Image(systemName: "exclamationmark.triangle")
                                .font(.system(size: 48))
                                .foregroundColor(.orange)

                            Text("Could not load scripture")
                                .font(.headline)

                            Text(error)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)

                            Button(action: {
                                Task {
                                    await loadScripture()
                                }
                            }) {
                                Text("Try Again")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 24)
                                    .padding(.vertical, 12)
                                    .background(Color.purple)
                                    .cornerRadius(10)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                    } else {
                        Text(scriptureText)
                            .font(.system(size: 18))
                            .lineSpacing(8)
                            .padding(.horizontal)
                    }

                    Spacer(minLength: 40)
                }
            }
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: {
                    #if os(iOS)
                    return .navigationBarTrailing
                    #else
                    return .automatic
                    #endif
                }()) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .task {
                await loadScripture()
            }
        }
    }

    private func loadScripture() async {
        isLoading = true
        errorMessage = nil

        do {
            let data = try await BibleAPIService.shared.fetchScripture(scriptureReference)
            scriptureText = data.content
                .replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }
}

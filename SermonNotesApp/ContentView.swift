import SwiftUI
import PhotosUI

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
                    selectedTab: $selectedTab,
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
    @State private var showSearchResults = false
    @State private var searchQuery = ""
    @State private var dailyScripture: InspiringScripture = InspiringScripture.random()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Sticky Header
                VStack(alignment: .leading, spacing: 12) {
                    Text("My Sermon Notes")
                        .font(.system(size: 34, weight: .bold))
                    Text("\(sermonStore.sermons.count) sermons")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    // Search Bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        TextField("Search sermons...", text: $searchQuery)
                            .textFieldStyle(.plain)
                            .onSubmit {
                                if !searchQuery.isEmpty {
                                    showSearchResults = true
                                }
                            }
                        if !searchQuery.isEmpty {
                            Button(action: {
                                searchQuery = ""
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.secondary)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(10)
                    .background(Color.secondary.opacity(0.1))
                    .cornerRadius(10)
                    .onTapGesture {
                        // Tapping search bar also shows results if there's a query
                        if !searchQuery.isEmpty {
                            showSearchResults = true
                        }
                    }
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

                // Scrollable Content (includes scripture at bottom)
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

                        // Padding before scripture section
                        Spacer()
                            .frame(height: 60)

                        // Scripture Section (scroll down to see)
                        VStack(spacing: 16) {
                            Text(dailyScripture.reference)
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(Color(hex: "808080"))

                            Text(dailyScripture.text)
                                .font(.system(size: 16))
                                .foregroundColor(Color(hex: "666666"))
                                .multilineTextAlignment(.center)
                                .lineSpacing(6)
                                .padding(.horizontal, 24)
                        }
                        .padding(.vertical, 32)
                        .frame(maxWidth: .infinity)
                        #if os(macOS)
                        .background(Color(NSColor.windowBackgroundColor).opacity(0.5))
                        #else
                        .background(Color(UIColor.secondarySystemBackground).opacity(0.5))
                        #endif
                        .cornerRadius(16)
                        .padding(.horizontal)

                        // Bottom spacing for safe area
                        Spacer()
                            .frame(height: 40)
                    }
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
            .sheet(isPresented: $showSearchResults) {
                SearchResultsSheet(searchQuery: $searchQuery)
            }
            .onAppear {
                // Randomize scripture on each session
                dailyScripture = InspiringScripture.random()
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

// MARK: - View Offset Preference Key
struct ViewOffsetKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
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
    @State private var showSearchResults = false
    @State private var searchQuery = ""

    enum BrowseMode: String, CaseIterable {
        case all = "View All"
        case scripture = "By Scripture"
        case location = "By Location"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    TextField("Search sermons...", text: $searchQuery)
                        .textFieldStyle(.plain)
                        .onSubmit {
                            if !searchQuery.isEmpty {
                                showSearchResults = true
                            }
                        }
                    if !searchQuery.isEmpty {
                        Button(action: {
                            searchQuery = ""
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.secondary)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(10)
                .background(Color.secondary.opacity(0.1))
                .cornerRadius(10)
                .padding(.horizontal)
                .padding(.top, 8)
                .onTapGesture {
                    if !searchQuery.isEmpty {
                        showSearchResults = true
                    }
                }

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
            .sheet(isPresented: $showSearchResults) {
                SearchResultsSheet(searchQuery: $searchQuery)
            }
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

// MARK: - Search Results Sheet
struct SearchResultsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(SermonStore.self) private var sermonStore
    @Binding var searchQuery: String

    var searchResults: [Sermon] {
        sermonStore.searchSermons(query: searchQuery)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if searchResults.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 60))
                            .foregroundColor(.secondary)
                        Text("No results for \"\(searchQuery)\"")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        Text("Try searching for different keywords")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        Section {
                            Text("\(searchResults.count) result\(searchResults.count == 1 ? "" : "s") for \"\(searchQuery)\"")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }

                        ForEach(searchResults) { sermon in
                            NavigationLink(destination: SermonDetailView(sermon: sermon)) {
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Text(sermon.title)
                                            .font(.headline)
                                        Spacer()
                                        if !sermon.reaction.isEmpty {
                                            Text(sermon.reaction)
                                        }
                                    }

                                    Text(sermon.scripture)
                                        .font(.subheadline)
                                        .foregroundColor(.purple)

                                    HStack {
                                        if !sermon.speaker.isEmpty {
                                            Text(sermon.speaker)
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                        if !sermon.location.isEmpty {
                                            Text("•")
                                                .foregroundColor(.secondary)
                                            Text(sermon.location)
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                        Spacer()
                                        Text(sermon.serviceDate, style: .date)
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Search Results")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - New Sermon View with Autocomplete
struct NewSermonView: View {
    @Binding var selectedTab: Int
    @Environment(SermonStore.self) private var sermonStore

    let onSermonSaved: (Sermon) -> Void

    @State private var title = ""
    @State private var location = ""
    @State private var speaker = ""
    @State private var scripture = ""
    @State private var sermonLink = ""
    @State private var outline = ""
    @State private var notes = ""
    @State private var serviceDate = Date()
    @State private var selectedReaction = ""
    @State private var selectedPhotos: [Data] = []

    @State private var scriptureValidationMessage: String?
    @State private var showCancelConfirmation = false
    @State private var showPhotoPicker = false
    @State private var showAddLocationSpeaker = false
    @State private var addLocationSpeakerType: LocationSpeakerType = .location
    @FocusState private var focusedField: Field?

    enum Field {
        case title, scripture, sermonLink, outline, notes
    }

    enum LocationSpeakerType {
        case location
        case speaker
    }

    var hasContent: Bool {
        !title.isEmpty || !scripture.isEmpty || !location.isEmpty ||
        !speaker.isEmpty || !sermonLink.isEmpty || !outline.isEmpty ||
        !notes.isEmpty || !selectedReaction.isEmpty || !selectedPhotos.isEmpty
    }

    var isScriptureValid: Bool {
        scripture.isEmpty || ScriptureValidator.isValidFormat(scripture)
    }

    let reactionEmojis = ["😊", "🙏", "❤️", "😢", "✨", "🙌", "💡", "🔥", "😇", "💪", "🌟", "🎯"]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Form {
                    Section {
                        TextField("Sermon Title", text: $title)
                            .focused($focusedField, equals: .title)

                        DatePicker("Service Date", selection: $serviceDate, displayedComponents: .date)
                    } header: {
                        Text("Basic Info (Title required)")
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
                        Text("Scripture")
                    } footer: {
                        if let message = scriptureValidationMessage {
                            Text(message)
                                .font(.caption)
                                .foregroundColor(.orange)
                        }
                    }

                    // Location
                    Section {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                // Show selected location as a tag if exists
                                if !location.isEmpty {
                                    HStack(spacing: 6) {
                                        Text(location)
                                        Button(action: {
                                            location = ""
                                        }) {
                                            Image(systemName: "xmark.circle.fill")
                                                .foregroundColor(.secondary)
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                    .font(.subheadline)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.blue.opacity(0.15))
                                    .foregroundColor(.blue)
                                    .cornerRadius(16)
                                }

                                // Show recent locations only if none selected
                                if location.isEmpty {
                                    ForEach(sermonStore.recentLocations.prefix(5), id: \.self) { recentLocation in
                                        Button(action: {
                                            location = recentLocation
                                        }) {
                                            Text(recentLocation)
                                                .font(.subheadline)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 6)
                                                .background(Color.blue.opacity(0.1))
                                                .foregroundColor(.blue)
                                                .cornerRadius(16)
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }

                                Button(action: {
                                    addLocationSpeakerType = .location
                                    showAddLocationSpeaker = true
                                }) {
                                    HStack(spacing: 4) {
                                        Image(systemName: "plus.circle.fill")
                                        Text("Add new church")
                                    }
                                    .font(.subheadline)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.blue.opacity(0.2))
                                    .foregroundColor(.blue)
                                    .cornerRadius(16)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    } header: {
                        Text("Location")
                    }

                    // Speaker
                    Section {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                // Show selected speaker as a tag if exists
                                if !speaker.isEmpty {
                                    HStack(spacing: 6) {
                                        Text(speaker)
                                        Button(action: {
                                            speaker = ""
                                        }) {
                                            Image(systemName: "xmark.circle.fill")
                                                .foregroundColor(.secondary)
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                    .font(.subheadline)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.purple.opacity(0.15))
                                    .foregroundColor(.purple)
                                    .cornerRadius(16)
                                }

                                // Show recent speakers only if none selected
                                if speaker.isEmpty {
                                    ForEach(sermonStore.recentSpeakers.prefix(5), id: \.self) { recentSpeaker in
                                        Button(action: {
                                            speaker = recentSpeaker
                                        }) {
                                            Text(recentSpeaker)
                                                .font(.subheadline)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 6)
                                                .background(Color.purple.opacity(0.1))
                                                .foregroundColor(.purple)
                                                .cornerRadius(16)
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }

                                Button(action: {
                                    addLocationSpeakerType = .speaker
                                    showAddLocationSpeaker = true
                                }) {
                                    HStack(spacing: 4) {
                                        Image(systemName: "plus.circle.fill")
                                        Text("Add new pastor")
                                    }
                                    .font(.subheadline)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.purple.opacity(0.2))
                                    .foregroundColor(.purple)
                                    .cornerRadius(16)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    } header: {
                        Text("Speaker")
                    }

                    Section("Sermon Content") {
                        TextField("Outline", text: $outline, axis: .vertical)
                            .focused($focusedField, equals: .outline)
                            .lineLimit(5...10)
                        TextField("Notes", text: $notes, axis: .vertical)
                            .focused($focusedField, equals: .notes)
                            .lineLimit(5...10)
                    }

                    // Sermon Link
                    Section {
                        TextField("Sermon Link (YouTube, podcast, etc.)", text: $sermonLink)
                            .focused($focusedField, equals: .sermonLink)
                            .keyboardType(.URL)
                            .autocapitalization(.none)
                    } header: {
                        Text("Sermon Link")
                    } footer: {
                        Text("Link to sermon recording or video")
                            .font(.caption)
                    }

                    // Photos Section
                    Section {
                        VStack(alignment: .leading, spacing: 12) {
                            Button(action: {
                                showPhotoPicker = true
                            }) {
                                HStack {
                                    Image(systemName: "photo.on.rectangle.angled")
                                        .font(.system(size: 20))
                                    Text("Add Photos")
                                        .font(.body)
                                }
                                .foregroundColor(.purple)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.purple.opacity(0.1))
                                .cornerRadius(8)
                            }
                            .buttonStyle(PlainButtonStyle())

                            // Display selected photos
                            if !selectedPhotos.isEmpty {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 12) {
                                        ForEach(Array(selectedPhotos.enumerated()), id: \.offset) { index, photoData in
                                            ZStack(alignment: .topTrailing) {
                                                if let uiImage = UIImage(data: photoData) {
                                                    Image(uiImage: uiImage)
                                                        .resizable()
                                                        .aspectRatio(contentMode: .fill)
                                                        .frame(width: 100, height: 100)
                                                        .clipped()
                                                        .cornerRadius(8)
                                                }

                                                Button(action: {
                                                    selectedPhotos.remove(at: index)
                                                }) {
                                                    Image(systemName: "xmark.circle.fill")
                                                        .foregroundColor(.white)
                                                        .background(Circle().fill(Color.red))
                                                        .font(.system(size: 20))
                                                }
                                                .offset(x: 5, y: -5)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.vertical, 8)
                    } header: {
                        Text("Photos")
                    } footer: {
                        Text("Add photos of bulletin, notes, or other mementos")
                            .font(.caption)
                    }

                    // Reaction (Moved to bottom)
                    Section {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(reactionEmojis, id: \.self) { emoji in
                                    Button(action: {
                                        if selectedReaction == emoji {
                                            selectedReaction = ""
                                        } else {
                                            selectedReaction = emoji
                                        }
                                    }) {
                                        Text(emoji)
                                            .font(.system(size: 32))
                                            .padding(12)
                                            .background(
                                                selectedReaction == emoji ?
                                                Color.purple.opacity(0.2) :
                                                Color.secondary.opacity(0.1)
                                            )
                                            .cornerRadius(12)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                        }
                    } header: {
                        Text("Reaction")
                    } footer: {
                        if !selectedReaction.isEmpty {
                            Text("Selected: \(selectedReaction)")
                                .font(.caption)
                        }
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
                                title.isEmpty ? Color.gray : Color.purple
                            )
                            .cornerRadius(12)
                            .padding(.horizontal)
                            .padding(.vertical, 12)
                    }
                    .disabled(title.isEmpty)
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
                        if hasContent {
                            showCancelConfirmation = true
                        } else {
                            clearFormAndGoHome()
                        }
                    }
                }
            }
            .alert("Discard Changes?", isPresented: $showCancelConfirmation) {
                Button("Keep Editing", role: .cancel) { }
                Button("Discard", role: .destructive) {
                    clearFormAndGoHome()
                }
            } message: {
                Text("You have unsaved changes. Are you sure you want to discard them?")
            }
            .sheet(isPresented: $showPhotoPicker) {
                PhotoPickerView(selectedPhotos: $selectedPhotos)
            }
            .sheet(isPresented: $showAddLocationSpeaker) {
                AddLocationSpeakerSheet(
                    type: addLocationSpeakerType,
                    location: $location,
                    speaker: $speaker
                )
            }
            .onTapGesture {
                // Dismiss keyboard when tapping outside
                focusedField = nil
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
            reaction: selectedReaction,
            sermonLink: sermonLink
        )
        sermonStore.addSermon(sermon)

        // Call the completion handler with saved sermon
        onSermonSaved(sermon)

        // Clear form
        clearForm()
    }

    private func clearForm() {
        title = ""
        scripture = ""
        location = ""
        speaker = ""
        sermonLink = ""
        outline = ""
        notes = ""
        serviceDate = Date()
        selectedReaction = ""
        selectedPhotos = []
    }

    private func clearFormAndGoHome() {
        clearForm()
        selectedTab = 0
    }

    private func searchScripture() {
        // Format scripture for URL (replace spaces with +)
        let searchQuery = scripture.replacingOccurrences(of: " ", with: "+")

        // Open Bible.com with the scripture
        if let url = URL(string: "https://www.bible.com/search/bible?q=\(searchQuery)") {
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
    @State private var editedSermonLink: String
    @State private var editedOutline: String
    @State private var editedNotes: String
    @State private var editedReaction: String
    @State private var showShareSheet = false
    @State private var showAddComment = false
    @State private var newCommentText = ""

    init(sermon: Sermon) {
        self.sermon = sermon
        _editedTitle = State(initialValue: sermon.title)
        _editedScripture = State(initialValue: sermon.scripture)
        _editedLocation = State(initialValue: sermon.location)
        _editedSpeaker = State(initialValue: sermon.speaker)
        _editedSermonLink = State(initialValue: sermon.sermonLink)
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

                    // Sermon Link
                    if isEditing || !sermon.sermonLink.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "link.circle.fill")
                                .font(.system(size: 14))
                            if isEditing {
                                TextField("Sermon Link", text: $editedSermonLink)
                                    .font(.system(size: 14))
                                    .keyboardType(.URL)
                                    .autocapitalization(.none)
                            } else {
                                if let url = URL(string: sermon.sermonLink) {
                                    Link(sermon.sermonLink, destination: url)
                                        .font(.system(size: 14))
                                        .lineLimit(1)
                                } else {
                                    Text(sermon.sermonLink)
                                        .font(.system(size: 14))
                                }
                            }
                        }
                        .foregroundColor(.blue)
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

                Divider()

                // Comments Section
                VStack(alignment: .leading, spacing: 16) {
                    Text("COMMENTS")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.secondary)

                    // Existing comments
                    if !sermon.comments.isEmpty {
                        ForEach(sermon.comments) { comment in
                            VStack(alignment: .leading, spacing: 8) {
                                Text(comment.text)
                                    .font(.system(size: 15))
                                    .foregroundColor(.primary)

                                Text(comment.date, style: .relative)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.secondary.opacity(0.1))
                            .cornerRadius(8)
                        }
                    }

                    // Add comment interface
                    if showAddComment {
                        VStack(spacing: 0) {
                            HStack(alignment: .bottom, spacing: 12) {
                                TextField("Add a comment...", text: $newCommentText, axis: .vertical)
                                    .font(.system(size: 15))
                                    .lineLimit(3)
                                    .padding(12)
                                    .background(Color.secondary.opacity(0.1))
                                    .cornerRadius(8)

                                Button(action: postComment) {
                                    Text("Post")
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 10)
                                        .background(newCommentText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.gray : Color.purple)
                                        .cornerRadius(8)
                                }
                                .disabled(newCommentText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                            }
                        }
                    } else {
                        // Zero state - Add comment button
                        Button(action: {
                            showAddComment = true
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "bubble.left")
                                    .font(.system(size: 16))
                                Text("Add comment")
                                    .font(.system(size: 15))
                            }
                            .foregroundColor(.purple)
                            .padding(12)
                            .frame(maxWidth: .infinity)
                            .background(Color.purple.opacity(0.1))
                            .cornerRadius(8)
                        }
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
            sermonStore.sermons[index].sermonLink = editedSermonLink
            sermonStore.sermons[index].outline = editedOutline
            sermonStore.sermons[index].notes = editedNotes
            sermonStore.sermons[index].reaction = editedReaction
        }
        isEditing = false
    }

    private func postComment() {
        let trimmedText = newCommentText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedText.isEmpty else { return }

        let newComment = SermonComment(text: trimmedText)

        // Find and update the sermon in the store
        if let index = sermonStore.sermons.firstIndex(where: { $0.id == sermon.id }) {
            sermonStore.sermons[index].comments.append(newComment)
        }

        // Reset state
        newCommentText = ""
        showAddComment = false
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
        if !sermon.sermonLink.isEmpty {
            text += "Link: \(sermon.sermonLink)\n"
        }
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
        // Comments are NOT included in share (personal only)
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

// MARK: - Add Location/Speaker Sheet
struct AddLocationSpeakerSheet: View {
    @Environment(\.dismiss) private var dismiss
    let type: NewSermonView.LocationSpeakerType
    @Binding var location: String
    @Binding var speaker: String
    @State private var inputText = ""
    @FocusState private var isTextFieldFocused: Bool

    var title: String {
        type == .location ? "Add Location" : "Add Speaker"
    }

    var placeholder: String {
        type == .location ? "Church / Location" : "Pastor / Speaker"
    }

    var iconName: String {
        type == .location ? "mappin.circle.fill" : "person.fill"
    }

    var iconColor: Color {
        type == .location ? .blue : .purple
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                VStack(spacing: 16) {
                    Image(systemName: iconName)
                        .font(.system(size: 60))
                        .foregroundColor(iconColor)

                    Text(title)
                        .font(.title2)
                        .fontWeight(.semibold)
                }
                .padding(.top, 40)

                VStack(alignment: .leading, spacing: 8) {
                    TextField(placeholder, text: $inputText)
                        .font(.body)
                        .padding()
                        .background(Color.secondary.opacity(0.1))
                        .cornerRadius(10)
                        .focused($isTextFieldFocused)

                    if inputText.isEmpty {
                        Text("Enter a new \(type == .location ? "location" : "speaker") name")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal)

                Spacer()

                Button(action: {
                    saveAndDismiss()
                }) {
                    Text("Add")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(inputText.isEmpty ? Color.gray : iconColor)
                        .cornerRadius(12)
                }
                .disabled(inputText.isEmpty)
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                isTextFieldFocused = true
            }
        }
    }

    private func saveAndDismiss() {
        let trimmed = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        if type == .location {
            location = trimmed
        } else {
            speaker = trimmed
        }

        dismiss()
    }
}

// MARK: - Photo Picker View
#if os(iOS)
struct PhotoPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedPhotos: [Data]
    @State private var selectedItems: [PhotosPickerItem] = []

    var body: some View {
        NavigationStack {
            VStack {
                PhotosPicker(
                    selection: $selectedItems,
                    maxSelectionCount: 10,
                    matching: .images
                ) {
                    VStack(spacing: 16) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.system(size: 60))
                            .foregroundColor(.purple)

                        Text("Select Photos")
                            .font(.headline)

                        Text("Choose up to 10 photos")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .onChange(of: selectedItems) { oldValue, newValue in
                    Task {
                        selectedPhotos.removeAll()

                        for item in newValue {
                            if let data = try? await item.loadTransferable(type: Data.self) {
                                selectedPhotos.append(data)
                            }
                        }

                        // Dismiss after photos are selected
                        if !selectedPhotos.isEmpty {
                            dismiss()
                        }
                    }
                }
            }
            .navigationTitle("Add Photos")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}
#else
// macOS placeholder
struct PhotoPickerView: View {
    @Binding var selectedPhotos: [Data]

    var body: some View {
        Text("Photo picker not available on macOS")
    }
}
#endif

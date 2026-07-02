import SwiftUI

/// Patient mood tab — layout aligned with web `MoodTrackerClient.tsx` (faces, tags, sliders, 7-day strip, history).
struct MoodTrackerView: View {
    @StateObject private var viewModel = MoodViewModel()
    @FocusState private var noteFocused: Bool
    @FocusState private var customTagFocused: Bool

    private let entryDateFormat: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM d · h:mm a"
        return f
    }()

    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    badgeRow

                    moodSection
                    tagsSection
                    notesSection
                    moreDetailSection
                    lastSevenSection

                    disclaimer
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 100)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color.attrangiBackground)

            saveBar
        }
        .navigationTitle("Mood")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink("History") {
                    MoodHistoryView(viewModel: viewModel)
                }
                .font(.subheadline.weight(.medium))
            }
        }
        .alert(viewModel.saveAlertTitle ?? "", isPresented: Binding(
            get: { viewModel.saveAlertTitle != nil },
            set: { cleared in
                if !cleared {
                    viewModel.saveAlertTitle = nil
                    viewModel.saveAlertMessage = nil
                }
            }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.saveAlertMessage ?? "")
        }
    }

    @ViewBuilder
    private var badgeRow: some View {
        if viewModel.streakBannerText != nil || !viewModel.secondaryBadges.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    if let streak = viewModel.streakBannerText {
                        streakPill(text: streak)
                    }
                    ForEach(Array(viewModel.secondaryBadges.enumerated()), id: \.offset) { _, b in
                        badgePill(icon: b.0, text: b.1)
                    }
                }
            }
        }
    }

    private func streakPill(text: String) -> some View {
        HStack(spacing: 4) {
            Text("🔥")
            Text(text)
                .font(.subheadline.weight(.medium))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Color.orange.opacity(0.15))
        .foregroundColor(.orange)
        .clipShape(Capsule())
    }

    private func badgePill(icon: String, text: String) -> some View {
        HStack(spacing: 4) {
            Text(icon)
            Text(text)
                .font(.caption.weight(.medium))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color(.secondarySystemGroupedBackground))
        .overlay(Capsule().stroke(Color(.separator), lineWidth: 1))
        .clipShape(Capsule())
    }

    private var moodSection: some View {
        moodCard {
            Text("How do you feel right now?")
                .font(.headline)
                .foregroundColor(.white)
            Text("Tap the face that fits best. You can adjust intensity below.")
                .font(.subheadline)
                .foregroundColor(.gray)

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 5),
                spacing: 10
            ) {
                ForEach(MoodOption.allCases) { opt in
                    let selected = viewModel.selectedMood == opt
                    Button {
                        viewModel.selectMood(opt)
                    } label: {
                        VStack(spacing: 4) {
                            Text(opt.emoji)
                                .font(.system(size: 26))
                            Text(opt.label)
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(selected ? Color.attrangiYellow.opacity(0.2) : Color.attrangiCard)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(selected ? Color.attrangiYellow : Color.white.opacity(0.1), lineWidth: selected ? 2 : 1)
                        )
                        .shadow(color: selected ? Color.attrangiYellow.opacity(0.3) : Color.clear, radius: 4)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, 8)

            if let v = viewModel.validationMessage {
                Text(v)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.red)
                    .padding(.top, 4)
                    .accessibilityAddTraits(.updatesFrequently)
            }

            LabeledMoodSlider(label: "Mood intensity", hint: "1 = low · 10 = strong", value: $viewModel.moodScore)
                .padding(.top, 8)
        }
    }

    private var tagsSection: some View {
        moodCard {
            Text("What’s going on?")
                .font(.headline)
                .foregroundColor(.white)
            Text("Pick any that apply. Add your own short tag if you like.")
                .font(.subheadline)
                .foregroundColor(.gray)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 92), spacing: 8)], alignment: .leading, spacing: 8) {
                ForEach(MoodPresetTags.all, id: \.self) { tag in
                    EmotionTagView(
                        title: tag,
                        isSelected: viewModel.selectedTags.contains(tag)
                    ) {
                        viewModel.toggleTag(tag)
                    }
                }
            }
            .padding(.top, 6)

            HStack(spacing: 10) {
                TextField("Custom tag", text: $viewModel.customTagInput)
                    .textFieldStyle(.roundedBorder)
                    .focused($customTagFocused)
                    .onSubmit { viewModel.addCustomTag() }
                Button("Add tag") {
                    viewModel.addCustomTag()
                }
                .buttonStyle(.bordered)
                .tint(.orange)
            }
            .padding(.top, 8)

            let customs = viewModel.customTagsSelected()
            if !customs.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("CUSTOM TAGS")
                        .font(.caption2.weight(.semibold))
                        .foregroundColor(.secondary)
                        .tracking(0.6)
                    Text("Tap a tag to remove it from this check-in.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    FlowTagWrap(tags: customs) { tag in
                        viewModel.toggleTag(tag)
                    }
                }
                .padding(.top, 10)
            }
        }
    }

    private var notesSection: some View {
        moodCard {
            Text("Notes")
                .font(.headline)
            Text("Optional — your space to reflect.")
                .font(.subheadline)
                .foregroundColor(.secondary)

            TextEditor(text: $viewModel.note)
                .focused($noteFocused)
                .frame(minHeight: 96, maxHeight: 180)
                .padding(8)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color(.separator), lineWidth: 1)
                )
                .padding(.top, 6)
        }
    }

    private var moreDetailSection: some View {
        moodCard {
            Text("More detail")
                .font(.headline)

            LabeledMoodSlider(label: "Energy", hint: "Low → high", value: $viewModel.energyLevel)
            LabeledMoodSlider(label: "Stress", hint: "Low → high", value: $viewModel.stressLevel)
            LabeledMoodSlider(label: "Sleep quality", hint: "1 rough · 10 rested", value: $viewModel.sleepQuality)
        }
    }

    private var lastSevenSection: some View {
        moodCard {
            HStack {
                Text("Last 7 days")
                    .font(.headline)
                Spacer()
                Text("\(viewModel.logsInLastSevenDays) logs")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            HStack(spacing: 4) {
                ForEach(Array(viewModel.lastSevenDayCells.enumerated()), id: \.offset) { _, cell in
                    VStack(spacing: 6) {
                        Text(cell.label.uppercased())
                            .font(.system(size: 9, weight: .medium))
                            .foregroundColor(.secondary)
                        ZStack {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(cell.entry != nil ? Color.orange.opacity(0.15) : Color(.secondarySystemGroupedBackground))
                                .frame(height: 52)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color(.separator), lineWidth: 1)
                                )
                            if let e = cell.entry {
                                Text(e.displayEmoji)
                                    .font(.title3)
                            } else {
                                Text("·")
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.top, 8)

            if let err = viewModel.errorMessage {
                Text(err)
                    .font(.caption)
                    .foregroundColor(.red)
                    .padding(.top, 6)
            }

            VStack(spacing: 10) {
                ForEach(Array(viewModel.moodEntries.prefix(14))) { entry in
                    moodHistoryRow(entry)
                }
            }
            .padding(.top, 14)

            if viewModel.moodEntries.isEmpty && !viewModel.isLoading {
                Text("Your check-ins will show up here. One tap a day is enough to start.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 8)
            }
        }
    }

    private func moodHistoryRow(_ entry: MoodEntry) -> some View {
        let open = viewModel.expandedEntryId == entry.id
        let customs = entry.emotionTags.filter { !MoodPresetTags.isPreset($0) }
        return VStack(alignment: .leading, spacing: 0) {
            Button {
                viewModel.toggleExpand(entryId: entry.id)
            } label: {
                HStack(alignment: .center, spacing: 12) {
                    Text(entry.displayEmoji)
                        .font(.title2)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(entryDateFormat.string(from: entry.date))
                            .font(.subheadline.weight(.medium))
                        Text("Score \(entry.moodScore)/10")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        if !customs.isEmpty {
                            Text("Custom: \(customs.joined(separator: ", "))")
                                .font(.caption)
                                .foregroundColor(.primary)
                                .lineLimit(2)
                        }
                    }
                    Spacer()
                    Image(systemName: open ? "chevron.up" : "chevron.down")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.secondary)
                }
                .padding(12)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if open {
                VStack(alignment: .leading, spacing: 10) {
                    let eLv = entry.energyLevel ?? 0
                    let sLv = entry.stressLevel ?? 0
                    let slLv = entry.sleepQuality ?? 0
                    if entry.energyLevel != nil || entry.stressLevel != nil || entry.sleepQuality != nil {
                        Text("Energy \(eLv)/10 · Stress \(sLv)/10 · Sleep \(slLv)/10")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    let presets = entry.emotionTags.filter { MoodPresetTags.isPreset($0) }
                    if !presets.isEmpty {
                        Text("Tags: \(presets.joined(separator: ", "))")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    if !customs.isEmpty {
                        Text("Custom tags")
                            .font(.caption.weight(.semibold))
                        FlowTagWrapReadOnly(tags: customs)
                    }
                    if !entry.note.isEmpty {
                        Text("Note: \(entry.note)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.secondarySystemGroupedBackground).opacity(0.5))
            }
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(.separator), lineWidth: 1)
        )
    }

    private var disclaimer: some View {
        Text("This tracker supports self-awareness and relapse prevention. It does not replace professional care. If you're in crisis, contact local emergency services or a helpline.")
            .font(.caption2)
            .foregroundColor(.secondary)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 8)
            .padding(.bottom, 24)
    }

    private var saveBar: some View {
        VStack(spacing: 0) {
            Divider()
            Button {
                noteFocused = false
                customTagFocused = false
                viewModel.saveMoodEntry()
            } label: {
                Group {
                    if viewModel.isLoading {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Save mood")
                            .font(.headline)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.attrangiOrange)
                .foregroundColor(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .disabled(viewModel.isLoading)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(.ultraThinMaterial)
        }
    }

    private func moodCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.attrangiCard)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
        )
    }
}

// MARK: - Custom tag chips (tap to remove)

private struct FlowTagWrap: View {
    let tags: [String]
    let onTap: (String) -> Void

    var body: some View {
        FlexibleTagChips(tags: tags, onTap: onTap)
    }
}

private struct FlowTagWrapReadOnly: View {
    let tags: [String]

    var body: some View {
        HStack(spacing: 6) {
            ForEach(tags, id: \.self) { t in
                Text(t)
                    .font(.caption.weight(.medium))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.orange.opacity(0.12))
                    .foregroundColor(.orange)
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(Color.orange.opacity(0.5), lineWidth: 1))
            }
        }
    }
}

/// Simple wrapping chip row for variable tag counts.
private struct FlexibleTagChips: View {
    let tags: [String]
    let onTap: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(Array(rows().enumerated()), id: \.offset) { _, row in
                HStack(spacing: 6) {
                    ForEach(row, id: \.self) { t in
                        Button {
                            onTap(t)
                        } label: {
                            HStack(spacing: 4) {
                                Text(t)
                                Image(systemName: "xmark")
                                    .font(.caption2.weight(.bold))
                                    .opacity(0.6)
                            }
                            .font(.caption.weight(.medium))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.orange.opacity(0.12))
                            .foregroundColor(.orange)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(Color.orange, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func rows() -> [[String]] {
        let perRow = 3
        var result: [[String]] = []
        var i = 0
        while i < tags.count {
            result.append(Array(tags[i ..< min(i + perRow, tags.count)]))
            i += perRow
        }
        return result
    }
}

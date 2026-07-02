import SwiftUI
import Charts

struct MoodHistoryView: View {
    @ObservedObject var viewModel: MoodViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Trend Chart
                VStack(alignment: .leading, spacing: 12) {
                    Text("Your 7-Day Trend")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal)
                    
                    if #available(iOS 16.0, *) {
                        CardView {
                            Chart {
                                // Sub-slice top 7 latest mapping timeline
                                ForEach(viewModel.moodEntries.prefix(7).reversed()) { entry in
                                    LineMark(
                                        x: .value("Date", entry.date, unit: .day),
                                        y: .value("Score", entry.moodScore)
                                    )
                                    .symbol(Circle())
                                    .interpolationMethod(.catmullRom)
                                    .foregroundStyle(Color.attrangiOrange.gradient)
                                    
                                    AreaMark(
                                        x: .value("Date", entry.date, unit: .day),
                                        y: .value("Score", entry.moodScore)
                                    )
                                    .interpolationMethod(.catmullRom)
                                    .foregroundStyle(Color.attrangiOrange.opacity(0.1).gradient)
                                }
                            }
                            .frame(height: 220)
                            .chartYScale(domain: 0...10)
                        }
                        .padding(.horizontal)
                    } else {
                        // iOS 15 Fallback empty state
                        CardView {
                            Text("Charts require iOS 16+")
                                .foregroundColor(.secondary)
                                .frame(height: 220, alignment: .center)
                                .frame(maxWidth: .infinity)
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.top, 10)
                
                // History List
                VStack(alignment: .leading, spacing: 12) {
                    Text("Recent Logs")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal)
                    
                    LazyVStack(spacing: 16) {
                        ForEach(viewModel.moodEntries) { entry in
                            MoodHistoryCard(entry: entry)
                        }
                    }
                    .padding(.horizontal)
                }
                
                Spacer(minLength: 40)
            }
            .padding(.top, 10)
        }
        .background(Color.attrangiBackground)
        .navigationTitle("Mood History")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct MoodHistoryCard: View {
    let entry: MoodEntry
    
    var moodColor: Color {
        switch entry.moodScore {
        case 1...3: return .attrangiRed
        case 4...6: return .attrangiYellow
        case 7...10: return .attrangiOrange
        default: return .gray
        }
    }
    
    var body: some View {
        CardView {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .center, spacing: 10) {
                    Text(entry.displayEmoji)
                        .font(.title2)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(entry.date.formatted(date: .abbreviated, time: .shortened))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        if entry.energyLevel != nil || entry.stressLevel != nil || entry.sleepQuality != nil {
                            Text("Energy \(entry.energyLevel ?? 0)/10 · Stress \(entry.stressLevel ?? 0)/10 · Sleep \(entry.sleepQuality ?? 0)/10")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                    Spacer()
                    HStack(spacing: 6) {
                        Circle()
                            .fill(moodColor)
                            .frame(width: 8, height: 8)
                        Text("\(entry.moodScore)/10")
                            .font(.headline)
                            .fontWeight(.bold)
                    }
                }
                
                if !entry.emotionTags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(entry.emotionTags, id: \.self) { tag in
                                Text(tag)
                                    .font(.caption2)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(Color.attrangiBackground)
                                    .foregroundColor(.white)
                                    .cornerRadius(8)
                            }
                        }
                    }
                }
                
                if !entry.note.isEmpty {
                    Text(entry.note)
                        .font(.subheadline)
                        .foregroundColor(.white)
                }
            }
        }
    }
}

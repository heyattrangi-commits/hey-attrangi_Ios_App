import SwiftUI

struct SessionCard: View {
    let session: Session
    var onJoin: (() -> Void)? = nil
    
    var body: some View {
        CardView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(session.therapistName)
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        Text("\(session.date.formatted(date: .abbreviated, time: .omitted)) • \(session.time)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    if session.status == "completed" {
                        Text("Completed")
                            .font(.caption)
                            .fontWeight(.medium)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.green.opacity(0.1))
                            .foregroundColor(.green)
                            .cornerRadius(8)
                    } else if session.status == "cancelled" {
                        Text("Cancelled")
                            .font(.caption)
                            .fontWeight(.medium)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.red.opacity(0.1))
                            .foregroundColor(.red)
                            .cornerRadius(8)
                    }
                }
                
                if session.status == "upcoming" && onJoin != nil {
                    Button(action: {
                        onJoin?()
                    }) {
                        Text("Join Session")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.blue)
                            .cornerRadius(8)
                    }
                }
            }
        }
    }
}

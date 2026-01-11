import SwiftUI

struct HistoryView: View {
    var body: some View {
        NavigationStack {
            List {
                Text("No history yet")
            }
            .navigationTitle("History")
        }
    }
}

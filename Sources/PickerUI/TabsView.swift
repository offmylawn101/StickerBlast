import SwiftUI

struct TabsView: View {
    @Binding var selectedTab: PickerView.Tab
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(PickerView.Tab.allCases, id: \.self) { tab in
                TabButton(
                    tab: tab,
                    isSelected: selectedTab == tab
                ) {
                    selectedTab = tab
                }
            }
        }
        .background(Color(NSColor.controlColor))
        .cornerRadius(8)
    }
}

struct TabButton: View {
    let tab: PickerView.Tab
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: tab.icon)
                    .font(.system(size: 12))
                
                Text(tab.rawValue)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                isSelected ? Color.accentColor : Color.clear
            )
            .foregroundColor(
                isSelected ? .white : .primary
            )
            .cornerRadius(6)
        }
        .buttonStyle(.plain)
    }
}

#if DEBUG
struct TabsView_Previews: PreviewProvider {
    @State static var selectedTab: PickerView.Tab = .packs
    
    static var previews: some View {
        VStack {
            TabsView(selectedTab: $selectedTab)
            
            Text("Selected: \(selectedTab.rawValue)")
                .padding()
        }
        .padding()
    }
}
#endif
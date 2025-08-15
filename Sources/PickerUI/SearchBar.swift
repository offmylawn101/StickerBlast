import SwiftUI

struct SearchBar: View {
    @Binding var text: String
    var isSearchFieldFocused: FocusState<Bool>.Binding
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("Search stickers...", text: $text)
                .textFieldStyle(.plain)
                .focused(isSearchFieldFocused)
                .onSubmit {
                    // Handle search submission
                }
            
            if !text.isEmpty {
                Button(action: {
                    text = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color(NSColor.textBackgroundColor))
        .cornerRadius(6)
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .stroke(Color.secondary.opacity(0.3), lineWidth: 1)
        )
    }
}

#if DEBUG
struct SearchBar_Previews: PreviewProvider {
    @State static var text = ""
    @FocusState static var isFocused: Bool
    
    static var previews: some View {
        VStack {
            SearchBar(text: $text, isSearchFieldFocused: $isFocused)
            SearchBar(text: .constant("emoji search"), isSearchFieldFocused: $isFocused)
        }
        .padding()
    }
}
#endif
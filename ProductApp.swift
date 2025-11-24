import SwiftUI

@main
struct ProductApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
    }
}

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            ProductListView()
                .tabItem {
                    Label("제품", systemImage: "cube.box.fill")
                }
                .tag(0)
            
            CategoryListView()
                .tabItem {
                    Label("카테고리", systemImage: "folder.fill")
                }
                .tag(1)
        }
        .accentColor(.blue)
    }
}


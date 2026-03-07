import SwiftUI
import SwiftData

struct PropertyDetailView_iOS: View {
    @Bindable var property: Property
    @State private var selectedTab: DetailTab = .overview
    
    var body: some View {
        TabView(selection: $selectedTab) {
            OverviewTabView(property: property)
                .tabItem {
                    Label(DetailTab.overview.rawValue, systemImage: DetailTab.overview.icon)
                }
                .tag(DetailTab.overview)

            FinancesTabView(property: property)
                .tabItem {
                    Label(DetailTab.finances.rawValue, systemImage: DetailTab.finances.icon)
                }
                .tag(DetailTab.finances)

            DocumentsTabView(property: property)
                .tabItem {
                    Label(DetailTab.documents.rawValue, systemImage: DetailTab.documents.icon)
                }
                .tag(DetailTab.documents)

            PhotosTabView(property: property)
                .tabItem {
                    Label(DetailTab.photos.rawValue, systemImage: DetailTab.photos.icon)
                }
                .tag(DetailTab.photos)

            OilLevelTabView(property: property)
                .tabItem {
                    Label(DetailTab.oilLevel.rawValue, systemImage: DetailTab.oilLevel.icon)
                }
                .tag(DetailTab.oilLevel)

            ContactsTabView(property: property)
                .tabItem {
                    Label(DetailTab.contacts.rawValue, systemImage: DetailTab.contacts.icon)
                }
                .tag(DetailTab.contacts)

            RemindersTabView(property: property)
                .tabItem {
                    Label(DetailTab.reminders.rawValue, systemImage: DetailTab.reminders.icon)
                }
                .tag(DetailTab.reminders)
        }
        .navigationTitle(property.name)
        .navigationBarTitleDisplayMode(.large)
    }
}

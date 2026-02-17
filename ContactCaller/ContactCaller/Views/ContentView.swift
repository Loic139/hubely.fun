import SwiftUI

struct ContentView: View {
    @StateObject private var contactsManager = ContactsManager()

    var body: some View {
        NavigationView {
            Group {
                switch contactsManager.authorizationStatus {
                case .authorized:
                    contactListView
                case .denied, .restricted:
                    deniedView
                default:
                    requestAccessView
                }
            }
            .navigationTitle("Contacts")
        }
        .onAppear {
            contactsManager.authorizationStatus = ContactsManager.currentStatus()
            if contactsManager.authorizationStatus == .authorized {
                contactsManager.fetchRandomContacts()
            }
        }
    }

    private var contactListView: some View {
        VStack {
            if contactsManager.contacts.isEmpty {
                VStack(spacing: 12) {
                    ProgressView()
                    Text("Chargement des contacts...")
                        .foregroundColor(.secondary)
                }
                .frame(maxHeight: .infinity)
            } else {
                List(contactsManager.contacts) { contact in
                    ContactRow(contact: contact) {
                        contactsManager.call(contact)
                    }
                }
                .listStyle(.insetGrouped)
            }

            Button(action: {
                contactsManager.fetchRandomContacts()
            }) {
                Label("Mélanger", systemImage: "shuffle")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            .padding()
        }
    }

    private var requestAccessView: some View {
        VStack(spacing: 20) {
            Image(systemName: "person.crop.circle.badge.questionmark")
                .font(.system(size: 64))
                .foregroundColor(.accentColor)

            Text("Accès aux contacts requis")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Cette application a besoin d'accéder à vos contacts pour afficher 5 personnes aléatoires.")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal)

            Button("Autoriser l'accès") {
                contactsManager.requestAccess()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding()
    }

    private var deniedView: some View {
        VStack(spacing: 20) {
            Image(systemName: "person.crop.circle.badge.xmark")
                .font(.system(size: 64))
                .foregroundColor(.red)

            Text("Accès refusé")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Veuillez autoriser l'accès aux contacts dans Réglages > Confidentialité > Contacts.")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal)

            Button("Ouvrir les Réglages") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding()
    }
}

#Preview {
    ContentView()
}

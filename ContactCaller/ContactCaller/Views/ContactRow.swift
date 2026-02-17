import SwiftUI

struct ContactRow: View {
    let contact: SimpleContact
    let onCall: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            avatarView
            contactInfo
            Spacer()
            callButton
        }
        .padding(.vertical, 6)
    }

    private var avatarView: some View {
        Group {
            if let imageData = contact.thumbnailImageData,
               let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else {
                Text(contact.initials)
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.accentColor)
            }
        }
        .frame(width: 48, height: 48)
        .clipShape(Circle())
    }

    private var contactInfo: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(contact.fullName)
                .font(.body)
                .fontWeight(.medium)
            Text(contact.phoneNumber)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }

    private var callButton: some View {
        Button(action: onCall) {
            Image(systemName: "phone.fill")
                .font(.title3)
                .foregroundColor(.white)
                .frame(width: 40, height: 40)
                .background(Color.green)
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
    }
}

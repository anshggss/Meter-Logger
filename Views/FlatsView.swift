import SwiftUI

struct FlatsView: View {
    @EnvironmentObject var appState: AppState
    @State private var flatName = ""
    @State private var isAddingFlat = false

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {

                    // MARK: - Create Flat Card
                    VStack(spacing: 16) {
                        HStack {
                            Image(systemName: "building.2.fill")
                                .font(.title2)
                                .foregroundStyle(.blue)
                            Text("Add a New Flat")
                                .font(.title3.weight(.semibold))
                            Spacer()
                        }

                        HStack(spacing: 12) {
                            HStack {
                                Image(systemName: "pencil.line")
                                    .foregroundStyle(.secondary)
                                TextField("Flat name", text: $flatName)
                                    .textFieldStyle(.plain)
                                    .submitLabel(.done)
                                    .onSubmit(createFlat)
                            }
                            .padding(12)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))

                            Button(action: createFlat) {
                                Image(systemName: "plus")
                                    .font(.body.weight(.semibold))
                                    .foregroundStyle(.white)
                                    .frame(width: 44, height: 44)
                                    .background(
                                        flatName.isEmpty
                                            ? Color.blue.opacity(0.4)
                                            : Color.blue,
                                        in: RoundedRectangle(cornerRadius: 12)
                                    )
                            }
                            .disabled(flatName.isEmpty)
                            .animation(.easeInOut(duration: 0.2), value: flatName.isEmpty)
                        }
                    }
                    .padding(20)
                    .background(.white, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
                    .padding(.horizontal)

                    // MARK: - Flats List
                    if appState.flats.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "house.slash")
                                .font(.system(size: 48))
                                .foregroundStyle(.tertiary)
                            Text("No flats yet")
                                .font(.headline)
                                .foregroundStyle(.secondary)
                            Text("Create your first flat above to get started.")
                                .font(.subheadline)
                                .foregroundStyle(.tertiary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 60)
                    } else {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Your Flats")
                                .font(.headline)
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 4)

                            VStack(spacing: 10) {
                                ForEach(appState.flats) { flat in
                                    NavigationLink {
                                        FlatSetupView(flat: flat)
                                    } label: {
                                        HStack(spacing: 14) {
                                            ZStack {
                                                Circle()
                                                    .fill(Color.blue.opacity(0.12))
                                                    .frame(width: 44, height: 44)
                                                Text(flat.name.prefix(1).uppercased())
                                                    .font(.headline.weight(.bold))
                                                    .foregroundStyle(.blue)
                                            }

                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(flat.name)
                                                    .font(.body.weight(.semibold))
                                                    .foregroundStyle(.primary)
                                                Text("Tap to configure")
                                                    .font(.caption)
                                                    .foregroundStyle(.tertiary)
                                            }

                                            Spacer()

                                            Image(systemName: "chevron.right")
                                                .font(.caption.weight(.semibold))
                                                .foregroundStyle(.tertiary)
                                        }
                                        .padding(14)
                                        .background(.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                        .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 2)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
        }
        .navigationTitle("Flats")
    }

    // MARK: - Actions
    private func createFlat() {
        guard !flatName.isEmpty else { return }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            appState.createFlat(name: flatName)
        }
        flatName = ""
    }
}

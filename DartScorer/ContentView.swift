import SwiftUI

struct ContentView: View {
    @StateObject private var game = X01Game()
    @State private var selectedScore = "S20"
    @State private var showCamera = false

    private let scoreOptions = ["MISS", "S20", "D20", "T20", "S19", "D19", "T19", "BULL", "BULLSEYE"]

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("DART SCORER")
                            .font(.caption.weight(.bold))
                            .tracking(2)
                            .foregroundStyle(.secondary)
                        Text("X01")
                            .font(.largeTitle.bold())
                    }
                    Spacer()
                    Menu {
                        Button("301") { game.newGame(startingScore: 301) }
                        Button("501") { game.newGame(startingScore: 501) }
                        Button("701") { game.newGame(startingScore: 701) }
                    } label: {
                        Label("\(game.startingScore)", systemImage: "target")
                            .font(.headline)
                            .padding(10)
                            .background(.thinMaterial, in: Capsule())
                    }
                }

                HStack(spacing: 10) {
                    ForEach(game.players.indices, id: \.self) { index in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(game.players[index].name)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                            Text("\(game.players[index].remaining)")
                                .font(.system(size: 34, weight: .bold, design: .rounded))
                                .minimumScaleFactor(0.6)
                                .lineLimit(1)
                            if index == game.currentPlayer {
                                Text("THROWING")
                                    .font(.system(size: 9, weight: .heavy))
                                    .tracking(1)
                                    .foregroundStyle(.green)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .background(index == game.currentPlayer ? Color.green.opacity(0.12) : Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
                    }
                }

                VStack(spacing: 8) {
                    Text("THIS VISIT")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)
                    HStack(spacing: 12) {
                        ForEach(0..<3, id: \.self) { index in
                            VStack {
                                Text(index < game.currentTurn.count ? game.currentTurn[index].field : "—")
                                    .font(.title3.bold())
                                Text(index < game.currentTurn.count ? "\(game.currentTurn[index].points)" : " ")
                                    .font(.caption.monospacedDigit())
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    Text(game.statusMessage)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(game.isFinished ? .green : .secondary)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("MANUAL TEST SCORING")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 8) {
                        ForEach(scoreOptions, id: \.self) { field in
                            Button(field) { game.add(field: field) }
                                .buttonStyle(.borderedProminent)
                                .tint(field == "MISS" ? .gray : (field == "BULLSEYE" ? .orange : .blue))
                                .disabled(game.isFinished || game.currentTurn.count >= 3)
                        }
                    }
                }

                HStack {
                    Button {
                        game.undo()
                    } label: {
                        Label("Undo", systemImage: "arrow.uturn.backward")
                    }
                    .buttonStyle(.bordered)
                    .disabled(!game.canUndo)
                    Spacer()
                    Button {
                        game.endTurn()
                    } label: {
                        Label("Next player", systemImage: "arrow.right")
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(game.currentTurn.isEmpty || game.isFinished)
                }

                Button {
                    showCamera = true
                } label: {
                    Label("Open live camera", systemImage: "camera.fill")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
                .buttonStyle(.bordered)
                Spacer(minLength: 0)
            }
            .padding()
            .background(Color(.systemBackground))
            .navigationBarHidden(true)
            .sheet(isPresented: $showCamera) {
                CameraView()
            }
        }
        .preferredColorScheme(.dark)
    }
}

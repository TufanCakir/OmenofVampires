//
//  GameView.swift
//  Omen of Vampires
//
//  Created by Tufan Cakir on 11.12.26.
//

import RealityKit
import SwiftUI

struct GameView: View {
    let level: GameLevel
    let character: VampireCharacter
    let completeLevel: () -> Void
    let nextLevel: (() -> Void)?
    let exit: () -> Void

    @State private var vampire: Entity?
    @State private var vampireAnimator: VampireAnimator?
    @State private var aura: PointLight?
    @State private var relics: [ModelEntity] = []
    @State private var collected: Set<Int> = []
    @State private var sightActive = false
    @State private var movement: AnimationPlaybackController?
    @State private var destinationRelic: Int?
    @State private var guardians: [CryptGuardian] = []
    @State private var caught = false
    @State private var concealed = false
    @State private var frameSubscription: EventSubscription?

    private var won: Bool {
        collected.count == level.relics.count
    }

    var body: some View {
        RealityView { content in
            content.camera = .virtual

            if let asset = level.theme.skyboxAsset,
                let skybox = try? await EnvironmentResource(
                    named: asset,
                    in: .main,
                    skyboxMode: .preserve
                )
            {
                guard !Task.isCancelled else { return }
                content.environment = .skybox(skybox)
            }
            content.add(CryptEnvironment.make(for: level))

            let imported =
                character == .classic
                ? await loadModel(named: level.vampireModelAsset) : nil
            let player =
                imported
                ?? createVampireCharacter(
                    cloakColor: UIColor(
                        gameHex: character == .classic
                            ? level.theme.cloak : character.cloak
                    ),
                    character: character
                )
            player.position = level.entrance.position
            content.add(player)
            vampire = player
            let playerAnimation = VampireAnimator(vampire: player)
            vampireAnimator = playerAnimation

            var patrol: [CryptGuardian] = []
            for entry in level.patrols {
                let model = await loadModel(named: entry.modelAsset)
                patrol.append(
                    CryptGuardian(
                        center: entry.center.position,
                        radius: [entry.radius.x, entry.radius.z],
                        startingAngle: entry.angle,
                        angularSpeed: entry.speed,
                        armorColor: UIColor(gameHex: entry.armor),
                        model: model
                    )
                )
            }
            guard !Task.isCancelled else { return }
            patrol.forEach { content.add($0.entity) }
            let activePatrol = patrol
            guardians = patrol

            let powerLight = PointLight()
            powerLight.light.color = .init(
                red: 1,
                green: 0.12,
                blue: 0.36,
                alpha: 1
            )
            powerLight.light.intensity = 0
            powerLight.light.attenuationRadius = 3
            powerLight.position = [0, 1, 0.6]
            player.addChild(powerLight)
            aura = powerLight

            relics = level.relics.map { point in
                let relic = ModelEntity(
                    mesh: .generateBox(size: 0.25, cornerRadius: 0.035),
                    materials: [
                        UnlitMaterial(
                            color: UIColor(gameHex: level.theme.relic)
                        )
                    ]
                )
                relic.position = point.position + [0, 0.3, 0]
                relic.orientation = simd_quatf(angle: .pi / 4, axis: [0, 0, 1])
                makeInteractive(relic)
                relic.isEnabled = false
                content.add(relic)
                return relic
            }

            let moon = DirectionalLight()
            moon.light.color = UIColor(gameHex: level.theme.moonlight)
            moon.light.intensity = 1050
            moon.shadow = DirectionalLightComponent.Shadow()
            moon.look(at: [0, 0, 0], from: [-3, 5, 4], relativeTo: nil)
            content.add(moon)

            let camera = PerspectiveCamera()
            camera.camera.fieldOfViewInDegrees = 55
            let roomScale = max(level.width / 6, level.depth / 7.6)
            camera.look(
                at: [0, 0.45, 0],
                from: [0, 9.2 * roomScale, 10.1 * roomScale],
                relativeTo: nil
            )
            content.add(camera)

            frameSubscription = content.subscribe(to: SceneEvents.Update.self) {
                event in
                let deltaTime = min(Float(event.deltaTime), 0.05)
                playerAnimation?.update(
                    position: player.position,
                    deltaTime: deltaTime
                )
                guard !won, !caught else { return }
                activePatrol.forEach { $0.update(deltaTime: deltaTime) }
                let inFog = CryptEnvironment.conceals(
                    player.position,
                    in: level
                )
                if concealed != inFog {
                    concealed = inFog
                }
                if !inFog,
                    activePatrol.contains(where: {
                        simd_distance($0.entity.position, player.position)
                            < 0.33
                    })
                {
                    let position = player.position
                    movement?.stop()
                    movement = nil
                    player.position = position
                    destinationRelic = nil
                    sightActive = false
                    caught = true
                    return
                }

                guard let index = destinationRelic else { return }
                let goal = level.relics[index].position
                guard simd_distance(player.position, goal) < 0.04 else {
                    return
                }
                destinationRelic = nil
                collectRelic(index)
            }
        } update: { _ in
            aura?.light.intensity = sightActive && !won && !concealed ? 1800 : 0
            for (index, relic) in relics.enumerated() {
                relic.isEnabled = sightActive && !collected.contains(index)
            }
        }
        .background {
            LinearGradient(
                colors: [
                    Color(uiColor: UIColor(gameHex: level.theme.skyTop)),
                    Color(
                        uiColor: UIColor(
                            gameHex: sightActive
                                ? level.theme.cloak : level.theme.skyHorizon
                        )
                    ),
                    Color(uiColor: UIColor(gameHex: level.theme.skyBottom)),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .ignoresSafeArea()
        .gesture(
            SpatialTapGesture()
                .targetedToAnyEntity()
                .onEnded { value in
                    guard !won, !caught else { return }
                    if value.entity.name == "CryptFloor" {
                        guard
                            let point = value.unproject(\.location, to: .scene)
                        else { return }
                        move(to: [point.x, 0, point.z])
                    } else if sightActive,
                        let index = relics.firstIndex(where: {
                            $0 === value.entity
                        }),
                        !collected.contains(index)
                    {
                        move(
                            to: level.relics[index].position,
                            collecting: index
                        )
                    }
                }
        )
        .overlay(alignment: .top) {
            VStack(spacing: 4) {
                Text(level.title)
                    .font(.system(.title2, design: .serif, weight: .bold))
                Text("Relikte: \(collected.count) von \(level.relics.count)")
                    .font(.subheadline.monospacedDigit())
                if concealed && !won {
                    Label("Im Nebel verborgen", systemImage: "eye.slash.fill")
                        .font(.caption.bold())
                        .foregroundStyle(.cyan)
                }
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 22)
            .padding(.vertical, 12)
            .background(.black.opacity(0.82), in: Capsule())
            .padding(.top, 12)
            .allowsHitTesting(false)
        }
        .overlay(alignment: .topLeading) {
            Button(action: exit) {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .frame(width: 44, height: 44)
                    .background(.black.opacity(0.82), in: Circle())
            }
            .foregroundStyle(.white)
            .accessibilityLabel("Levelauswahl")
            .padding(.leading, 14)
            .padding(.top, 12)
        }
        .overlay(alignment: .bottom) {
            VStack(spacing: 12) {
                if won || caught {
                    Group {
                        if won {
                            Text("Alle Relikte geborgen")
                        } else {
                            Text("Ein Wächter hat dich erwischt")
                        }
                    }
                    .font(.title3.bold())
                    if won, let nextLevel {
                        Button(
                            "Nächstes Level",
                            systemImage: "arrow.right",
                            action: nextLevel
                        )
                        .buttonStyle(.borderedProminent)
                    } else {
                        Button(
                            "Neue Runde",
                            systemImage: "arrow.counterclockwise",
                            action: restart
                        )
                        .buttonStyle(.borderedProminent)
                    }
                } else {
                    if sightActive {
                        Text(
                            "Tippe auf die Relikte. Im blauen Nebel bist du vor Wächtern sicher."
                        )
                    } else {
                        Text(
                            "Tippe auf den Boden zum Laufen. Nebel bietet Deckung."
                        )
                    }
                    Button(
                        sightActive
                            ? "Vampirsicht beenden" : "Vampirsicht aktivieren",
                        systemImage: sightActive ? "eye.fill" : "eye"
                    ) {
                        if sightActive {
                            destinationRelic = nil
                        }
                        sightActive.toggle()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .font(.subheadline)
            .multilineTextAlignment(.center)
            .foregroundStyle(.white)
            .tint(Color(red: 0.63, green: 0.12, blue: 0.3))
            .padding(16)
            .frame(maxWidth: 380)
            .background(
                .black.opacity(0.85),
                in: RoundedRectangle(cornerRadius: 18)
            )
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
        }
    }

    private func loadModel(named name: String?) async -> Entity? {
        guard let name else { return nil }
        return try? await Entity(named: name, in: .main)
    }

    private func makeInteractive(_ entity: ModelEntity) {
        entity.generateCollisionShapes(recursive: false)
        entity.components.set(InputTargetComponent())
    }

    private func move(to point: SIMD3<Float>, collecting index: Int? = nil) {
        guard let vampire else { return }
        let start = vampire.position
        movement?.stop()
        movement = nil
        destinationRelic = nil
        vampire.position = start

        let xLimit = level.width / 2 - 0.35
        let zLimit = level.depth / 2 - 0.35
        let destination = SIMD3<Float>(
            min(max(point.x, -xLimit), xLimit),
            0,
            min(max(point.z, -zLimit), zLimit)
        )
        let distance = simd_distance(start, destination)
        guard distance > 0.04 else {
            if let index {
                collectRelic(index)
            }
            return
        }

        vampire.look(at: destination, from: start, relativeTo: nil)
        vampire.orientation *= simd_quatf(angle: .pi, axis: [0, 1, 0])
        var target = vampire.transform
        target.translation = destination
        destinationRelic = index
        movement = vampire.move(
            to: target,
            relativeTo: nil,
            duration: Double(distance / 2.5),
            timingFunction: .linear
        )
    }

    private func collectRelic(_ index: Int) {
        if collected.insert(index).inserted && won {
            completeLevel()
        }
    }

    private func restart() {
        movement?.stop()
        movement = nil
        destinationRelic = nil
        sightActive = false
        collected.removeAll()
        guardians.forEach { $0.reset() }
        caught = false
        concealed = false
        vampire?.transform = Transform(translation: level.entrance.position)
        vampireAnimator?.reset(at: level.entrance.position)
    }
}

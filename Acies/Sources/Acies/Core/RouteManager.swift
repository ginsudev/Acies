//
//  RouteManager.swift
//  Acies
//

import AciesC
import Combine

/// Follows where the audio is playing.
final class RouteManager: NSObject {
    @Published private(set) var route: MPAVRoute?

    private let controller = MPAVRoutingController(name: "Acies")

    override init() {
        super.init()
        controller.delegate = self
        refresh()
    }

    func refresh() {
        route = controller.pickedRoute
    }
}

// MARK: - MPAVRoutingControllerDelegate

extension RouteManager: MPAVRoutingControllerDelegate {
    func routingControllerAvailableRoutesDidChange(_ controller: MPAVRoutingController) {
        DispatchQueue.main.async { [weak self] in self?.refresh() }
    }

    func routingController(_ controller: MPAVRoutingController, pickedRoutesDidChange routes: [MPAVRoute]) {
        DispatchQueue.main.async { [weak self] in self?.refresh() }
    }
}

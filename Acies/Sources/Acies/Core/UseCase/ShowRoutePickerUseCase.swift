//
//  ShowRoutePickerUseCase.swift
//  Acies
//

import AciesC
import AVKit

/// Shows iOS's list of speakers and headphones.
struct ShowRoutePickerUseCase {
    func callAsFunction() {
        AVRoutePickerView()._routePickerButtonTapped(nil)
    }
}

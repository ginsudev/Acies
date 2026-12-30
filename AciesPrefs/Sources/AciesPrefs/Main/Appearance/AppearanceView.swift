//
//  AppearanceView.swift
//  AciesPrefs
//

import Comet
import GSCore
import SwiftUI

struct AppearanceView: View {
    @EnvironmentObject var preferenceStorage: PreferenceStorage

    var body: some View {
        Form {
            Section(footer: Text(Copy.backgroundFooter)) {
                Toggle(isOn: $preferenceStorage.showsBackground) {
                    SubtitleText(title: Copy.background, subtitle: Copy.backgroundDesc)
                }
            }
            Section {
                Toggle(isOn: $preferenceStorage.showsTopBar) {
                    SubtitleText(title: Copy.topBar, subtitle: Copy.topBarDesc)
                }
            }
        }
        .navigationTitle(Copy.appearance)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                AlertRespringButton()
            }
        }
    }
}

struct AppearanceView_Previews: PreviewProvider {
    static var previews: some View {
        AppearanceView()
            .environmentObject(PreferenceStorage())
    }
}

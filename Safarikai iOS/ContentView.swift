//
//  ContentView.swift
//  Safarikai iOS
//
//  Created by Tam Do on 8/27/25.
//  Copyright © 2025 ashchan.com. All rights reserved.
//

import SwiftUI
import SafariServices

struct ContentView: View {
    @StateObject private var settings = SafarikaiSettings()
    
    var body: some View {
        NavigationView {
            Form {
                Section("Extension Settings") {
                    Toggle("Highlight Text", isOn: $settings.isHighlightEnabled)
                    Toggle("Show Romaji", isOn: $settings.isShowRomaji)
                    Toggle("Show Translation", isOn: $settings.isShowTranslation)
                    Toggle("Lookup Only on Alt Key", isOn: $settings.shouldLookupOnlyOnHotkey)
                    Toggle("Lookup Image Alt Text", isOn: $settings.shouldLookupImgAlt)
                    
                    Picker("Results Limit", selection: $settings.resultsLimit) {
                        ForEach(3...8, id: \.self) { number in
                            Text("\(number)").tag(number)
                        }
                    }
                }
                
                Section("Safari Extension") {
                    Button("Open Safari Extension Settings") {
                        openSafariExtensionSettings()
                    }
                    .foregroundColor(.blue)
                }
                
                Section("About") {
                    HStack {
                        Image(systemName: "book.japanese")
                            .foregroundColor(.blue)
                        VStack(alignment: .leading) {
                            Text("Safarikai")
                                .font(.headline)
                            Text("Japanese Dictionary Extension")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Safarikai")
        }
    }
    
    private func openSafariExtensionSettings() {
        if let url = URL(string: "App-prefs:SAFARI&path=WEB_EXTENSIONS") {
            UIApplication.shared.open(url)
        }
    }
}

class SafarikaiSettings: ObservableObject {
    private let userDefaults = UserDefaults(suiteName: "9A3W22M8YB.group.com.ashchan.Safarikai") ?? UserDefaults.standard
    
    @Published var isHighlightEnabled: Bool {
        didSet {
            userDefaults.set(isHighlightEnabled, forKey: "highlightEnabled")
        }
    }
    
    @Published var isShowRomaji: Bool {
        didSet {
            userDefaults.set(isShowRomaji, forKey: "romajiShow")
        }
    }
    
    @Published var isShowTranslation: Bool {
        didSet {
            userDefaults.set(isShowTranslation, forKey: "translationShow")
        }
    }
    
    @Published var shouldLookupOnlyOnHotkey: Bool {
        didSet {
            userDefaults.set(shouldLookupOnlyOnHotkey, forKey: "lookupOnlyOnHotkey")
        }
    }
    
    @Published var shouldLookupImgAlt: Bool {
        didSet {
            userDefaults.set(shouldLookupImgAlt, forKey: "lookupImgAlt")
        }
    }
    
    @Published var resultsLimit: Int {
        didSet {
            userDefaults.set(resultsLimit, forKey: "resultsLimit")
        }
    }
    
    init() {
        self.isHighlightEnabled = userDefaults.object(forKey: "highlightEnabled") as? Bool ?? true
        self.isShowRomaji = userDefaults.object(forKey: "romajiShow") as? Bool ?? true
        self.isShowTranslation = userDefaults.object(forKey: "translationShow") as? Bool ?? true
        self.shouldLookupOnlyOnHotkey = userDefaults.bool(forKey: "lookupOnlyOnHotkey")
        self.shouldLookupImgAlt = userDefaults.object(forKey: "lookupImgAlt") as? Bool ?? true
        self.resultsLimit = max(3, userDefaults.integer(forKey: "resultsLimit"))
        
        // Set default value if not set
        if userDefaults.object(forKey: "resultsLimit") == nil {
            self.resultsLimit = 7
        }
    }
}

#Preview {
    ContentView()
}

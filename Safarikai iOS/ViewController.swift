//
//  ViewController.swift
//  Safarikai iOS
//
//  Created by Tam Do on 8/29/25.
//  Copyright © 2025 ashchan.com. All rights reserved.
//

import UIKit
import SafariServices

class ViewController: UIViewController {
    
    @IBOutlet weak var highlightSwitch: UISwitch!
    @IBOutlet weak var romajiSwitch: UISwitch!
    @IBOutlet weak var translationSwitch: UISwitch!
    @IBOutlet weak var lookupOnlyOnHotkeySwitch: UISwitch!
    @IBOutlet weak var lookupImgAltSwitch: UISwitch!
    @IBOutlet weak var resultLimitSegmentedControl: UISegmentedControl!
    
    private let sharedDefaults = UserDefaults(suiteName: "9A3W22M8YB.group.com.ashchan.Safarikai") ?? UserDefaults.standard
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.title = "Safarikai Settings"
        
        // Load current settings
        loadSettings()
    }
    
    private func loadSettings() {
        highlightSwitch?.isOn = sharedDefaults.object(forKey: "highlightEnabled") as? Bool ?? true
        romajiSwitch?.isOn = sharedDefaults.object(forKey: "romajiShow") as? Bool ?? true
        translationSwitch?.isOn = sharedDefaults.object(forKey: "translationShow") as? Bool ?? true
        lookupOnlyOnHotkeySwitch?.isOn = sharedDefaults.bool(forKey: "lookupOnlyOnHotkey")
        lookupImgAltSwitch?.isOn = sharedDefaults.object(forKey: "lookupImgAlt") as? Bool ?? true
        
        let resultsLimit = max(3, sharedDefaults.integer(forKey: "resultsLimit") > 0 ? sharedDefaults.integer(forKey: "resultsLimit") : 7)
        resultLimitSegmentedControl?.selectedSegmentIndex = resultsLimit - 3 // 3-8 maps to 0-5
    }
    
    // MARK: - IBActions
    
    @IBAction func highlightSwitchChanged(_ sender: UISwitch) {
        sharedDefaults.set(sender.isOn, forKey: "highlightEnabled")
    }
    
    @IBAction func romajiSwitchChanged(_ sender: UISwitch) {
        sharedDefaults.set(sender.isOn, forKey: "romajiShow")
    }
    
    @IBAction func translationSwitchChanged(_ sender: UISwitch) {
        sharedDefaults.set(sender.isOn, forKey: "translationShow")
    }
    
    @IBAction func lookupOnlyOnHotkeySwitchChanged(_ sender: UISwitch) {
        sharedDefaults.set(sender.isOn, forKey: "lookupOnlyOnHotkey")
    }
    
    @IBAction func lookupImgAltSwitchChanged(_ sender: UISwitch) {
        sharedDefaults.set(sender.isOn, forKey: "lookupImgAlt")
    }
    
    @IBAction func resultLimitChanged(_ sender: UISegmentedControl) {
        let resultsLimit = sender.selectedSegmentIndex + 3 // 0-5 maps to 3-8
        sharedDefaults.set(resultsLimit, forKey: "resultsLimit")
    }
    
    @IBAction func openSafariExtensionSettings(_ sender: Any) {
        if let url = URL(string: "App-prefs:SAFARI&path=WEB_EXTENSIONS") {
            UIApplication.shared.open(url)
        }
    }
}

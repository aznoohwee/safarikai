//
//  SafariWebExtensionHandler.swift
//  Safarikai iOS Extension
//
//  Created by Tam Do on 9/1/25.
//  Copyright © 2025 ashchan.com. All rights reserved.
//

import SafariServices
import SafarikaiEngine
import os.log

class SafariWebExtensionHandler: NSObject, NSExtensionRequestHandling {
    private enum IncomingMessage: String {
        case queryStatus
        case lookupWord
    }

    private enum OutgoingMessage: String {
        case status
        case showResult
    }

    func beginRequest(with context: NSExtensionContext) {
        let request = context.inputItems.first as? NSExtensionItem

        let profile: UUID?
        if #available(iOS 17.0, macOS 14.0, *) {
            profile = request?.userInfo?[SFExtensionProfileKey] as? UUID
        } else {
            profile = request?.userInfo?["profile"] as? UUID
        }

        let message: Any?
        if #available(iOS 15.0, macOS 11.0, *) {
            message = request?.userInfo?[SFExtensionMessageKey]
        } else {
            message = request?.userInfo?["message"]
        }

        os_log(.default, "Received message from browser.runtime.sendNativeMessage: %@ (profile: %@)", String(describing: message), profile?.uuidString ?? "none")

        // Load dictionary if not already loaded
        Dict.shared.load()

        // Handle Safarikai messages
        if let messageDict = message as? [String: Any],
           let messageName = messageDict["name"] as? String {
            handleSafarikaiMessage(messageName: messageName, userInfo: messageDict, context: context)
        } else {
            // Default echo response for other messages
            let response = NSExtensionItem()
            if #available(iOS 15.0, macOS 11.0, *) {
                response.userInfo = [ SFExtensionMessageKey: [ "echo": message ] ]
            } else {
                response.userInfo = [ "message": [ "echo": message ] ]
            }
            context.completeRequest(returningItems: [ response ], completionHandler: nil)
        }
    }

    private func handleSafarikaiMessage(messageName: String, userInfo: [String: Any], context: NSExtensionContext) {
        // Use shared settings from iOS app
        let sharedDefaults = UserDefaults(suiteName: "9A3W22M8YB.group.com.ashchan.Safarikai") ?? UserDefaults.standard
        let isLookupEnabled = sharedDefaults.object(forKey: "lookupEnabled") as? Bool ?? true
        let isHighlightEnabled = sharedDefaults.object(forKey: "highlightEnabled") as? Bool ?? true
        let isShowRomaji = sharedDefaults.object(forKey: "romajiShow") as? Bool ?? true
        let isShowTranslation = sharedDefaults.object(forKey: "translationShow") as? Bool ?? true
        let shouldLookupOnlyOnHotkey = sharedDefaults.bool(forKey: "lookupOnlyOnHotkey")
        let shouldLookupImgAlt = sharedDefaults.object(forKey: "lookupImgAlt") as? Bool ?? true
        let resultsLimit = max(3, sharedDefaults.integer(forKey: "resultsLimit") > 0 ? sharedDefaults.integer(forKey: "resultsLimit") : 7)
        
        if !isLookupEnabled {
            sendResponse([:], context: context)
            return
        }

        let statusInfo: [String: Any] = [
            "enabled": isLookupEnabled,
            "highlightText": isHighlightEnabled,
            "showRomaji": isShowRomaji,
            "showTranslation": isShowTranslation,
            "lookupOnlyOnHotkey": shouldLookupOnlyOnHotkey,
            "lookupImgAlt": shouldLookupImgAlt
        ]

        if messageName == IncomingMessage.lookupWord.rawValue {
            let word = userInfo["word"] as? String ?? ""
            let url = userInfo["url"] as? String ?? ""
            let (results, match) = Dict.shared.search(word, limit: resultsLimit)
            
            let responseData: [String: Any] = [
                "name": OutgoingMessage.showResult.rawValue,
                "word": match ?? "",
                "url": url,
                "result": results.map { $0.toJSON() },
                "status": statusInfo
            ]
            sendResponse(responseData, context: context)
        } else if messageName == IncomingMessage.queryStatus.rawValue {
            let responseData: [String: Any] = [
                "name": OutgoingMessage.status.rawValue,
                "status": statusInfo
            ]
            sendResponse(responseData, context: context)
        } else {
            sendResponse([:], context: context)
        }
    }

    private func sendResponse(_ data: [String: Any], context: NSExtensionContext) {
        let response = NSExtensionItem()
        if #available(iOS 15.0, macOS 11.0, *) {
            response.userInfo = [ SFExtensionMessageKey: data ]
        } else {
            response.userInfo = [ "message": data ]
        }
        context.completeRequest(returningItems: [ response ], completionHandler: nil)
    }
}

browser.runtime.onMessage.addListener((request, sender, sendResponse) => {
    console.log("Received request: ", request);

    browser.runtime.sendNativeMessage("application.id", request).then((response) => {
        console.log("Received response: ", response);
        
        // Forward the response back to the content script
        if (response && response.name) {
            browser.tabs.sendMessage(sender.tab.id, response);
        }
        
        sendResponse(response);
    }).catch((error) => {
        console.error("Native messaging error:", error);
        sendResponse({ error: error.message });
    });

    return true;
});

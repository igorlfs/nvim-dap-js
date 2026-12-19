local M = {}

---@class dapjs.CustomBreakpoint
---@field id string
---@field title string
---@field enabled boolean

---@class dapjs.CustomBreakpointGroup
---@field name string
---@field enabled boolean
---@field breakpoints dapjs.CustomBreakpoint[]

---@type dapjs.CustomBreakpointGroup[]
M.catalog = {
    {
        name = "Ad Auction Worklet",
        enabled = false,
        breakpoints = {
            {
                id = "instrumentation:beforeBidderWorkletBiddingStart",
                title = "Bidder Bidding Phase Start",
                enabled = false,
            },
            {
                id = "instrumentation:beforeBidderWorkletReportingStart",
                title = "Bidder Reporting Phase Start",
                enabled = false,
            },
            {
                id = "instrumentation:beforeSellerWorkletScoringStart",
                title = "Seller Scoring Phase Start",
                enabled = false,
            },
            {
                id = "instrumentation:beforeSellerWorkletReportingStart",
                title = "Seller Reporting Phase Start",
                enabled = false,
            },
        },
    },
    {
        name = "Animation",
        enabled = false,
        breakpoints = {
            {
                id = "instrumentation:requestAnimationFrame",
                title = "Request Animation Frame",
                enabled = false,
            },
            {
                id = "instrumentation:cancelAnimationFrame",
                title = "Cancel Animation Frame",
                enabled = false,
            },
            {
                id = "instrumentation:requestAnimationFrame.callback",
                title = "Animation Frame Fired",
                enabled = false,
            },
        },
    },
    {
        name = "Canvas",
        enabled = false,
        breakpoints = {
            { id = "instrumentation:canvasContextCreated", title = "Create canvas context", enabled = false },
            { id = "instrumentation:webglErrorFired", title = "WebGL Error Fired", enabled = false },
            { id = "instrumentation:webglWarningFired", title = "WebGL Warning Fired", enabled = false },
        },
    },
    {
        name = "Clipboard",
        enabled = false,
        breakpoints = {
            { id = "listener:copy", title = "copy", enabled = false },
            { id = "listener:cut", title = "cut", enabled = false },
            { id = "listener:paste", title = "paste", enabled = false },
            { id = "listener:beforecopy", title = "beforecopy", enabled = false },
            { id = "listener:beforecut", title = "beforecut", enabled = false },
            { id = "listener:beforepaste", title = "beforepaste", enabled = false },
        },
    },
    {
        name = "Picture-in-Picture",
        enabled = false,
        breakpoints = {
            { id = "listener:resize", title = "resize", enabled = false },
            { id = "listener:enterpictureinpicture", title = "enterpictureinpicture", enabled = false },
            { id = "listener:leavepictureinpicture", title = "leavepictureinpicture", enabled = false },
            { id = "listener:enter", title = "enter", enabled = false },
        },
    },
    {
        name = "Control",
        enabled = false,
        breakpoints = {
            { id = "listener:scroll", title = "scroll", enabled = false },
            { id = "listener:scrollend", title = "scrollend", enabled = false },
            { id = "listener:zoom", title = "zoom", enabled = false },
            { id = "listener:focus", title = "focus", enabled = false },
            { id = "listener:blur", title = "blur", enabled = false },
            { id = "listener:select", title = "select", enabled = false },
            { id = "listener:change", title = "change", enabled = false },
            { id = "listener:submit", title = "submit", enabled = false },
            { id = "listener:reset", title = "reset", enabled = false },
        },
    },
    {
        name = "Device",
        enabled = false,
        breakpoints = {
            { id = "listener:deviceorientation", title = "deviceorientation", enabled = false },
            { id = "listener:devicemotion", title = "devicemotion", enabled = false },
        },
    },
    {
        name = "DOM Mutation",
        enabled = false,
        breakpoints = {
            { id = "listener:DOMActivate", title = "DOMActivate", enabled = false },
            { id = "listener:DOMFocusIn", title = "DOMFocusIn", enabled = false },
            { id = "listener:DOMFocusOut", title = "DOMFocusOut", enabled = false },
            { id = "listener:DOMAttrModified", title = "DOMAttrModified", enabled = false },
            { id = "listener:DOMCharacterDataModified", title = "DOMCharacterDataModified", enabled = false },
            { id = "listener:DOMNodeInserted", title = "DOMNodeInserted", enabled = false },
            {
                id = "listener:DOMNodeInsertedIntoDocument",
                title = "DOMNodeInsertedIntoDocument",
                enabled = false,
            },
            { id = "listener:DOMNodeRemoved", title = "DOMNodeRemoved", enabled = false },
            {
                id = "listener:DOMNodeRemovedFromDocument",
                title = "DOMNodeRemovedFromDocument",
                enabled = false,
            },
            { id = "listener:DOMSubtreeModified", title = "DOMSubtreeModified", enabled = false },
            { id = "listener:DOMContentLoaded", title = "DOMContentLoaded", enabled = false },
        },
    },
    {
        name = "Drag / Drop",
        enabled = false,
        breakpoints = {
            { id = "listener:drag", title = "drag", enabled = false },
            { id = "listener:dragstart", title = "dragstart", enabled = false },
            { id = "listener:dragend", title = "dragend", enabled = false },
            { id = "listener:dragenter", title = "dragenter", enabled = false },
            { id = "listener:dragover", title = "dragover", enabled = false },
            { id = "listener:dragleave", title = "dragleave", enabled = false },
            { id = "listener:drop", title = "drop", enabled = false },
        },
    },
    {
        name = "Geolocation",
        enabled = false,
        breakpoints = {
            {
                id = "instrumentation:Geolocation.getCurrentPosition",
                title = "getCurrentPosition",
                enabled = false,
            },
            { id = "instrumentation:Geolocation.watchPosition", title = "watchPosition", enabled = false },
        },
    },
    {
        name = "Keyboard",
        enabled = false,
        breakpoints = {
            { id = "listener:keydown", title = "keydown", enabled = false },
            { id = "listener:keyup", title = "keyup", enabled = false },
            { id = "listener:keypress", title = "keypress", enabled = false },
            { id = "listener:input", title = "input", enabled = false },
        },
    },
    {
        name = "XHR",
        enabled = false,
        breakpoints = {
            { id = "listener:load", title = "load", enabled = false },
            { id = "listener:abort", title = "abort", enabled = false },
            { id = "listener:error", title = "error", enabled = false },
            { id = "listener:loadstart", title = "loadstart", enabled = false },
            { id = "listener:progress", title = "progress", enabled = false },
            { id = "listener:readystatechange", title = "readystatechange", enabled = false },
            { id = "listener:loadend", title = "loadend", enabled = false },
            { id = "listener:timeout", title = "timeout", enabled = false },
        },
    },
    {
        name = "Load",
        enabled = false,
        breakpoints = {
            { id = "listener:beforeunload", title = "beforeunload", enabled = false },
            { id = "listener:unload", title = "unload", enabled = false },
            { id = "listener:hashchange", title = "hashchange", enabled = false },
            { id = "listener:popstate", title = "popstate", enabled = false },
            { id = "listener:navigate", title = "navigate", enabled = false },
            { id = "listener:navigatesuccess", title = "navigatesuccess", enabled = false },
            { id = "listener:navigateerror", title = "navigateerror", enabled = false },
            { id = "listener:currentchange", title = "currentchange", enabled = false },
            { id = "listener:nagivateto", title = "nagivateto", enabled = false },
            { id = "listener:navigatefrom", title = "navigatefrom", enabled = false },
            { id = "listener:finish", title = "finish", enabled = false },
            { id = "listener:dispose", title = "dispose", enabled = false },
        },
    },
    {
        name = "Media",
        enabled = false,
        breakpoints = {
            { id = "listener:play", title = "play", enabled = false },
            { id = "listener:pause", title = "pause", enabled = false },
            { id = "listener:playing", title = "playing", enabled = false },
            { id = "listener:canplay", title = "canplay", enabled = false },
            { id = "listener:canplaythrough", title = "canplaythrough", enabled = false },
            { id = "listener:seeking", title = "seeking", enabled = false },
            { id = "listener:seeked", title = "seeked", enabled = false },
            { id = "listener:timeupdate", title = "timeupdate", enabled = false },
            { id = "listener:ended", title = "ended", enabled = false },
            { id = "listener:ratechange", title = "ratechange", enabled = false },
            { id = "listener:durationchange", title = "durationchange", enabled = false },
            { id = "listener:volumechange", title = "volumechange", enabled = false },
            { id = "listener:suspend", title = "suspend", enabled = false },
            { id = "listener:emptied", title = "emptied", enabled = false },
            { id = "listener:stalled", title = "stalled", enabled = false },
            { id = "listener:loadedmetadata", title = "loadedmetadata", enabled = false },
            { id = "listener:loadeddata", title = "loadeddata", enabled = false },
            { id = "listener:waiting", title = "waiting", enabled = false },
        },
    },
    {
        name = "Mouse",
        enabled = false,
        breakpoints = {
            { id = "listener:auxclick", title = "auxclick", enabled = false },
            { id = "listener:click", title = "click", enabled = false },
            { id = "listener:dblclick", title = "dblclick", enabled = false },
            { id = "listener:mousedown", title = "mousedown", enabled = false },
            { id = "listener:mouseup", title = "mouseup", enabled = false },
            { id = "listener:mouseover", title = "mouseover", enabled = false },
            { id = "listener:mousemove", title = "mousemove", enabled = false },
            { id = "listener:mouseout", title = "mouseout", enabled = false },
            { id = "listener:mouseenter", title = "mouseenter", enabled = false },
            { id = "listener:mouseleave", title = "mouseleave", enabled = false },
            { id = "listener:mousewheel", title = "mousewheel", enabled = false },
            { id = "listener:wheel", title = "wheel", enabled = false },
            { id = "listener:contextmenu", title = "contextmenu", enabled = false },
        },
    },
    {
        name = "Notification",
        enabled = false,
        breakpoints = {
            {
                id = "instrumentation:Notification.requestPermission",
                title = "requestPermission",
                enabled = false,
            },
        },
    },
    {
        name = "Parse",
        enabled = false,
        breakpoints = {
            { id = "instrumentation:Element.setInnerHTML", title = "Set innerHTML", enabled = false },
            { id = "instrumentation:Document.write", title = "document.write", enabled = false },
        },
    },
    {
        name = "Pointer",
        enabled = false,
        breakpoints = {
            { id = "listener:pointerover", title = "pointerover", enabled = false },
            { id = "listener:pointerout", title = "pointerout", enabled = false },
            { id = "listener:pointerenter", title = "pointerenter", enabled = false },
            { id = "listener:pointerleave", title = "pointerleave", enabled = false },
            { id = "listener:pointerdown", title = "pointerdown", enabled = false },
            { id = "listener:pointerup", title = "pointerup", enabled = false },
            { id = "listener:pointermove", title = "pointermove", enabled = false },
            { id = "listener:pointercancel", title = "pointercancel", enabled = false },
            { id = "listener:gotpointercapture", title = "gotpointercapture", enabled = false },
            { id = "listener:lostpointercapture", title = "lostpointercapture", enabled = false },
            { id = "listener:pointerrawupdate", title = "pointerrawupdate", enabled = false },
        },
    },
    {
        name = "Script",
        enabled = false,
        breakpoints = {
            {
                id = "instrumentation:scriptFirstStatement",
                title = "Script First Statement",
                enabled = false,
            },
            {
                id = "instrumentation:scriptBlockedByCSP",
                title = "Script Blocked by Content Security Policy",
                enabled = false,
            },
        },
    },
    {
        name = "Timer",
        enabled = false,
        breakpoints = {
            { id = "instrumentation:setTimeout", title = "setTimeout", enabled = false },
            { id = "instrumentation:clearTimeout", title = "clearTimeout", enabled = false },
            { id = "instrumentation:setInterval", title = "setInterval", enabled = false },
            { id = "instrumentation:clearInterval", title = "clearInterval", enabled = false },
            { id = "instrumentation:setTimeout.callback", title = "setTimeout fired", enabled = false },
            { id = "instrumentation:setInterval.callback", title = "setInterval fired", enabled = false },
        },
    },
    {
        name = "Touch",
        enabled = false,
        breakpoints = {
            { id = "listener:touchstart", title = "touchstart", enabled = false },
            { id = "listener:touchmove", title = "touchmove", enabled = false },
            { id = "listener:touchend", title = "touchend", enabled = false },
            { id = "listener:touchcancel", title = "touchcancel", enabled = false },
        },
    },
    {
        name = "WebAudio",
        enabled = false,
        breakpoints = {
            { id = "instrumentation:audioContextCreated", title = "Create AudioContext", enabled = false },
            { id = "instrumentation:audioContextClosed", title = "Close AudioContext", enabled = false },
            { id = "instrumentation:audioContextResumed", title = "Resume AudioContext", enabled = false },
            { id = "instrumentation:audioContextSuspended", title = "Suspend AudioContext", enabled = false },
        },
    },
    {
        name = "Window",
        enabled = false,
        breakpoints = {
            { id = "instrumentation:DOMWindow.close", title = "window.close", enabled = false },
        },
    },
    {
        name = "Worker",
        enabled = false,
        breakpoints = {
            { id = "listener:message", title = "message", enabled = false },
            { id = "listener:messageerror", title = "messageerror", enabled = false },
        },
    },
}

return M

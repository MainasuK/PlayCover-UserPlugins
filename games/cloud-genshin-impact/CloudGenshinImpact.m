// SPDX-License-Identifier: AGPL-3.0-only
// Copyright (c) 2026 MainasuK

#import <Foundation/Foundation.h>
#import <dispatch/dispatch.h>
#import <objc/runtime.h>

static void keepContentBelowTitlebar(void) {
    // AppKit is accessed through Objective-C because this is a Catalyst dylib.
    id application = [NSClassFromString(@"NSApplication") valueForKey:@"sharedApplication"];
    for (id window in [application valueForKey:@"windows"]) {
        NSUInteger mask = [[window valueForKey:@"styleMask"] unsignedIntegerValue];
        // NSWindowStyleMaskFullSizeContentView extends UIKit underneath the titlebar.
        const NSUInteger fullSizeContentView = 1UL << 15;
        if ((mask & fullSizeContentView) != 0) {
            [window setValue:@(mask & ~fullSizeContentView) forKey:@"styleMask"];
        }
    }
}

// Catalyst mouse events can deliver an unmatched touch-up. Use the SDK's
// existing mismatch handling instead of its strict touch-sequence assertions.
static void (*originalSendTouchEvents)(id, SEL, id, NSInteger, BOOL);

static void sendCompatibleTouchEvents(id view, SEL selector, id touches,
                                     NSInteger type, __unused BOOL allowMismatch) {
    if ([touches count] == 0) {
        return;
    }
    originalSendTouchEvents(view, selector, touches, type, YES);
}

static void installTouchCompatibility(void) {
    Class viewClass = NSClassFromString(@"TouchableVideoView");
    SEL selector = NSSelectorFromString(@"sendTouchEvents:withType:allowMismatch:");
    Method method = class_getInstanceMethod(viewClass, selector);
    if (method == NULL) {
        NSLog(@"[CloudGenshinImpact] Touch compatibility method unavailable");
        return;
    }
    originalSendTouchEvents = (void (*)(id, SEL, id, NSInteger, BOOL))method_getImplementation(method);
    class_replaceMethod(viewClass, selector, (IMP)sendCompatibleTouchEvents,
                        method_getTypeEncoding(method));
}

static BOOL cloudGameIsIOSAppOnMac(__unused id self, __unused SEL selector) {
    return NO;
}

__attribute__((constructor)) static void initializeCloudGenshinImpactPlugin(void) {
    @autoreleasepool {
        if (![NSBundle.mainBundle.bundleIdentifier isEqualToString:@"com.hoyoverse.cloudgames.GenshinImpact"]) {
            return;
        }

        NSProcessInfo *info = NSProcessInfo.processInfo;
        if (!info.isMacCatalystApp) {
            return;
        }

        // NSProcessInfo has a concrete runtime subclass. Replace its getter so
        // CloudGame retains its Catalyst identity rather than selecting iOS-on-Mac.
        Class concreteClass = object_getClass(info);
        SEL selector = @selector(isiOSAppOnMac);
        Method method = class_getInstanceMethod(concreteClass, selector);
        if (method != NULL) {
            class_replaceMethod(concreteClass, selector, (IMP)cloudGameIsIOSAppOnMac,
                                method_getTypeEncoding(method));
            NSLog(@"[CloudGenshinImpact] Preserved Catalyst platform identity");
        } else {
            NSLog(@"[CloudGenshinImpact] Could not find isiOSAppOnMac getter");
        }

        installTouchCompatibility();

        [NSNotificationCenter.defaultCenter addObserverForName:@"NSWindowDidBecomeKeyNotification"
                                                       object:nil
                                                        queue:NSOperationQueue.mainQueue
                                                   usingBlock:^(__unused NSNotification *notification) {
            keepContentBelowTitlebar();
        }];
        dispatch_async(dispatch_get_main_queue(), ^{
            keepContentBelowTitlebar();
        });
    }
}

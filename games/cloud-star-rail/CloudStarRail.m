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

static BOOL cloudGameIsIOSAppOnMac(__unused id self, __unused SEL selector) {
    return NO;
}

__attribute__((constructor)) static void initializeCloudStarRailPlugin(void) {
    @autoreleasepool {
        if (![NSBundle.mainBundle.bundleIdentifier isEqualToString:@"com.miHoYo.cloudgames.hkrpg"]) {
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
            NSLog(@"[CloudStarRail] Preserved Catalyst platform identity");
        } else {
            NSLog(@"[CloudStarRail] Could not find isiOSAppOnMac getter");
        }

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

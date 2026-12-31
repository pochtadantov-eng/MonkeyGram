#import "MonkeyGramBootstrap.h"
#import <UIKit/UIKit.h>

@implementation MonkeyGramBootstrap

+ (void)load {
    [[NSNotificationCenter defaultCenter] addObserver:[self class]
                                             selector:@selector(mg_windowDidBecomeKey:)
                                                 name:UIWindowDidBecomeKeyNotification
                                               object:nil];
}

+ (void)install {
    // explicit entry point in case someone wants to call it
    (void)[self class];
}

+ (void)mg_windowDidBecomeKey:(NSNotification *)note {
    if (@available(iOS 16.0, *)) {
        [self attachMonkeyGramToWindow:note.object];
    }
}

+ (void)attachMonkeyGramToWindow:(id)object {
    UIWindow *window = (UIWindow *)object;
    if (![window isKindOfClass:[UIWindow class]]) return;

    dispatch_async(dispatch_get_main_queue(), ^{
        Class bridge = NSClassFromString(@"MonkeyGram.MonkeyGramUIBridge");
        if (bridge == nil) {
            bridge = NSClassFromString(@"MonkeyGramUIBridge");
        }
        if (bridge && [bridge respondsToSelector:NSSelectorFromString(@"installOverlayInWindow:")]) {
            #pragma clang diagnostic push
            #pragma clang diagnostic ignored "-Warc-performSelector-leaks"
            [bridge performSelector:NSSelectorFromString(@"installOverlayInWindow:") withObject:window];
            #pragma clang diagnostic pop
        }
    });
}

@end

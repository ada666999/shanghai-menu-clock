#import <AppKit/AppKit.h>

static NSString *const ClockDomain = @"com.apple.menuextra.clock";
static NSString *const BackupKey = @"OriginalClockSettings";

static NSDateFormatter *ShanghaiFormatter(void) {
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [[NSLocale alloc] initWithLocaleIdentifier:@"zh_CN"];
    formatter.calendar = [[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian];
    formatter.timeZone = [NSTimeZone timeZoneWithName:@"Asia/Shanghai"];
    formatter.dateFormat = @"M月d日 EEE HH:mm";
    return formatter;
}

static void RefreshNativeClock(void) {
    NSTask *task = [[NSTask alloc] init];
    task.executableURL = [NSURL fileURLWithPath:@"/usr/bin/killall"];
    task.arguments = @[@"ControlCenter"];
    task.standardError = NSFileHandle.fileHandleWithNullDevice;
    [task launchAndReturnError:nil];
}

@interface ClockApp : NSObject <NSApplicationDelegate>
@property(strong) NSStatusItem *statusItem;
@property(strong) NSDateFormatter *formatter;
@property(strong) NSTimer *timer;
@property(strong) NSWindow *window;
@property(strong) NSTextField *timeLabel;
@end

@implementation ClockApp
- (BOOL)simplifyNativeClock {
    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
    if (![defaults dictionaryForKey:BackupKey]) {
        NSMutableDictionary *backup = [NSMutableDictionary dictionary];
        for (NSString *key in @[@"IsAnalog", @"ShowDate", @"ShowDayOfWeek"]) {
            id value = CFBridgingRelease(CFPreferencesCopyAppValue((__bridge CFStringRef)key, (__bridge CFStringRef)ClockDomain));
            backup[key] = value ? @{@"value":value} : @{};
        }
        [defaults setObject:backup forKey:BackupKey];
        if (![defaults synchronize]) return NO;
    }
    NSDictionary *values = @{@"IsAnalog":@YES, @"ShowDate":@2, @"ShowDayOfWeek":@NO};
    for (NSString *key in values) {
        CFPreferencesSetAppValue((__bridge CFStringRef)key, (__bridge CFPropertyListRef)values[key], (__bridge CFStringRef)ClockDomain);
    }
    BOOL saved = CFPreferencesAppSynchronize((__bridge CFStringRef)ClockDomain);
    if (saved) RefreshNativeClock();
    return saved;
}

- (void)restoreNativeClock {
    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
    NSDictionary *backup = [defaults dictionaryForKey:BackupKey];
    if (!backup) return;
    for (NSString *key in backup) {
        id value = backup[key][@"value"];
        CFPreferencesSetAppValue((__bridge CFStringRef)key, (__bridge CFPropertyListRef)value, (__bridge CFStringRef)ClockDomain);
    }
    if (CFPreferencesAppSynchronize((__bridge CFStringRef)ClockDomain)) {
        [defaults removeObjectForKey:BackupKey];
        [defaults synchronize];
        RefreshNativeClock();
    }
}

- (void)applicationDidFinishLaunching:(NSNotification *)notification {
    self.formatter = ShanghaiFormatter();
    [NSUserDefaults.standardUserDefaults registerDefaults:@{@"NSStatusItem Preferred Position ShanghaiClock":@0}];
    self.statusItem = [NSStatusBar.systemStatusBar statusItemWithLength:NSVariableStatusItemLength];
    self.statusItem.autosaveName = @"ShanghaiClock";
    self.statusItem.button.font = [NSFont monospacedDigitSystemFontOfSize:13 weight:NSFontWeightMedium];
    self.statusItem.button.toolTip = @"上海时间 · UTC+8\n点击可关闭，系统时区保持不变";
    NSMenu *menu = [[NSMenu alloc] init];
    [menu addItemWithTitle:@"上海时间 · UTC+8" action:nil keyEquivalent:@""];
    [menu addItemWithTitle:@"系统时区保持不变" action:nil keyEquivalent:@""];
    [menu addItem:NSMenuItem.separatorItem];
    NSMenuItem *settings = [menu addItemWithTitle:@"打开控制窗口…" action:@selector(showWindow:) keyEquivalent:@""];
    settings.target = self;
    NSMenuItem *quit = [menu addItemWithTitle:@"关闭上海时间，恢复原时钟" action:@selector(quit:) keyEquivalent:@"q"];
    quit.target = self;
    self.statusItem.menu = menu;
    [self updateClock];
    self.timer = [NSTimer timerWithTimeInterval:1 target:self selector:@selector(updateClock) userInfo:nil repeats:YES];
    self.timer.tolerance = 0.2;
    [NSRunLoop.mainRunLoop addTimer:self.timer forMode:NSRunLoopCommonModes];
    [NSWorkspace.sharedWorkspace.notificationCenter addObserver:self selector:@selector(updateClock) name:NSWorkspaceDidWakeNotification object:nil];
    if (![self simplifyNativeClock]) {
        NSAlert *alert = [[NSAlert alloc] init];
        alert.messageText = @"无法保存时钟显示设置";
        alert.informativeText = @"上海时间将关闭，原时钟显示会尝试恢复。系统时区未更改。";
        [alert runModal];
        [NSApp terminate:nil];
    }
    [self showWindow:nil];
}

- (void)showWindow:(id)sender {
    if (!self.window) {
        self.window = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 440, 220)
            styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable
            backing:NSBackingStoreBuffered defer:NO];
        self.window.title = @"上海时间";
        self.window.releasedWhenClosed = NO;
        [self.window center];
        self.timeLabel = [NSTextField labelWithString:@""];
        self.timeLabel.frame = NSMakeRect(24, 157, 392, 32);
        self.timeLabel.font = [NSFont monospacedDigitSystemFontOfSize:25 weight:NSFontWeightMedium];
        self.timeLabel.alignment = NSTextAlignmentCenter;
        [self.window.contentView addSubview:self.timeLabel];
        NSTextField *info = [NSTextField wrappingLabelWithString:@"已开启 · 上海时间（UTC+8）\n两个屏幕的菜单栏共用同一时钟，系统时区不变。\n关闭此窗口后，时钟仍会继续显示。"];
        info.frame = NSMakeRect(24, 72, 392, 72);
        info.alignment = NSTextAlignmentCenter;
        info.textColor = NSColor.secondaryLabelColor;
        [self.window.contentView addSubview:info];
        NSButton *quit = [NSButton buttonWithTitle:@"关闭上海时间，恢复原时钟" target:self action:@selector(quit:)];
        quit.frame = NSMakeRect(100, 25, 240, 32);
        [self.window.contentView addSubview:quit];
    }
    [self updateClock];
    [NSApp activateIgnoringOtherApps:YES];
    [self.window makeKeyAndOrderFront:nil];
}

- (void)updateClock {
    NSString *title = [self.formatter stringFromDate:NSDate.date];
    if (![self.statusItem.button.title isEqualToString:title]) self.statusItem.button.title = title;
    self.timeLabel.stringValue = title;
}

- (void)quit:(id)sender { [NSApp terminate:nil]; }

- (BOOL)applicationShouldHandleReopen:(NSApplication *)sender hasVisibleWindows:(BOOL)visible {
    [self showWindow:nil];
    return NO;
}

- (void)applicationWillTerminate:(NSNotification *)notification {
    [self.timer invalidate];
    [self restoreNativeClock];
}
@end

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        if (argc == 3 && strcmp(argv[1], "--format-date") == 0) {
            NSISO8601DateFormatter *parser = [[NSISO8601DateFormatter alloc] init];
            NSDate *date = [parser dateFromString:[NSString stringWithUTF8String:argv[2]]];
            if (!date) return 2;
            puts([[ShanghaiFormatter() stringFromDate:date] UTF8String]);
            return 0;
        }
        NSString *bundleID = NSBundle.mainBundle.bundleIdentifier;
        for (NSRunningApplication *app in [NSRunningApplication runningApplicationsWithBundleIdentifier:bundleID]) {
            if (app.processIdentifier != NSProcessInfo.processInfo.processIdentifier) return 0;
        }
        NSApplication *app = NSApplication.sharedApplication;
        ClockApp *delegate = [[ClockApp alloc] init];
        app.delegate = delegate;
        [app setActivationPolicy:NSApplicationActivationPolicyAccessory];
        signal(SIGTERM, SIG_IGN);
        dispatch_source_t termination = dispatch_source_create(DISPATCH_SOURCE_TYPE_SIGNAL, SIGTERM, 0, dispatch_get_main_queue());
        dispatch_source_set_event_handler(termination, ^{ [NSApp terminate:nil]; });
        dispatch_resume(termination);
        [app run];
        dispatch_source_cancel(termination);
    }
    return 0;
}

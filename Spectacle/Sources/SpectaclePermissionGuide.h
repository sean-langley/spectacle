#import <Cocoa/Cocoa.h>

// macOS 27 renamed the permission. The underlying trust check is still AX.
static inline NSString *SpectaclePermissionPane(NSInteger major)
{
  return major >= 27 ? @"Device Control and Data Access" : @"Accessibility";
}

// Both Settings routes retain the Privacy_Accessibility anchor after the rename.
static inline NSArray<NSURL *> *SpectaclePermissionURLs(NSInteger major)
{
  NSURL *extension = [NSURL URLWithString:@"x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_Accessibility"];
  NSURL *legacy = [NSURL URLWithString:@"x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"];
  return major >= 27 ? @[extension, legacy] : @[legacy, extension];
}

static inline void SpectacleGuideLabel(NSView *parent, NSString *text, NSRect frame, CGFloat size, BOOL bold)
{
  NSTextField *label = [NSTextField wrappingLabelWithString:text];
  label.font = [NSFont systemFontOfSize:size weight:bold ? NSFontWeightSemibold : NSFontWeightRegular];
  label.frame = frame;
  [parent addSubview:label];
}

// Snapshot a one-app example with native controls. Never capture the user's settings.
static inline NSImage *SpectaclePermissionExample(NSInteger major, NSImage *icon)
{
  NSView *view = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 536, 128)];
  NSBox *panel = [[NSBox alloc] initWithFrame:view.bounds];
  panel.boxType = NSBoxCustom;
  panel.cornerRadius = major >= 26 ? 18 : 8;
  panel.fillColor = NSColor.controlBackgroundColor;
  panel.borderColor = NSColor.separatorColor;
  [view addSubview:panel];
  SpectacleGuideLabel(view, SpectaclePermissionPane(major), NSMakeRect(18, 89, 490, 22), 15, YES);
  NSImageView *image = [NSImageView imageViewWithImage:icon];
  image.frame = NSMakeRect(18, 45, 32, 32);
  [view addSubview:image];
  SpectacleGuideLabel(view, @"Spectacle", NSMakeRect(58, 50, 320, 21), 14, NO);
  SpectacleGuideLabel(view, @"On", NSMakeRect(430, 49, 30, 22), 13, YES);
  NSSwitch *toggle = [NSSwitch new];
  toggle.state = NSControlStateValueOn;
  [toggle sizeToFit];
  [toggle setFrameOrigin:NSMakePoint(514 - toggle.frame.size.width, 61 - toggle.frame.size.height / 2)];
  [view addSubview:toggle];
  NSBox *line = [[NSBox alloc] initWithFrame:NSMakeRect(16, 35, 504, 1)];
  line.boxType = NSBoxSeparator;
  [view addSubview:line];
  SpectacleGuideLabel(view, @"＋    −", NSMakeRect(18, 6, 120, 23), 16, NO);
  NSBitmapImageRep *rep = [view bitmapImageRepForCachingDisplayInRect:view.bounds];
  [view cacheDisplayInRect:view.bounds toBitmapImageRep:rep];
  NSImage *snapshot = [[NSImage alloc] initWithSize:view.bounds.size];
  [snapshot addRepresentation:rep];
  return snapshot;
}

static inline void SpectacleConfigurePermissionGuide(NSView *view, NSInteger major, NSImage *icon, id target)
{
  NSString *pane = SpectaclePermissionPane(major);
  SpectacleGuideLabel(view, @"Allow Spectacle to move and resize windows", NSMakeRect(32, 411, 540, 30), 21, YES);
  SpectacleGuideLabel(view, [NSString stringWithFormat:@"macOS %ld    /    System Settings → Privacy & Security", (long)major],
                      NSMakeRect(32, 378, 540, 24), 14, NO);
  NSString *step = [NSString stringWithFormat:@"1. Click Open System Settings to go to %@.", pane];
  SpectacleGuideLabel(view, step, NSMakeRect(32, 342, 540, 23), 14, YES);
  SpectacleGuideLabel(view, @"2. Turn on Spectacle and authenticate if asked. This grants broad access to control other apps. Only allow a copy you trust.",
                      NSMakeRect(32, 291, 536, 47), 14, NO);
  NSImageView *example = [NSImageView imageViewWithImage:SpectaclePermissionExample(major, icon)];
  example.frame = NSMakeRect(32, 157, 536, 128);
  [example setAccessibilityLabel:[NSString stringWithFormat:@"Example of %@ with Spectacle switched on", pane]];
  [view addSubview:example];
  SpectacleGuideLabel(view, @"Missing or listed twice? Click + and select this copy of Spectacle. Use Show in Finder to locate it. Reopen Spectacle if prompted.",
                      NSMakeRect(32, 81, 536, 61), 14, NO);
  NSArray *titles = @[@"Quit Spectacle", @"Show in Finder", @"Open System Settings"];
  SEL actions[] = {@selector(terminate:), @selector(revealSpectacle:), @selector(openSystemPreferences:)};
  CGFloat x = 568;
  for (NSInteger i = 2; i >= 0; i--) {
    NSButton *button = [NSButton buttonWithTitle:titles[i] target:i == 0 ? NSApp : target action:actions[i]];
    if (i == 2) button.keyEquivalent = @"\r";
    [button sizeToFit];
    x -= button.frame.size.width;
    [button setFrameOrigin:NSMakePoint(i == 0 ? 26 : x, 25)];
    [view addSubview:button];
    x -= 8;
  }
}

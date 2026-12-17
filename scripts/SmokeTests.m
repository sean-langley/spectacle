#import "SpectacleAppDelegate.h"
#import "SpectaclePermissionGuide.h"
#import "SpectacleWindowPositionCalculator.h"
#import "SpectacleWindowPositionCalculationResult.h"

int main(void)
{
  @autoreleasepool {
    for (NSNumber *version in @[@13, @15, @26, @27, @28]) {
      NSArray<NSURL *> *routes = SpectaclePermissionURLs(version.integerValue);
      NSString *extension = @"x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_Accessibility";
      NSString *legacy = @"x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility";
      if (routes.count != 2 ||
          ![routes.firstObject.absoluteString isEqualToString:version.integerValue >= 27 ? extension : legacy] ||
          ![routes.lastObject.absoluteString isEqualToString:version.integerValue >= 27 ? legacy : extension]) {
        NSLog(@"Wrong permission URL order for macOS %@", version);
        return 1;
      }
      NSString *expected = version.integerValue < 27 ? @"Accessibility" : @"Device Control and Data Access";
      if (![SpectaclePermissionPane(version.integerValue) isEqualToString:expected]) {
        NSLog(@"Wrong permission pane for macOS %@", version);
        return 1;
      }
    }
    SpectacleWindowPositionCalculator *calculator =
        [[SpectacleWindowPositionCalculator alloc] initWithErrorHandler:^(NSString *message) {
          NSLog(@"JavaScript error: %@", message);
          exit(1);
        }];
    CGRect screen = CGRectMake(0, 0, 1200, 800);
    struct {
      NSString *action;
      CGRect expected;
    } cases[] = {
      {kSpectacleWindowActionLeftHalf, CGRectMake(0, 0, 600, 800)},
      {kSpectacleWindowActionRightHalf, CGRectMake(600, 0, 600, 800)},
      {kSpectacleWindowActionFullscreen, screen},
      {kSpectacleWindowActionCenter, CGRectMake(400, 250, 400, 300)},
    };
    for (size_t i = 0; i < sizeof(cases) / sizeof(cases[0]); i++) {
      SpectacleWindowPositionCalculationResult *result =
          [calculator calculateWindowRect:CGRectMake(10, 20, 400, 300)
               visibleFrameOfSourceScreen:screen
          visibleFrameOfDestinationScreen:screen
                                   action:cases[i].action];
      if (!result || !CGRectEqualToRect(result.windowRect, cases[i].expected)) {
        NSLog(@"Unexpected position for %@", cases[i].action);
        return 1;
      }
      NSLog(@"Passed %@", cases[i].action);
    }
  }
  return 0;
}

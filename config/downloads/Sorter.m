// A named, background-only app so macOS can grant Downloads access to this helper.
#import <Foundation/Foundation.h>

int main(void) {
    @autoreleasepool {
        NSFileManager *files = NSFileManager.defaultManager;
        NSString *folder = [NSHomeDirectory() stringByAppendingPathComponent:@"Downloads"];
        NSError *error = nil;
        if (![files contentsOfDirectoryAtPath:folder error:&error]) {
            NSString *status = [NSHomeDirectory() stringByAppendingPathComponent:
                @"Library/Application Support/dotfiles/downloads/last-run.json"];
            NSDictionary *data = @{@"time": @(NSDate.date.timeIntervalSince1970),
                                   @"error": @(error.code), @"message": @"Check Downloads access for Downloads Sorter"};
            [[NSJSONSerialization dataWithJSONObject:data options:0 error:nil]
                writeToFile:status atomically:YES];
            return 1;
        }
        NSString *script = [NSBundle.mainBundle pathForResource:@"downloads" ofType:nil];
        if (!script) return 1;
        NSTask *task = [NSTask new];
        task.executableURL = [NSURL fileURLWithPath:@"/usr/bin/python3"];
        task.arguments = @[script, @"--run"];
        if (![task launchAndReturnError:&error]) return 1;
        [task waitUntilExit];
        return task.terminationStatus;
    }
}
